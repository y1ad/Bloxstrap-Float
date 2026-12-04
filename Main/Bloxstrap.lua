if not isfile("Bloxstrap/FFlags.json") then writefile("Bloxstrap/FFlags.json", "[]") end
local function loadFunction(func: string)
return loadstring(game:HttpGet("https://raw.githubusercontent.com/y1ad/Bloxstrap-Float/refs/heads/main/Main/Functions/"..func..".lua"))()
end
local loadFunc = loadFunction
local cloneref = cloneref or function(...) return ... end
local players = cloneref(game:GetService('Players'))
local lplr = cloneref(game:GetService('Players')).LocalPlayer;
local HttpService = cloneref(game.GetService(game, "HttpService"))
local UserInputService = cloneref(game.GetService(game, "UserInputService"))
local getgenv = getgenv or _G
local files = {}
local writefile = writefile or function(name, src) files[name] = src end
local isfile = isfile or function(file) return readfile and pcall(readfile, file) and true or false end

getgenv().Bloxstrap = {}
Bloxstrap.TouchEnabled = UserInputService.TouchEnabled
Bloxstrap.Config = setmetatable({
    OofSound = false,
    FPS = 120,
    AntiAliasingQuality = "Automatic",
    LightingTechnology = "Chosen by game",
    TextureQuality = "Automatic",
    DisablePlayerShadows = false,
    DisablePostFX = false,
    DisableTerrainTextures = false,
    GraySky = false,
    Desync = false,
    HitregFix = false,
    customfonttoggle = false,
    customfontroblox = '',
    customtopbar = false,
    CustomFont = '',
    CameraSensitivity = 1,
    CrosshairImage = '',
    TouchUiSize = 1
}, { __index = function(s, i) s[i] = false return s[i] end })
local conf = Bloxstrap.Config
Bloxstrap.canUpdate = false
Bloxstrap.UpdateConfig = function(obj, val)
if not Bloxstrap.canUpdate then Bloxstrap.Config = conf return end
Bloxstrap.Config[obj] = val
end
Bloxstrap.SaveConfig = function()
    return writefile("Bloxstrap/Main/Configs/Default.json", HttpService:JSONEncode(Bloxstrap.Config))
end
if isfile("Bloxstrap/Main/Configs/Default.json") then
    pcall(function()
        Bloxstrap.Config = HttpService:JSONDecode(readfile("Bloxstrap/Main/Configs/Default.json"))
        conf = Bloxstrap.Config
    end)
end

local notif = function(a, b)
    pcall(function()
        cloneref(game:GetService("StarterGui")):SetCore("SendNotification", {
            Title = 'Bloxstrap',
            Text = a,
            Duration = b or 6
        })
    end)
end
Bloxstrap.error = notif
Bloxstrap.success = notif
Bloxstrap.info = notif
Bloxstrap.ToggleFFlag = loadFunc("ToggleFFlag")
Bloxstrap.GetFFlag = loadFunc("GetFFlag")

Bloxstrap.start = function(vis)
vis = vis
if vis == nil then vis = true end

if not vis then
    pcall(function()
        setidentity(8)
        game:GetService('CoreGui')["redz Library V5"].Enabled = false
    end)
end

getgenv().errorlog = getgenv().errorlog or "Bloxstrap/Logs/crashlog"..HttpService:GenerateGUID(false)..".txt"
local GUI = loadfile('Bloxstrap/Main/Functions/GuiLibrary.lua')()
local main = GUI:MakeWindow({
    Title = "Bloxstrap",
    SubTitle = "Float",
    SaveFolder = "Bloxstrap/Main/Configs"
})
main:Visible(vis)

local EngineSettings = main:MakeTab({"Engine Settings", "flag"})
local FastFlags = main:MakeTab({"Mods", "wrench"})
local Appearance = main:MakeTab({"Appearance", "paintbrush-2"})

EngineSettings:AddSection('Performance')
EngineSettings:AddToggle({
    Name = 'OP FPS Boost',
    Description = 'Applies high FPS + low quality render flags',
    Default = false,
    Callback = function(call)
        if call then
            Bloxstrap.ToggleFFlag('DFIntTaskSchedulerTargetFps', '9999')
            Bloxstrap.ToggleFFlag('FFlagDisablePostFx', 'True')
            Bloxstrap.ToggleFFlag('DFFlagTextureQualityOverrideEnabled', 'True')
            Bloxstrap.ToggleFFlag('DFIntTextureQualityOverride', '1')
            Bloxstrap.ToggleFFlag('FIntRenderShadowIntensity', '0')
            Bloxstrap.ToggleFFlag('FIntTerrainArraySliceSize', '0')
            Bloxstrap.ToggleFFlag('DisablePostFX', 'True')
            Bloxstrap.ToggleFFlag('DisableTerrainTextures', 'True')
            pcall(function() settings().Rendering.QualityLevel = Enum.QualityLevel.Level01 end)
            notif('OP FPS flags applied')
        end
    end
})
EngineSettings:AddToggle({
    Name = 'OP Ping Boost',
    Description = 'Network / packet processing flags',
    Default = false,
    Callback = function(call)
        if call then
            Bloxstrap.ToggleFFlag('DFIntConnectionMTUSize', '1492')
            Bloxstrap.ToggleFFlag('DFIntMaxProcessPacketsJobScaling', '10000')
            Bloxstrap.ToggleFFlag('DFIntMaxProcessPacketsStepsPerCyclic', '5000')
            Bloxstrap.ToggleFFlag('DFIntPlayerNetworkUpdateRate', '60')
            Bloxstrap.ToggleFFlag('DFIntNetworkLatencyTolerance', '1')
            Bloxstrap.ToggleFFlag('DFIntNetworkPrediction', '120')
            Bloxstrap.ToggleFFlag('DFIntOptimizePingThreshold', '50')
            Bloxstrap.ToggleFFlag('FFlagOptimizeNetwork', 'True')
            Bloxstrap.ToggleFFlag('FFlagOptimizeNetworkRouting', 'True')
            Bloxstrap.ToggleFFlag('FFlagOptimizeNetworkTransport', 'True')
            Bloxstrap.ToggleFFlag('DFIntRakNetLoopMs', '1')
            notif('OP Ping flags applied')
        end
    end
})

FastFlags:AddSection('Quick')
FastFlags:AddButton({
    Name = 'Apply All OP FFlags from JSON',
    Callback = function()
        pcall(function()
            local data = HttpService:JSONDecode(readfile('Bloxstrap/FFlags.json'))
            for k,v in pairs(data) do
                pcall(function() Bloxstrap.ToggleFFlag(k, tostring(v)) end)
            end
            notif('FFlags.json applied')
        end)
    end
})

Appearance:AddSection('UI')
Appearance:AddParagraph({
    Title = 'Floating reopen',
    Text = 'Click X on the window to hide it. A floating BS button appears to reopen.'
})

Bloxstrap.canUpdate = true
notif('Bloxstrap Float loaded')
end

Bloxstrap.Visible = function(callback)
    pcall(function()
        game:GetService('CoreGui')["redz Library V5"].Enabled = callback and true or false
    end)
end

return Bloxstrap
