-- standalone floating reopen button (always visible)
-- does not depend on bloxstrap menu

local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local UIS = game:GetService("UserInputService")

local lp = Players.LocalPlayer

-- clean old
pcall(function()
	local old = CoreGui:FindFirstChild("BS_FloatUI")
	if old then old:Destroy() end
end)

local gui = Instance.new("ScreenGui")
gui.Name = "BS_FloatUI"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
pcall(function() gui.Parent = CoreGui end)
if not gui.Parent then
	gui.Parent = lp:WaitForChild("PlayerGui")
end

local btn = Instance.new("TextButton")
btn.Name = "Float"
btn.Size = UDim2.fromOffset(56, 56)
btn.Position = UDim2.new(0, 18, 0.45, 0)
btn.BackgroundColor3 = Color3.fromRGB(88, 101, 242)
btn.Text = "BS"
btn.TextColor3 = Color3.new(1, 1, 1)
btn.Font = Enum.Font.GothamBold
btn.TextSize = 16
btn.AutoButtonColor = true
btn.Parent = gui

Instance.new("UICorner", btn).CornerRadius = UDim.new(1, 0)
local stroke = Instance.new("UIStroke", btn)
stroke.Thickness = 2
stroke.Color = Color3.fromRGB(20, 20, 30)

-- drag
local dragging, start, startPos
btn.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		start = input.Position
		startPos = btn.Position
		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then
				dragging = false
			end
		end)
	end
end)

UIS.InputChanged:Connect(function(input)
	if not dragging then return end
	if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
		local d = input.Position - start
		btn.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
	end
end)

local function toggleMenu()
	-- try redz / bloxstrap gui
	local sg = CoreGui:FindFirstChild("redz Library V5")
	if sg then
		sg.Enabled = not sg.Enabled
		btn.BackgroundColor3 = sg.Enabled and Color3.fromRGB(40, 160, 70) or Color3.fromRGB(88, 101, 242)
		return
	end
	-- fallback: notify
	pcall(function()
		game:GetService("StarterGui"):SetCore("SendNotification", {
			Title = "BS Float",
			Text = "No Bloxstrap menu found. Run Initiate.lua first.",
			Duration = 4,
		})
	end)
end

btn.MouseButton1Click:Connect(toggleMenu)
print("[float] BS button ready")
