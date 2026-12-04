local hidegui = getgenv().hideui or false
local cloneref = cloneref or function(...) return (...) end
local httpservice = cloneref(game:GetService("HttpService"))
local base = "https://raw.githubusercontent.com/y1ad/Bloxstrap-Float/refs/heads/main/"

local function getasync(url)
	return game:HttpGet(url, true)
end

makefolder("Bloxstrap")
makefolder("Bloxstrap/Main")
makefolder("Bloxstrap/Main/Functions")
makefolder("Bloxstrap/Main/Configs")
makefolder("Bloxstrap/Main/Fonts")
makefolder("Bloxstrap/Images")

local function install()
	local root = httpservice:JSONDecode(getasync("https://api.github.com/repos/y1ad/Bloxstrap-Float/contents/"))
	for _, v in root do
		if type(v) == "table" and v.name then
			if tostring(v.name):find("%.lua") then
				writefile("Bloxstrap/" .. v.name, "return loadstring(game:HttpGet('" .. base .. v.name .. "', true))()")
			elseif tostring(v.name):find("%.mp3") or tostring(v.name):find("%.png") or tostring(v.name):find("%.json") then
				pcall(function()
					writefile("Bloxstrap/" .. v.name, game:HttpGet(base .. v.name))
				end)
			end
		end
	end
	writefile("Bloxstrap/Main/Bloxstrap.lua", "return loadstring(game:HttpGet('" .. base .. "Main/Bloxstrap.lua', true))()")
	local funcs = httpservice:JSONDecode(getasync("https://api.github.com/repos/y1ad/Bloxstrap-Float/contents/Main/Functions"))
	for _, v in funcs do
		if type(v) == "table" and v.name then
			writefile("Bloxstrap/Main/Functions/" .. v.name, "return loadstring(game:HttpGet('" .. base .. "Main/Functions/" .. v.name .. "', true))()")
		end
	end
	if not isfile("Bloxstrap/Main/Configs/Default.json") then
		writefile("Bloxstrap/Main/Configs/Default.json", "{}")
	end
	if not isfile("Bloxstrap/FFlags.json") then
		pcall(function()
			writefile("Bloxstrap/FFlags.json", game:HttpGet(base .. "FFlags.json"))
		end)
	end
end

if (not isfolder("Bloxstrap") or #listfiles("Bloxstrap") <= 6) then
	install()
end

local Bloxstrap = loadfile("Bloxstrap/Main/Bloxstrap.lua")()
Bloxstrap.start()
Bloxstrap.Visible(not hidegui)
