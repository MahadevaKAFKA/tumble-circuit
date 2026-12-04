#!/usr/bin/env python3
"""Set the experience's store-page media (icon + detail-page thumbnails) via Open Cloud.

Runs in GitHub Actions (workflow "Store media"). Uses the ROBLOX_API_KEY secret and the
ROBLOX_UNIVERSE_ID / ROBLOX_PLACE_ID variables. Never prints the key, headers or raw bodies of
requests that carry it.

  --check   read-only: experience name / visibility / owner, current icon and thumbnails, and
            whether the key may read the place's media.
  --apply   uploads docs/promo/concept/00..03 as Image assets (creator = the experience owner),
            waits for each upload, sets 00 as the place icon and 01-03 (in order, with alt text)
            as the detail-page thumbnails, then reads both back to confirm.

Open Cloud (docs: "Manage experience icons and thumbnails"):
  POST  /assets/v1/assets                               (Create Asset, assetType Image)
  GET   /assets/v1/operations/{id}                      (poll)
  PATCH /assets/v1/assets/{placeId}?updateMask=icon     {"assetId", "icon": "assets/<id>"}
  PATCH /assets/v1/assets/{placeId}?updateMask=previews {"assetId", "previews": [{asset, altText}]}
Key permissions: "assets" Read + Write on the experience. Nothing here changes visibility,
prices, the place file or any setting other than the icon and the thumbnail list.
"""

import argparse
import json
import os
import re
import sys
import time

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from publish import DEFAULT_BASE, PublishError, log, multipart, request, write_summary  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
MEDIA_DIR = os.path.join(ROOT, "docs", "promo", "concept")
ICON = ("00-Tumble-Circuit-Experience-Icon-512x512.png", "Tumble Circuit icon",
        "Experience icon: a glossy blue marble with red and yellow bands on a neon track.")
THUMBNAILS = [
    ("01-Neon-Foundry-Race-1920x1080.jpg", "Tumble Circuit - Neon Foundry race",
     "A blue marble races along a banked space track with cyan rails and violet checkpoints."),
    ("02-Neon-Foundry-Starting-Grid-1920x1080.jpg", "Tumble Circuit - starting grid",
     "Colorful marbles line up beneath the red Neon Foundry starting gate."),
    ("03-Orbital-Garage-1920x1080.jpg", "Tumble Circuit - Orbital Garage",
     "A striped blue marble sits on the violet Orbital Garage deck beside the practice chute."),
]
POLL_TIMEOUT = 300


def content_type(name):
    return "image/png" if name.lower().endswith(".png") else "image/jpeg"


def get_universe(base, key, universe):
    res = request("GET", f"{base}/cloud/v2/universes/{universe}", key)
    data = res.json() or {}
    if res.status >= 300:
        log(f"Universe: could not read (HTTP {res.status}).")
        return {}
    log(f"Experience: {data.get('displayName')} — visibility {data.get('visibility')} — owner {data.get('user') or data.get('group')}")
    return data


def read_media(base, key, place):
    res = request("GET", f"{base}/assets/v1/assets/{place}?readMask=icon,previews", key)
    if res.status >= 300:
        log(f"Place media: no read access (HTTP {res.status}). The key needs 'assets' Read on this experience.")
        return None
    data = res.json() or {}
    log("Place media fields returned: " + ", ".join(sorted(k for k in data.keys())))
    previews = data.get("previews") or []
    log(f"Place media: icon={data.get('icon') or '(default)'}; {len(previews)} thumbnail(s): "
        + ", ".join(str(p.get("asset")) for p in previews))
    return data


def wait_operation(base, key, op):
    operation_id = op.get("operationId") or str(op.get("path") or "").rsplit("/", 1)[-1]
    if op.get("done"):
        return op
    if not operation_id:
        raise PublishError("upload accepted but no operation id was returned")
    deadline = time.monotonic() + POLL_TIMEOUT
    while True:
        poll = request("GET", f"{base}/assets/v1/operations/{operation_id}", key)
        if poll.status == 429:
            time.sleep(5)
            continue
        if poll.status >= 300:
            raise PublishError(f"polling the upload failed (HTTP {poll.status})")
        state = poll.json() or {}
        if state.get("done"):
            if state.get("error"):
                err = state["error"]
                log("  operation error details: " + json.dumps({"error": err, "metadata": state.get("metadata")})[:900])
                raise PublishError(f"Roblox rejected the operation: {err.get('code', '')} {err.get('message', '')}".strip())
            return state
        if time.monotonic() > deadline:
            raise PublishError("timed out waiting for an image upload")
        time.sleep(2)


def upload_image(base, key, creator, filename, display_name, description):
    path = os.path.join(MEDIA_DIR, filename)
    with open(path, "rb") as fh:
        data = fh.read()
    creation = {"creator": creator, "assetPrivacy": "OpenUse"}  # icons / thumbnails must be Open Use
    payload = json.dumps({
        "assetType": "Image",
        "displayName": display_name[:50],
        "description": description[:1000],
        "creationContext": creation,
    }).encode()
    body, ctype = multipart([
        ("request", "application/json", payload, None),
        ("fileContent", content_type(filename), data, filename),
    ])
    res = request("POST", f"{base}/assets/v1/assets", key, body, ctype, timeout=300)
    if res.status in (401, 403):
        raise PublishError(f"no permission to upload images (HTTP {res.status}): the key needs 'assets' Write")
    if res.status >= 300:
        raise PublishError(f"image upload failed (HTTP {res.status}): {res.text(300)}")
    state = wait_operation(base, key, res.json() or {})
    asset_id = str(((state.get("response") or {}).get("assetId")) or "")
    if not re.fullmatch(r"\d+", asset_id):
        raise PublishError("upload finished without an asset id")
    log(f"Uploaded {filename} -> image asset {asset_id}")
    return asset_id


