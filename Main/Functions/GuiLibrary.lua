-- GuiLibrary bootstrap: load upstream RedZ lib then patch Close to float button
local src = game:HttpGet("https://raw.githubusercontent.com/qwertyui-is-back/Bloxstrap/refs/heads/main/Main/Functions/GuiLibrary.lua", true)
local redzlib = loadstring(src)()

-- patch MakeWindow so CloseBtn hides + floating reopen instead of Destroy
local oldMake = redzlib.MakeWindow
function redzlib:MakeWindow(configs)
	local Window = oldMake(self, configs)
	local oldClose = Window.CloseBtn
	function Window:CloseBtn()
		local sg = game:GetService("CoreGui"):FindFirstChild("redz Library V5")
		if not sg then return end
		local mainFrame = nil
		for _, d in ipairs(sg:GetDescendants()) do
			if d:IsA("Frame") and d.Name == "MainFrame" then
				mainFrame = d
				break
			end
		end
		-- fallback: hide whole library UI via first large frame
		if not mainFrame then
			for _, d in ipairs(sg:GetChildren()) do
				if d:IsA("Frame") then mainFrame = d break end
			end
		end
		if mainFrame then mainFrame.Visible = false end

		if not sg:FindFirstChild("FloatReopen") then
			local float = Instance.new("TextButton")
			float.Name = "FloatReopen"
			float.Size = UDim2.fromOffset(48, 48)
			float.Position = UDim2.new(0, 16, 0.5, -24)
			float.BackgroundColor3 = Color3.fromRGB(88, 101, 242)
			float.Text = "BS"
			float.TextColor3 = Color3.fromRGB(255, 255, 255)
			float.Font = Enum.Font.GothamBold
			float.TextSize = 14
			float.AutoButtonColor = true
			float.ZIndex = 100
			float.Parent = sg
			Instance.new("UICorner", float).CornerRadius = UDim.new(1, 0)
			float.Active = true
			float.Draggable = true
			float.MouseButton1Click:Connect(function()
				if mainFrame then
					mainFrame.Visible = not mainFrame.Visible
				else
					sg.Enabled = not sg.Enabled
					sg.Enabled = true
				end
			end)
		end
		local fr = sg:FindFirstChild("FloatReopen")
		if fr then fr.Visible = true end
	end
	return Window
end

return redzlib
