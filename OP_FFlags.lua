-- op fps + ping fflags (standalone)
local flags = {
	DFIntTaskSchedulerTargetFps = "9999",
	FFlagTaskSchedulerLimitTargetFpsTo2402 = "False",
	FFlagDisablePostFx = "True",
	DFFlagTextureQualityOverrideEnabled = "True",
	DFIntTextureQualityOverride = "1",
	FIntRenderShadowIntensity = "0",
	FIntTerrainArraySliceSize = "0",
	DFIntDebugFRMQualityLevelOverride = "1",
	DFIntConnectionMTUSize = "1492",
	DFIntMaxProcessPacketsJobScaling = "10000",
	DFIntMaxProcessPacketsStepsPerCyclic = "5000",
	DFIntMaxProcessPacketsStepsAccumulated = "0",
	DFIntPlayerNetworkUpdateRate = "60",
	DFIntPlayerNetworkUpdateQueueSize = "20",
	DFIntNetworkLatencyTolerance = "1",
	DFIntNetworkPrediction = "120",
	DFIntOptimizePingThreshold = "50",
	FFlagOptimizeNetwork = "True",
	FFlagOptimizeNetworkRouting = "True",
	FFlagOptimizeNetworkTransport = "True",
	DFIntRakNetLoopMs = "1",
	DFIntRakNetResendRttMultiple = "1",
	FIntRakNetResendBufferArrayLength = "128",
	DFIntWaitOnRecvFromLoopEndedMS = "100",
	DFIntWaitOnUpdateNetworkLoopEndedMS = "100",
	DFIntS2PhysicsSenderRate = "15",
	DisablePlayerShadows = "True",
	DisablePostFX = "True",
	DisableTerrainTextures = "True",
}

local function strip(name)
	return name
		:gsub("DFInt", "")
		:gsub("DFFlag", "")
		:gsub("FFlag", "")
		:gsub("FInt", "")
		:gsub("DFString", "")
		:gsub("FString", "")
end

local ok, err = 0, 0
for name, value in pairs(flags) do
	local key = strip(name)
	local success = pcall(function()
		if setfflag then
			setfflag(key, tostring(value))
		end
	end)
	if success then
		ok = ok + 1
	else
		err = err + 1
	end
end

pcall(function()
	settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
end)

print("[op fflags] applied:", ok, "failed:", err)
