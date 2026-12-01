--[[
	Effects.spec (release push, 2026-12-01) — animated skins, new trails and bursts, overtake
	pops and the victory rain, offline: catalog entries, the skin animator's colour maths, every
	burst having a style, the HUD's pure helpers, and source checks that the animation stays
	cosmetic (no physics writes) and respects Low graphics / Reduced Motion.
	No Roblox runtime: nothing here proves how the effects look on a phone.
]]

local Spec = {}

function Spec.run(m)
	local results = { passed = 0, failed = 0, lines = {}, info = {} }
	local function check(name, ok, detail)
		if ok then
			results.passed = results.passed + 1
			table.insert(results.lines, "PASS  " .. name)
		else
			results.failed = results.failed + 1
			table.insert(results.lines, "FAIL  " .. name .. (detail and ("  -- " .. tostring(detail)) or ""))
		end
	end
	local C, V, HUD = m.Catalog, m.VFXPure, m.RaceHUDPure
	if not (C and V and HUD) then
		check("Catalog / VFXController / RaceHUD load", false)
		return results
	end

	-------------------------------------------------------------------- catalog
	local KINDS = { Hue = true, Rainbow = true, Pulse = true, Flicker = true, Twinkle = true }
	local animated, badKind = {}, nil
	for _, item in pairs(C.Items) do
		if item.Kind == "Marble" and item.Look and item.Look.anim then
			animated[#animated + 1] = item.Id
			if not KINDS[item.Look.anim] then
				badKind = item.Id
			end
		end
	end
	check("7 animated skins, each with a known animation (Hue / Rainbow / Pulse / Flicker / Twinkle)", #animated == 7 and badKind == nil, #animated .. " " .. tostring(badKind))
	local wanted = { "hologram", "plasma_pulse", "lava_lamp", "galaxy_drift", "rainbow_road", "neon_racer", "checkered_flag", "sunset_glass", "trail_plasma", "trail_lava", "trail_pixel", "trail_prism", "burst_shockwave", "burst_prism_nova", "burst_galaxy_burst" }
	local missing
	for _, id in ipairs(wanted) do
		local item = C.Get(id)
		if not item or item.Exclusive then
			missing = id
		end
	end
	check("the 8 skins, 4 trails and 3 bursts exist and drop from capsules (not exclusive)", missing == nil, missing)
	check("Rainbow Road is Mythic, Lava Lamp / Galaxy Drift Legendary", C.Get("rainbow_road").Rarity == "Mythic" and C.Get("lava_lamp").Rarity == "Legendary" and C.Get("galaxy_drift").Rarity == "Legendary")

	-------------------------------------------------------------------- bursts: every catalog burst has a style
	local unstyled
	for _, item in pairs(C.Items) do
		if item.Kind == "Burst" and not V.Bursts[item.Id] then
			unstyled = item.Id
		end
	end
	check("every catalog burst (shop, ranked, release push) has its own VFX style", unstyled == nil, unstyled)
	check("Galaxy Burst is the biggest release-push blast: 3 rings + a beam", V.Bursts.burst_galaxy_burst.ring == 3 and V.Bursts.burst_galaxy_burst.pillar == true and V.Bursts.burst_shockwave.ring == 2)

	-------------------------------------------------------------------- skin animator maths
	local base = Color3.fromRGB(255, 80, 80)
	local function close(a, b)
		return math.abs(a.R - b.R) + math.abs(a.G - b.G) + math.abs(a.B - b.B) < 0.02
	end
	local h0 = V.SkinFrame("Rainbow", base, 0, 1)
	local h1 = V.SkinFrame("Rainbow", base, 1, 1)
	check("Rainbow: the colour moves over time", not close(h0, h1))
	local hue0 = V.SkinFrame("Hue", base, 0, 1)
	local hueB = V.SkinFrame("Hue", base, 0, 2)
	check("Hue: neighbouring stripes sit at different hues", not close(hue0, hueB))
	local okRange = true
	for _, kind in ipairs({ "Hue", "Rainbow", "Pulse", "Flicker", "Twinkle", "Unknown" }) do
		for step = 0, 40 do
			local c, tr = V.SkinFrame(kind, base, step * 0.173, step % 5 + 1)
			if not (c.R >= -1e-6 and c.R <= 1 + 1e-6 and c.G >= -1e-6 and c.G <= 1 + 1e-6 and c.B >= -1e-6 and c.B <= 1 + 1e-6 and tr >= 0 and tr <= 1) then
				okRange = false
			end
		end
	end
	check("every animation keeps colour channels and transparency inside 0..1", okRange)
	local _, t1 = V.SkinFrame("Twinkle", base, 0.3, 1)
	local _, t2 = V.SkinFrame("Twinkle", base, 0.3, 2)
	check("Twinkle: speckles blink on their own beats", math.abs(t1 - t2) > 0.05)
	local same, trU = V.SkinFrame("Unknown", base, 5, 1)
	check("an unknown animation leaves the colour alone", close(same, base) and trU == 0)

	-------------------------------------------------------------------- HUD pops + victory
	local up, toneUp = HUD.PlacePop(5, 3)
	local down, toneDown = HUD.PlacePop(2, 4)
	check("overtake pop: 'P5 -> P3' shows '+2 · P3' in mint, losing places shows coral", up and up:find("^%+2") and up:find("P3") and toneUp == "Mint" and down:find("^%-2") and toneDown == "Coral")
	check("no pop when the place doesn't change or isn't known", HUD.PlacePop(3, 3) == nil and HUD.PlacePop(nil, 2) == nil)
	local inside = true
	for i = 1, 40 do
		local x, y = HUD.VictoryBit(i, 0)
		if x < -0.05 or x > 1.05 or y > 0.3 then
			inside = false
		end
	end
	local _, yLate = HUD.VictoryBit(7, 2.5)
	local _, yEarly = HUD.VictoryBit(7, 0.5)
	check("victory confetti starts across the top of the screen and falls", inside and yLate > yEarly)

	-------------------------------------------------------------------- adaptive Auto graphics
	local AQ = m.AdaptiveQuality
	if AQ then
		local function run(state, fps, seconds)
			local changed
			for _ = 1, math.floor(fps * seconds) do
				changed = AQ.Step(state, 1 / fps) or changed
			end
			return changed
		end
		local q = AQ.new()
		check("Auto starts at High on every device", q.level == "High")
		check("60 fps keeps High", run(q, 60, 12) == nil and q.level == "High")
		local one = AQ.new()
		run(one, 30, 3.2)
		check("one slow window (a spike) is not enough to drop", one.level == "High")
		check("30 fps for ~6 s drops to Low", run(one, 30, 3.2) == "Low" and one.level == "Low")
		check("back to High after ~18 s over 55 fps", run(one, 60, 19) == "High" and one.level == "High")
		run(one, 30, 9.5)
		check("after 2 downgrades Auto stays Low (no flapping)", one.level == "Low" and run(one, 60, 30) == nil and one.level == "Low")
		local h = AQ.new()
		for _ = 1, 4 do
			h.time, h.frames = 0, 0
			AQ.Step(h, 0.8) -- a loading hitch inside each window
			run(h, 20, 2.5)
		end
		check("windows with a loading hitch are ignored", h.level == "High")
	end
	if m.ReadFile then
		local bootSrc = m.ReadFile("src/StarterPlayer/StarterPlayerScripts/ClientBootstrap.client.lua")
		check("Auto graphics no longer means Low on every phone", not bootSrc:find('mode == "Auto" and input%.device == InputController%.Devices%.Touch') and bootSrc:find('mode == "Auto" and vfx%.adaptive%.level == "Low"') ~= nil)
	end

	-------------------------------------------------------------------- skin animator cache
	local SA = m.SkinAnim
	if SA then
		local scans = 0
		local function fakePart(attrs)
			local p = { attrs = attrs or {}, Parent = true, Color = Color3.new(1, 1, 1), Transparency = 0 }
			function p:IsA(cls)
				return cls == "BasePart"
			end
			function p:GetAttribute(k)
				return self.attrs[k]
			end
			return p
		end
		local shell = fakePart({ TC_Index = 1, TC_BaseColor = Color3.fromRGB(200, 50, 50), TC_Anim = "Hue" })
		local ball = fakePart({ TC_Anim = "Hue", TC_BaseColor = Color3.fromRGB(20, 20, 20) })
		function ball:GetDescendants()
			scans = scans + 1
			return { shell }
		end
		local ok1 = SA.Step(ball, 10)
		local c1 = shell.Color
		SA.Step(ball, 10.5)
		SA.Step(ball, 11)
		check("skin animator: animates the tagged shell and scans a marble once per 2 s", ok1 and scans == 1 and shell.Color ~= c1)
		SA.Step(ball, 12.5)
		check("skin animator: rescans after 2 s (a new look is picked up)", scans == 2)
		shell.Parent = nil
		SA.Step(ball, 12.6)
		check("skin animator: rescans at once when a cached part was removed", scans == 3)
	end

	-------------------------------------------------------------------- source checks
	local function read(path)
		return m.ReadFile and m.ReadFile(path) or ""
	end
	if not m.ReadFile then -- in-engine run: the source checks are offline only
		return results
	end
	local vfx = read("src/StarterPlayer/StarterPlayerScripts/Controllers/VFXController.lua")
	local animBody = vfx:match("function VFXController:_animateSkins.-\nend\n") or ""
	check("the skin animator skips Low graphics and Reduced Motion", animBody:find("self%.low or self%.reducedMotion") ~= nil)
	local skinSrc = read("src/ReplicatedStorage/Shared/SkinAnim.lua")
	check("the skin animator only writes Color / Transparency (never Size, physics, CFrame or attributes)", skinSrc ~= "" and animBody:find("SkinAnim%.Step") ~= nil and not skinSrc:find("%.Size%s*=") and not skinSrc:find("CustomPhysicalProperties") and not skinSrc:find("%.CFrame%s*=") and not skinSrc:find("SetAttribute") and not skinSrc:find("Anchored"))
	local shopSrc = read("src/StarterPlayer/StarterPlayerScripts/Controllers/ShopController.lua")
	local hubSrc = read("src/StarterPlayer/StarterPlayerScripts/Controllers/HubMenusController.lua")
	check("GARAGE and SHOP previews animate skins the same way (and stay still with Reduced Motion)", shopSrc:find("if not self%.reduced then%s+SkinAnim%.Step%(self%.model") ~= nil and hubSrc:find("if not UIKit%.Motion%.reduced then%s+SkinAnim%.Step%(self%.previewModel") ~= nil)
	local sparkBody = vfx:match("function VFXController:_contactSparks.-\nend\n") or ""
	check("contact sparks: local only, Reduced Motion / Low off, with a cooldown", sparkBody:find("self%.low or self%.reducedMotion") ~= nil and sparkBody:find("nextSpark") ~= nil and not sparkBody:find("FireServer"))
	local look = read("src/ReplicatedStorage/Shared/MarbleLook.lua")
	check("MarbleLook tags animated parts with TC_Anim / TC_Index / TC_BaseColor", look:find('"TC_Anim"') ~= nil and look:find('"TC_Index"') ~= nil and look:find('"TC_BaseColor"') ~= nil)
	local boot = read("src/StarterPlayer/StarterPlayerScripts/ClientBootstrap.client.lua")
	check("only your own win plays the victory rain (Reduced Motion passed through)", boot:find("data%.place == 1 then%s+raceHud:Victory%(reducedMotion%)") ~= nil)
	return results
end

return Spec
