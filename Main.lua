local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer

-- // SETTINGS // --
local SETTINGS = {
	ESP_Enabled = false,
	HB_Enabled = false,
	HB_Size = 25,
	Rainbow_Speed = 3,
	WalkSpeed = 16,
	JumpPower = 50
}

local _RainbowColor = Color3.new(1, 1, 1)

-- // UI SETUP // --
local ScreenGui = Instance.new("ScreenGui", LocalPlayer:WaitForChild("PlayerGui"))
ScreenGui.Name = "StudioSim_V3"
ScreenGui.ResetOnSpawn = false

local Main = Instance.new("Frame", ScreenGui)
Main.Size = UDim2.new(0, 240, 0, 420) -- Tall enough for all inputs
Main.Position = UDim2.new(0.5, -120, 0.5, -210)
Main.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
Main.BorderSizePixel = 0
Main.Active = true
Main.Draggable = true

local UICorner = Instance.new("UICorner", Main)
UICorner.CornerRadius = UDim.new(0, 10)

local Title = Instance.new("TextLabel", Main)
Title.Size = UDim2.new(1, 0, 0, 40)
Title.Text = "DEVELOPER PANEL"
Title.Font = Enum.Font.GothamBlack
Title.TextColor3 = Color3.new(1, 1, 1)
Title.TextSize = 16
Title.BackgroundTransparency = 1

-- // HELPER: CREATE INPUT BOX // --
local function createInput(placeholder, y, callback)
	local box = Instance.new("TextBox", Main)
	box.Size = UDim2.new(0.9, 0, 0, 35)
	box.Position = UDim2.new(0.05, 0, 0, y)
	box.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
	box.Font = Enum.Font.GothamBold
	box.PlaceholderText = placeholder
	box.Text = ""
	box.TextColor3 = Color3.new(1, 1, 1)
	box.TextSize = 13
	Instance.new("UICorner", box)
	box.FocusLost:Connect(function() callback(box) end)
	return box
end

-- // UI ELEMENTS // --
local espBtn = Instance.new("TextButton", Main)
espBtn.Size = UDim2.new(0.9, 0, 0, 35)
espBtn.Position = UDim2.new(0.05, 0, 0, 50)
espBtn.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
espBtn.Font = Enum.Font.GothamBold
espBtn.Text = "ESP: OFF"
espBtn.TextColor3 = Color3.new(1, 0, 0)
Instance.new("UICorner", espBtn)

local hbBtn = Instance.new("TextButton", Main)
hbBtn.Size = UDim2.new(0.9, 0, 0, 35)
hbBtn.Position = UDim2.new(0.05, 0, 0, 95)
hbBtn.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
hbBtn.Font = Enum.Font.GothamBold
hbBtn.Text = "HITBOX: OFF"
hbBtn.TextColor3 = Color3.new(1, 0, 0)
Instance.new("UICorner", hbBtn)

-- Input Fields
createInput("Hitbox Size (Default 25)", 140, function(box)
	local n = tonumber(box.Text)
	if n then SETTINGS.HB_Size = math.clamp(n, 2, 100) end
	box.Text = "Size: " .. SETTINGS.HB_Size
end)

createInput("WalkSpeed (Default 16)", 185, function(box)
	local n = tonumber(box.Text)
	if n then SETTINGS.WalkSpeed = n end
	box.Text = "Speed: " .. SETTINGS.WalkSpeed
end)

createInput("JumpPower (Default 50)", 230, function(box)
	local n = tonumber(box.Text)
	if n then SETTINGS.JumpPower = n end
	box.Text = "Jump: " .. SETTINGS.JumpPower
end)

-- Credit Footer
local Credit = Instance.new("TextLabel", Main)
Credit.Size = UDim2.new(1, 0, 0, 30)
Credit.Position = UDim2.new(0, 0, 1, -35)
Credit.Text = "Made by 0xScrT"
Credit.Font = Enum.Font.GothamBold
Credit.TextColor3 = Color3.fromRGB(255, 0, 0)
Credit.TextSize = 14
Credit.BackgroundTransparency = 1

-- // LOGIC // --

espBtn.MouseButton1Click:Connect(function()
	SETTINGS.ESP_Enabled = not SETTINGS.ESP_Enabled
	espBtn.Text = SETTINGS.ESP_Enabled and "ESP: ON" or "ESP: OFF"
	espBtn.TextColor3 = SETTINGS.ESP_Enabled and Color3.new(0, 1, 0) or Color3.new(1, 0, 0)
end)

hbBtn.MouseButton1Click:Connect(function()
	SETTINGS.HB_Enabled = not SETTINGS.HB_Enabled
	hbBtn.Text = SETTINGS.HB_Enabled and "HITBOX: ON" or "HITBOX: OFF"
	hbBtn.TextColor3 = SETTINGS.HB_Enabled and Color3.new(0, 1, 0) or Color3.new(1, 0, 0)
end)

UserInputService.InputBegan:Connect(function(i, g)
	if not g and i.KeyCode == Enum.KeyCode.F then Main.Visible = not Main.Visible end
end)

RunService.RenderStepped:Connect(function()
	-- Rainbow
	local hue = (tick() % SETTINGS.Rainbow_Speed) / SETTINGS.Rainbow_Speed
	_RainbowColor = Color3.fromHSV(hue, 1, 1)

	-- Update Local Character (Speed/Jump)
	if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
		local hum = LocalPlayer.Character.Humanoid
		hum.WalkSpeed = SETTINGS.WalkSpeed
		hum.JumpPower = SETTINGS.JumpPower
	end

	-- Update Players (ESP/Hitbox)
	for _, v in pairs(Players:GetPlayers()) do
		if v ~= LocalPlayer and v.Character then
			local char = v.Character
			local hrp = char:FindFirstChild("HumanoidRootPart")
			
			-- Rainbow ESP
			local hl = char:FindFirstChild("DevHighlight")
			if SETTINGS.ESP_Enabled then
				if not hl then
					hl = Instance.new("Highlight", char)
					hl.Name = "DevHighlight"
					hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
				end
				hl.FillColor = _RainbowColor
				hl.OutlineColor = _RainbowColor
			elseif hl then hl:Destroy() end
			
			-- Hitbox Expander
			if hrp then
				if SETTINGS.HB_Enabled then
					hrp.Size = Vector3.new(SETTINGS.HB_Size, SETTINGS.HB_Size, SETTINGS.HB_Size)
					hrp.Transparency = 0.7
					hrp.Color = _RainbowColor
					hrp.Material = Enum.Material.ForceField
					hrp.CanCollide = false
				else
					if hrp.Size.X > 5 then
						hrp.Size = Vector3.new(2, 2, 1)
						hrp.Transparency = 1
					end
				end
			end
		end
	end
end)