def patch_place(base, key, place, mask, fields):
    payload = dict(fields)
    payload["assetId"] = int(place)
    body, ctype = multipart([("request", "application/json", json.dumps(payload).encode(), None)])
    res = request("PATCH", f"{base}/assets/v1/assets/{place}?updateMask={mask}", key, body, ctype)
    if res.status >= 300:
        raise PublishError(f"setting the {mask} failed (HTTP {res.status}): {res.text(300)}")
    data = res.json() or {}
    log(f"PATCH {mask}: HTTP {res.status}; response fields: " + ", ".join(sorted(data.keys())))
    if data.get("operationId") or data.get("path", "").startswith("operations/"):
        state = wait_operation(base, key, data)
        log(f"PATCH {mask}: operation done; result fields: " + ", ".join(sorted((state.get("response") or {}).keys())))
    elif data.get("error") or data.get("message"):
        log(f"PATCH {mask}: answer {json.dumps(data)[:300]}")
    return res


def creator_from(universe_data):
    owner = str(universe_data.get("user") or "")
    group = str(universe_data.get("group") or "")
    if owner.startswith("users/"):
        return {"userId": owner.split("/", 1)[1]}
    if group.startswith("groups/"):
        return {"groupId": group.split("/", 1)[1]}
    env_user = os.environ.get("ROBLOX_CREATOR_USER_ID", "")
    if re.fullmatch(r"\d+", env_user):
        return {"userId": env_user}
    raise PublishError("could not tell who owns the experience (set ROBLOX_CREATOR_USER_ID)")


def main(argv=None):
    parser = argparse.ArgumentParser()
    parser.add_argument("--apply", action="store_true", help="upload and set the media (default: check only)")
    parser.add_argument("--reuse", default="", help="icon,thumb1,thumb2,thumb3 image asset ids already uploaded")
    args = parser.parse_args(argv)
    key = os.environ.get("ROBLOX_API_KEY", "")
    universe = os.environ.get("ROBLOX_UNIVERSE_ID", "")
    place = os.environ.get("ROBLOX_PLACE_ID", "")
    base = os.environ.get("ROBLOX_API_BASE", DEFAULT_BASE)
    if not key or not re.fullmatch(r"\d+", universe) or not re.fullmatch(r"\d+", place):
        log("Missing ROBLOX_API_KEY secret or ROBLOX_UNIVERSE_ID / ROBLOX_PLACE_ID variables.")
        return 2
    for name, _, _ in [ICON] + THUMBNAILS:
        if not os.path.isfile(os.path.join(MEDIA_DIR, name)):
            log(f"Missing media file docs/promo/concept/{name}")
            return 2
    try:
        uni = get_universe(base, key, universe)
        before = read_media(base, key, place)
        if not args.apply:
            log("RESULT: check only - nothing was changed.")
            return 0 if before is not None else 1
        reuse = [x for x in re.split(r"[,\s]+", args.reuse.strip()) if x]
        if reuse:
            if len(reuse) != 1 + len(THUMBNAILS) or not all(re.fullmatch(r"\d+", x) for x in reuse):
                raise PublishError("--reuse needs 4 numeric image asset ids: icon,thumb1,thumb2,thumb3")
            icon_id, thumb_ids = reuse[0], reuse[1:]
            log("Reusing uploaded images: " + ", ".join(reuse))
            for aid in reuse:
                info = request("GET", f"{base}/assets/v1/assets/{aid}?readMask=moderationResult,state", key)
                log(f"  image {aid}: HTTP {info.status} " + json.dumps({k: v for k, v in (info.json() or {}).items() if k in ("moderationResult", "state", "assetType")})[:200])
        else:
            creator = creator_from(uni)
            icon_id = upload_image(base, key, creator, *ICON)
            thumb_ids = [upload_image(base, key, creator, *t) for t in THUMBNAILS]
        try:
            patch_place(base, key, place, "icon", {"icon": f"assets/{icon_id}"})
            log("Icon set.")
        except PublishError as err:
            log(f"Icon: {err}")
        previews = [{"asset": f"assets/{aid}", "altText": t[2]} for aid, t in zip(thumb_ids, THUMBNAILS)]
        try:
            patch_place(base, key, place, "previews", {"previews": previews})
            log(f"Thumbnails set ({len(previews)}).")
        except PublishError as err:
            log(f"Thumbnails: {err}")
        after = read_media(base, key, place) or {}
        ok_icon = str(after.get("icon") or "").endswith(icon_id)
        got = [str(p.get("asset") or "") for p in (after.get("previews") or [])]
        ok_thumbs = got == [f"assets/{aid}" for aid in thumb_ids]
        lines = [
            "## Store media",
            f"- Icon: image asset {icon_id} ({'confirmed' if ok_icon else 'not confirmed yet'})",
            f"- Thumbnails: {', '.join(thumb_ids)} ({'confirmed in order' if ok_thumbs else 'not confirmed yet'})",
            "- New images go through Roblox moderation before everyone sees them.",
        ]
        write_summary(lines)
        log(f"RESULT: icon {'confirmed' if ok_icon else 'NOT confirmed'}, thumbnails {'confirmed' if ok_thumbs else 'NOT confirmed'}.")
        return 0 if (ok_icon and ok_thumbs) else 1
    except PublishError as err:
        log(f"RESULT: stopped - {err}")
        return 1


if __name__ == "__main__":
    sys.exit(main())
