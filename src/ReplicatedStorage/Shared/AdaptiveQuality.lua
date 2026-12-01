--[[
	AdaptiveQuality (release push 7, 2026-12-01) — what the "Auto" graphics setting means.

	Before: Auto = Low on every touch device, so a flagship phone lost finish bursts, animated
	skins, sparks, bloom and the full case reveal. Now Auto starts at High everywhere and watches
	the real frame rate:
	* a 3-second window under 38 fps, twice in a row -> Low;
	* while Low, 6 windows in a row (18 s) over 55 fps -> High again;
	* after 2 downgrades in a session it stays Low (no flapping);
	* windows that contain a hitch over 0.5 s (a loading spike, a teleport) are ignored.
	Pure: the client feeds it frame times; it says when the level changes.
]]

local AdaptiveQuality = {}

AdaptiveQuality.Window = 3
AdaptiveQuality.LowFps = 38
AdaptiveQuality.HighFps = 55
AdaptiveQuality.DownAfter = 2
AdaptiveQuality.UpAfter = 6
AdaptiveQuality.MaxDowngrades = 2
AdaptiveQuality.HitchSeconds = 0.5

function AdaptiveQuality.new()
	return { level = "High", time = 0, frames = 0, hitch = false, slow = 0, fast = 0, downgrades = 0 }
end

-- Feed one frame. Returns the new level when it changes, else nil.
function AdaptiveQuality.Step(state, dt)
	if type(dt) ~= "number" or dt <= 0 then
		return nil
	end
	if dt > AdaptiveQuality.HitchSeconds then
		state.hitch = true
	end
	state.time = state.time + dt
	state.frames = state.frames + 1
	if state.time < AdaptiveQuality.Window then
		return nil
	end
	local fps = state.frames / state.time
	local hitch = state.hitch
	state.time, state.frames, state.hitch = 0, 0, false
	if hitch then
		return nil
	end
	if state.level == "High" then
		state.slow = fps < AdaptiveQuality.LowFps and state.slow + 1 or 0
		if state.slow >= AdaptiveQuality.DownAfter then
			state.level, state.slow, state.fast = "Low", 0, 0
			state.downgrades = state.downgrades + 1
			return "Low"
		end
	else
		state.fast = fps > AdaptiveQuality.HighFps and state.fast + 1 or 0
		if state.fast >= AdaptiveQuality.UpAfter and state.downgrades < AdaptiveQuality.MaxDowngrades then
			state.level, state.fast, state.slow = "High", 0, 0
			return "High"
		end
	end
	return nil
end

return AdaptiveQuality
