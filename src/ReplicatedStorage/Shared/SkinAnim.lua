--[[
	SkinAnim (release push 5, 2026-12-01) — the colour animation of animated skins, shared by the
	race view (VFXController), the GARAGE and SHOP previews and the case reveal, so a skin looks
	the same everywhere. Colour and transparency only: never size, shape, physics or position.
	MarbleLook.Apply tags the ball (TC_Anim, TC_BaseColor) and its shell parts (TC_Anim,
	TC_Index, TC_BaseColor); this module only reads those tags.
]]

local SkinAnim = {}

SkinAnim.Kinds = { Hue = true, Rainbow = true, Pulse = true, Flicker = true, Twinkle = true }

-- Pure: a shell part's colour / transparency at time t.
-- Hue (accent hue drifts), Rainbow (fast full spectrum), Pulse (glow breathes), Flicker (lava
-- shimmer), Twinkle (each speckle on its own beat).
function SkinAnim.Frame(kind, base, t, index)
	index = index or 1
	if kind == "Hue" or kind == "Rainbow" then
		local h, s, v = base:ToHSV()
		local speed = kind == "Rainbow" and 0.35 or 0.08
		return Color3.fromHSV((h + t * speed + index * 0.17) % 1, math.max(s, 0.55), math.max(v, 0.85)), 0
	elseif kind == "Pulse" then
		local k = 0.5 + 0.5 * math.sin(t * 4 + index)
		return base:Lerp(Color3.new(1, 1, 1), 0.25 * k), 0.35 * (1 - k)
	elseif kind == "Flicker" then
		local k = 0.5 + 0.25 * math.sin(t * 7.3 + index * 1.7) + 0.25 * math.sin(t * 13.1 + index)
		return base:Lerp(Color3.fromRGB(255, 230, 120), 0.4 * k), 0
	elseif kind == "Twinkle" then
		local k = 0.5 + 0.5 * math.sin(t * 3 + index * 2.39)
		return base, 0.8 * (1 - k)
	end
	return base, 0
end

-- Pure: the ball body's tint for Rainbow (the shell does the rest for other kinds)
function SkinAnim.BodyFrame(kind, base, t)
	if kind == "Rainbow" then
		return base:Lerp(Color3.fromHSV((t * 0.12) % 1, 0.35, 1), 0.5)
	end
	return nil
end

-- Which parts of a marble animate, cached per marble (weak keys: a destroyed marble drops out).
-- Rebuilt every RescanSeconds or when a cached part has left the marble (a new look).
SkinAnim.RescanSeconds = 2
local cache = setmetatable({}, { __mode = "k" })

local function scan(container, now)
	local root, kind = nil, nil
	if container:IsA("BasePart") then
		root, kind = container, container:GetAttribute("TC_Anim")
	else
		for _, d in ipairs(container:GetDescendants()) do
			if d:IsA("BasePart") and d:GetAttribute("TC_Anim") and not d:GetAttribute("TC_Index") then
				root, kind = d, d:GetAttribute("TC_Anim")
				break
			end
		end
	end
	local parts = {}
	if kind and SkinAnim.Kinds[kind] then
		for _, part in ipairs(container:GetDescendants()) do
			if part:IsA("BasePart") then
				local index = part:GetAttribute("TC_Index")
				local base = index and part:GetAttribute("TC_BaseColor")
				if typeof(base) == "Color3" then
					parts[#parts + 1] = { part = part, index = index, base = base }
				end
			end
		end
	end
	local entry = { root = root, kind = kind, parts = parts, at = now }
	cache[container] = entry
	return entry
end

-- Animate one marble. container = the ball itself (race: shells are its children) or a Model
-- holding the ball and its shells (previews). Returns true when something was animated.
function SkinAnim.Step(container, now)
	local entry = cache[container]
	local stale = entry == nil or now - entry.at > SkinAnim.RescanSeconds or now < entry.at
	if not stale and container:IsA("BasePart") and container:GetAttribute("TC_Anim") ~= entry.kind then
		stale = true -- the look changed
	end
	if not stale then
		for _, p in ipairs(entry.parts) do
			if p.part.Parent == nil then
				stale = true
				break
			end
		end
	end
	if stale then
		entry = scan(container, now)
	end
	local kind = entry.kind
	if not kind or not SkinAnim.Kinds[kind] or not entry.root then
		return false
	end
	for _, p in ipairs(entry.parts) do
		local color, transparency = SkinAnim.Frame(kind, p.base, now, p.index)
		p.part.Color = color
		p.part.Transparency = transparency
	end
	local body = entry.root:GetAttribute("TC_BaseColor")
	local tint = typeof(body) == "Color3" and SkinAnim.BodyFrame(kind, body, now)
	if tint then
		entry.root.Color = tint
	end
	return true
end

return SkinAnim
