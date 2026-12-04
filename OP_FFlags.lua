--[[
  OP Client Boost 2026
  - setfflag try (most fail by allowlist, normal)
  - setfpscap
  - heavy client-side: quality, lighting, particles, trails, beams, fog, shadows
  - continuous clean loop
]]

local flags = {
	-- FPS / scheduler (rarely accepted via setfflag, but try)
	{"DFIntTaskSchedulerTargetFps", "9999"},
	{"FIntTaskSchedulerTargetFps", "9999"},
	{"TaskSchedulerTargetFps", "9999"},
	{"FFlagTaskSchedulerLimitTargetFpsTo2402", "False"},
	{"TaskSchedulerLimitTargetFpsTo2402", "False"},

	-- allowlist-friendly render (these sometimes stick)
	{"DFFlagTextureQualityOverrideEnabled", "True"},
	{"DFIntTextureQualityOverride", "0"},
	{"DFIntDebugFRMQualityLevelOverride", "1"},
	{"FIntDebugForceMSAASamples", "0"},
	{"FIntFRMMinGrassDistance", "0"},
	{"FIntFRMMaxGrassDistance", "0"},
	{"FIntRenderGrassDetailStrands", "0"},
	{"FIntRenderGrassHeightScaler", "0"},
	{"DFIntCSGLevelOfDetailSwitchingDistance", "0"},
	{"DFIntCSGLevelOfDetailSwitchingDistanceL12", "0"},
	{"DFIntCSGLevelOfDetailSwitchingDistanceL23", "0"},
	{"DFIntCSGLevelOfDetailSwitchingDistanceL34", "0"},
	{"FFlagDebugSkyGray", "True"},
	{"DFFlagDebugPauseVoxelizer", "True"},
	{"DFFlagDisableDPIScale", "True"},
	{"FFlagDebugGraphicsPreferD3D11", "True"},
	{"FFlagHandleAltEnterFullscreenManually", "False"},

	-- postfx / shadows (often ignored, still try)
	{"FFlagDisablePostFx", "True"},
	{"DisablePostFx", "True"},
	{"FIntRenderShadowIntensity", "0"},
	{"RenderShadowIntensity", "0"},
	{"FIntRenderLocalShadowQuality", "0"},
	{"FIntTerrainArraySliceSize", "0"},

	-- network (almost always ignored post-allowlist, still try for executors that allow)
	{"DFIntConnectionMTUSize", "1400"},
	{"ConnectionMTUSize", "1400"},
	{"DFIntMaxProcessPacketsJobScaling", "10000"},
	{"DFIntMaxProcessPacketsStepsPerCyclic", "5000"},
	{"DFIntPlayerNetworkUpdateRate", "60"},
	{"DFIntNetworkLatencyTolerance", "1"},
	{"DFIntNetworkPrediction", "120"},
	{"DFIntOptimizePingThreshold", "50"},
	{"FFlagOptimizeNetwork", "True"},
	{"FFlagOptimizeNetworkRouting", "True"},
	{"FFlagOptimizeNetworkTransport", "True"},
	{"DFIntRakNetLoopMs", "1"},
	{"FIntRakNetResendBufferArrayLength", "128"},
	{"DFIntRakNetResendRttMultiple", "1"},
	{"DFIntWaitOnRecvFromLoopEndedMS", "100"},
	{"DFIntWaitOnUpdateNetworkLoopEndedMS", "100"},
	{"DFIntServerTickRate", "60"},
	{"DFIntServerPhysicsUpdateRate", "60"},
}

local function try(name, value)
	if type(setfflag) ~= "function" then return false end
	local ok = pcall(function()
		setfflag(name, tostring(value))
	end)
	return ok
end

local okCount, failCount = 0, 0
for _, pair in ipairs(flags) do
	if try(pair[1], pair[2]) then
		okCount = okCount + 1
	else
		failCount = failCount + 1
	end
end

-- executor fps unlock
pcall(function()
	if type(setfpscap) == "function" then
		setfpscap(0) -- 0 = unlimited on many executors
	end
end)
pcall(function()
	if type(setfpscap) == "function" then
		setfpscap(999)
	end
end)

-- ========== REAL client boost (always works) ==========
pcall(function()
	settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
end)

pcall(function()
	local UserSettings = UserSettings()
	local gs = UserSettings:GetService("UserGameSettings")
	gs.SavedQualityLevel = Enum.SavedQualitySetting.QualityLevel1
end)

-- Lighting kill
pcall(function()
	local lighting = game:GetService("Lighting")
	lighting.GlobalShadows = false
	lighting.FogEnd = 9e9
	lighting.FogStart = 9e9
	lighting.Brightness = 2
	lighting.EnvironmentDiffuseScale = 0
	lighting.EnvironmentSpecularScale = 0
	for _, fx in ipairs(lighting:GetChildren()) do
		if fx:IsA("PostEffect") or fx:IsA("BloomEffect") or fx:IsA("BlurEffect")
			or fx:IsA("SunRaysEffect") or fx:IsA("DepthOfFieldEffect")
			or fx:IsA("ColorCorrectionEffect") then
			fx.Enabled = false
		end
	end
	local atm = lighting:FindFirstChildOfClass("Atmosphere")
	if atm then
		atm.Density = 0
		atm.Haze = 0
		atm.Glare = 0
	end
	local clouds = lighting:FindFirstChildOfClass("Clouds")
	if clouds then clouds.Enabled = false end
end)

-- one-shot clean + continuous
local function cleanDescendants(root)
	for _, d in ipairs(root:GetDescendants()) do
		if d:IsA("ParticleEmitter") or d:IsA("Trail") or d:IsA("Beam")
			or d:IsA("Smoke") or d:IsA("Fire") or d:IsA("Sparkles") then
			pcall(function() d.Enabled = false end)
			pcall(function() d:Destroy() end)
		elseif d:IsA("PointLight") or d:IsA("SpotLight") or d:IsA("SurfaceLight") then
			pcall(function() d.Enabled = false end)
		elseif d:IsA("Explosion") then
			pcall(function() d:Destroy() end)
		end
	end
end

pcall(function()
	cleanDescendants(workspace)
	cleanDescendants(game:GetService("Players"))
end)

task.spawn(function()
	while task.wait(2.5) do
		pcall(function()
			cleanDescendants(workspace)
		end)
	end
end)

-- reduce character visual load a bit
pcall(function()
	local lp = game:GetService("Players").LocalPlayer
	local function onChar(char)
		task.wait(0.3)
		for _, d in ipairs(char:GetDescendants()) do
			if d:IsA("ParticleEmitter") or d:IsA("Trail") or d:IsA("Beam") then
				pcall(function() d:Destroy() end)
			end
		end
	end
	if lp.Character then onChar(lp.Character) end
	lp.CharacterAdded:Connect(onChar)
end)

print(string.format("[op fflags] setfflag applied:%d failed:%d", okCount, failCount))
print("[op fflags] client: QualityLevel1 + Lighting stripped + particles loop ON")
print("[op note] Real ping comes from server distance / WiFi. Flags for ping are mostly placebo after allowlist.")
