-- OP FPS + network fflags (executor)
-- tries FULL name and STRIPPED name (executors differ)
-- also applies real client-side quality cuts

local flags = {
	-- FPS / scheduler
	{ "DFIntTaskSchedulerTargetFps", "9999" },
	{ "FIntTaskSchedulerTargetFps", "9999" },
	{ "TaskSchedulerTargetFps", "9999" },
	{ "FFlagTaskSchedulerLimitTargetFpsTo2402", "False" },
	{ "TaskSchedulerLimitTargetFpsTo2402", "False" },

	-- render / quality
	{ "FFlagDisablePostFx", "True" },
	{ "DisablePostFx", "True" },
	{ "FIntRenderShadowIntensity", "0" },
	{ "RenderShadowIntensity", "0" },
	{ "FIntRenderLocalShadowQuality", "0" },
	{ "DFFlagTextureQualityOverrideEnabled", "True" },
	{ "TextureQualityOverrideEnabled", "True" },
	{ "DFIntTextureQualityOverride", "0" },
	{ "TextureQualityOverride", "0" },
	{ "DFIntDebugFRMQualityLevelOverride", "1" },
	{ "DebugFRMQualityLevelOverride", "1" },
	{ "FIntTerrainArraySliceSize", "0" },
	{ "TerrainArraySliceSize", "0" },
	{ "FIntDebugForceMSAASamples", "0" },
	{ "DebugForceMSAASamples", "0" },
	{ "FIntFRMMinGrassDistance", "0" },
	{ "FIntFRMMaxGrassDistance", "0" },
	{ "FIntRenderGrassDetailStrands", "0" },
	{ "FIntRenderGrassHeightScaler", "0" },
	{ "FFlagDebugSkyGray", "True" },
	{ "DFFlagDebugPauseVoxelizer", "True" },
	{ "FFlagFastGPULightCulling3", "True" },
	{ "DFFlagDisableDPIScale", "True" },

	-- network (may be ignored; still try)
	{ "DFIntConnectionMTUSize", "1492" },
	{ "ConnectionMTUSize", "1492" },
	{ "DFIntMaxProcessPacketsJobScaling", "10000" },
	{ "MaxProcessPacketsJobScaling", "10000" },
	{ "DFIntMaxProcessPacketsStepsPerCyclic", "5000" },
	{ "MaxProcessPacketsStepsPerCyclic", "5000" },
	{ "DFIntPlayerNetworkUpdateRate", "60" },
	{ "PlayerNetworkUpdateRate", "60" },
	{ "DFIntNetworkLatencyTolerance", "1" },
	{ "NetworkLatencyTolerance", "1" },
	{ "DFIntNetworkPrediction", "120" },
	{ "NetworkPrediction", "120" },
	{ "DFIntOptimizePingThreshold", "50" },
	{ "OptimizePingThreshold", "50" },
	{ "FFlagOptimizeNetwork", "True" },
	{ "OptimizeNetwork", "True" },
	{ "FFlagOptimizeNetworkRouting", "True" },
	{ "OptimizeNetworkRouting", "True" },
	{ "FFlagOptimizeNetworkTransport", "True" },
	{ "OptimizeNetworkTransport", "True" },
	{ "DFIntRakNetLoopMs", "1" },
	{ "RakNetLoopMs", "1" },
	{ "FIntRakNetResendBufferArrayLength", "128" },
	{ "RakNetResendBufferArrayLength", "128" },
	{ "DFIntRakNetResendRttMultiple", "1" },
	{ "DFIntWaitOnRecvFromLoopEndedMS", "100" },
	{ "DFIntWaitOnUpdateNetworkLoopEndedMS", "100" },
}

local function try(name, value)
	if not setfflag then return false end
	local ok = pcall(function()
		setfflag(name, tostring(value))
	end)
	return ok
end

local okCount, failCount = 0, 0
local worked = {}

for _, pair in ipairs(flags) do
	local name, value = pair[1], pair[2]
	if try(name, value) then
		okCount = okCount + 1
		table.insert(worked, name)
	else
		failCount = failCount + 1
	end
end

-- executor fps cap if available
pcall(function()
	if setfpscap then setfpscap(999) end
end)

-- real client boost (always works)
pcall(function()
	settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
end)

pcall(function()
	local lighting = game:GetService("Lighting")
	for _, fx in ipairs(lighting:GetChildren()) do
		if fx:IsA("BloomEffect") or fx:IsA("BlurEffect") or fx:IsA("SunRaysEffect") or fx:IsA("DepthOfFieldEffect") then
			fx.Enabled = false
		end
	end
	if lighting:FindFirstChild("Atmosphere") then
		lighting.Atmosphere.Density = 0
		lighting.Atmosphere.Haze = 0
	end
end)

-- strip particles continuously (fps)
task.spawn(function()
	local ws = workspace
	while true do
		for _, d in ipairs(ws:GetDescendants()) do
			if d:IsA("ParticleEmitter") or d:IsA("Trail") or d:IsA("Beam") or d:IsA("Smoke") or d:IsA("Fire") or d:IsA("Sparkles") then
				pcall(function() d:Destroy() end)
			end
		end
		task.wait(3)
	end
end)

print("[op fflags] setfflag ok:", okCount, "fail:", failCount)
if #worked > 0 then
	print("[op fflags] worked examples:", table.concat(worked, ", "):sub(1, 200))
end
print("[op fflags] client quality + particle clean ON")
print("[op note] ping flags often do nothing (allowlist). real ping = server/wifi")
