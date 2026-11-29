#!/usr/bin/env python3
"""List the experience's Game Passes (read-only) and match them to the shop's launch offers.

Runs in GitHub Actions (workflow "List Game Passes"). Uses the ROBLOX_API_KEY secret and the
ROBLOX_UNIVERSE_ID variable. Prints only pass ids, names, on-sale status and default price -
never the key, request headers or raw responses. Changes nothing.

Open Cloud: GET https://apis.roblox.com/game-passes/v1/universes/{universeId}/game-passes/creator
(scope game-pass:read). Pass ids are public identifiers, not secrets.
"""

import json
import os
import re
import sys
import urllib.error
import urllib.request

API = "https://apis.roblox.com/game-passes/v1/universes/{universe}/game-passes/creator"

# shop offer idKey -> words a pass name should contain (case-insensitive)
OFFERS = {
    "Gridline": ["gridline"],
    "ReactorGlass": ["reactor"],
    "AfterburnRibbon": ["afterburn"],
    "VictoryPulse": ["victory"],
    "PitCrewPack": ["pit crew", "pitcrew"],
    "FounderPack": ["founder"],
}


def fetch_page(universe, key, token):
    url = API.format(universe=universe) + "?pageSize=100"
    if token:
        url += "&pageToken=" + urllib.request.quote(token)
    req = urllib.request.Request(url, headers={"x-api-key": key, "Accept": "application/json"})
    with urllib.request.urlopen(req, timeout=30) as resp:
        return json.loads(resp.read().decode("utf-8"))


def match(name):
    lowered = name.lower()
    for id_key, words in OFFERS.items():
        if any(w in lowered for w in words):
            return id_key
    return None


def main():
    key = os.environ.get("ROBLOX_API_KEY", "")
    universe = os.environ.get("ROBLOX_UNIVERSE_ID", "")
    if not key or not re.fullmatch(r"\d+", universe or ""):
        print("Missing ROBLOX_API_KEY secret or ROBLOX_UNIVERSE_ID variable.")
        return 2
    passes, token = [], None
    try:
        for _ in range(20):
            page = fetch_page(universe, key, token)
            passes.extend(page.get("gamePasses") or [])
            token = page.get("nextPageToken")
            if not token:
                break
    except urllib.error.HTTPError as err:
        if err.code in (401, 403):
            print(f"RESULT: no access (HTTP {err.code}). The API key needs the 'game-pass:read' permission")
            print("for this experience (Creator Dashboard > Open Cloud > API Keys > edit the key >")
            print("add 'game-passes' with Read, for universe " + universe + "). Nothing was changed.")
        else:
            print(f"RESULT: Roblox answered HTTP {err.code}. Nothing was changed.")
        return 1
    except Exception as err:  # network etc. - never print request details
        print(f"RESULT: request failed ({type(err).__name__}). Nothing was changed.")
        return 1

    print(f"RESULT: {len(passes)} game pass(es) in universe {universe}")
    found = {}
    for p in passes:
        pid = p.get("gamePassId")
        name = str(p.get("name") or "")
        price = (p.get("priceInformation") or {}).get("defaultPriceInRobux")
        sale = "on sale" if p.get("isForSale") else "off sale"
        id_key = match(name)
        if id_key and id_key not in found:
            found[id_key] = pid
        print(f"  PASS {pid}  {name!r}  {sale}  price={price}  -> {id_key or '(no shop match)'}")
    print("MATCHED (PLACEHOLDER_IDS GamePasses):")
    for id_key in OFFERS:
        print(f"  {id_key} = {found.get(id_key, 'not found')}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
