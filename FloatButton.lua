--[[
  Always-on floating BS button
  - survives CoreGui restrictions better
  - tries PlayerGui + CoreGui
  - big, high ZIndex, always visible
  - toggles redz Library V5 or any ScreenGui named like Bloxstrap/redz
]]

local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local lp = Players.LocalPlayer
local pg = lp:WaitForChild("PlayerGui", 10)

-- destroy old copies
for _, parent in ipairs({CoreGui, pg}) do
	pcall(function()
		local old = parent:FindFirstChild("BS_FloatUI")
		if old then old:Destroy() end
	end)
end

local function makeGui(parent)
	local gui = Instance.new("ScreenGui")
	gui.Name = "BS_FloatUI"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.DisplayOrder = 999999
	gui.Parent = parent
	return gui
end

local gui
local okCore = pcall(function()
	gui = makeGui(CoreGui)
end)
if not okCore or not gui or not gui.Parent then
	gui = makeGui(pg)
end

local btn = Instance.new("TextButton")
btn.Name = "Float"
btn.Size = UDim2.fromOffset(64, 64)
btn.Position = UDim2.new(0, 20, 0.42, 0)
btn.AnchorPoint = Vector2.new(0, 0)
btn.BackgroundColor3 = Color3.fromRGB(88, 101, 242)
btn.BackgroundTransparency = 0.05
btn.Text = "BS"
btn.TextColor3 = Color3.new(1, 1, 1)
btn.Font = Enum.Font.GothamBold
btn.TextSize = 18
btn.AutoButtonColor = true
btn.ZIndex = 100
btn.Active = true
btn.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(1, 0)
corner.Parent = btn

local stroke = Instance.new("UIStroke")
stroke.Thickness = 2.5
stroke.Color = Color3.fromRGB(15, 15, 25)
stroke.Parent = btn

-- drag (mouse + touch)
local dragging, dragStart, startPos
btn.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStart = input.Position
		startPos = btn.Position
		local conn
		conn = input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then
				dragging = false
				if conn then conn:Disconnect() end
			end
		end)
	end
end)

UIS.InputChanged:Connect(function(input)
	if not dragging then return end
	if input.UserInputType == Enum.UserInputType.MouseMovement
		or input.UserInputType == Enum.UserInputType.Touch then
		local delta = input.Position - dragStart
		btn.Position = UDim2.new(
			startPos.X.Scale, startPos.X.Offset + delta.X,
			startPos.Y.Scale, startPos.Y.Offset + delta.Y
		)
	end
end)

local function findMenu()
	-- redz library used by Bloxstrap
	local sg = CoreGui:FindFirstChild("redz Library V5")
	if sg then return sg end
	-- common alternates
	for _, name in ipairs({"redz Library V5", "Bloxstrap", "BloxstrapUI", "redz"}) do
		local g = CoreGui:FindFirstChild(name) or (pg and pg:FindFirstChild(name))
		if g then return g end
	end
	-- last resort: any ScreenGui with a MainFrame inside CoreGui
	for _, child in ipairs(CoreGui:GetChildren()) do
		if child:IsA("ScreenGui") and child.Name ~= "BS_FloatUI" then
			if child:FindFirstChild("MainFrame", true) then
				return child
			end
		end
	end
	return nil
end

local function toggleMenu()
	local sg = findMenu()
	if not sg then
		pcall(function()
			game:GetService("StarterGui"):SetCore("SendNotification", {
				Title = "BS Float",
				Text = "Menu no encontrado. Ejecuta Initiate.lua primero.",
				Duration = 5,
			})
		end)
		print("[float] no menu found")
		return
	end

	-- prefer MainFrame.Visible
	local mainFrame = sg:FindFirstChild("MainFrame", true)
	if mainFrame and mainFrame:IsA("GuiObject") then
		mainFrame.Visible = not mainFrame.Visible
		btn.BackgroundColor3 = mainFrame.Visible
			and Color3.fromRGB(40, 160, 70)
			or Color3.fromRGB(88, 101, 242)
		return
	end

	-- fallback ScreenGui.Enabled
	sg.Enabled = not sg.Enabled
	btn.BackgroundColor3 = sg.Enabled
		and Color3.fromRGB(40, 160, 70)
		or Color3.fromRGB(88, 101, 242)
end

btn.MouseButton1Click:Connect(toggleMenu)

-- keep button on top if something steals DisplayOrder
task.spawn(function()
	while gui and gui.Parent do
		gui.DisplayOrder = 999999
		btn.Visible = true
		task.wait(5)
	end
end)

print("[float] BS button ready @", gui.Parent and gui.Parent:GetFullName() or "?")
