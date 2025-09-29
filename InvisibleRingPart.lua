-- ===== SCRIPT ASLI =====
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer
local humanoidRootPart = LocalPlayer.Character:WaitForChild("HumanoidRootPart")

local Folder = Instance.new("Folder", Workspace)
Folder.Name = "BlackHoleFolder"
local Part = Instance.new("Part", Folder)
Part.Anchored = true
Part.CanCollide = false
Part.Transparency = 1
local Attachment1 = Instance.new("Attachment", Part)

if not getgenv().Network then
	getgenv().Network = {BaseParts = {}, Velocity = Vector3.new(14.46262424,14.46262424,14.46262424)}
	Network.RetainPart = function(Part)
		if Part:IsA("BasePart") and Part:IsDescendantOf(Workspace) then
			table.insert(Network.BaseParts, Part)
			Part.CustomPhysicalProperties = PhysicalProperties.new(0,0,0,0,0)
			Part.CanCollide = false
		end
	end
	local function EnablePartControl()
		LocalPlayer.ReplicationFocus = Workspace
		RunService.Heartbeat:Connect(function()
			pcall(function()
				sethiddenproperty(LocalPlayer, "SimulationRadius", math.huge)
				for _, Part in pairs(Network.BaseParts) do
					if Part:IsDescendantOf(Workspace) then
						Part.Velocity = Network.Velocity
					end
				end
			end)
		end)
	end
	EnablePartControl()
end

local function ForcePart(v)
	if v:IsA("BasePart") and not v.Anchored and not v.Parent:FindFirstChildOfClass("Humanoid") 
	   and not v.Parent:FindFirstChild("Head") and v.Name ~= "Handle" then
		for _, x in ipairs(v:GetChildren()) do
			if x:IsA("BodyMover") or x:IsA("RocketPropulsion") then x:Destroy() end
		end
		if v:FindFirstChild("Attachment") then v:FindFirstChild("Attachment"):Destroy() end
		if v:FindFirstChild("AlignPosition") then v:FindFirstChild("AlignPosition"):Destroy() end
		if v:FindFirstChild("Torque") then v:FindFirstChild("Torque"):Destroy() end
		
		v.CanCollide = false
		local Torque = Instance.new("Torque", v)
		Torque.Torque = Vector3.new(1000000,1000000,1000000)
		local AlignPosition = Instance.new("AlignPosition", v)
		local Attachment2 = Instance.new("Attachment", v)
		Torque.Attachment0 = Attachment2
		AlignPosition.MaxForce = math.huge
		AlignPosition.MaxVelocity = math.huge
		AlignPosition.Responsiveness = 800
		AlignPosition.Attachment0 = Attachment2
		AlignPosition.Attachment1 = Attachment1
	end
end

local blackHoleActive = false
local DescendantAddedConnection
local function toggleBlackHole()
	blackHoleActive = not blackHoleActive
	if blackHoleActive then
		Button.Text = "Bring Parts | On"
		for _, v in ipairs(Workspace:GetDescendants()) do pcall(function() ForcePart(v) end) end
		DescendantAddedConnection = Workspace.DescendantAdded:Connect(function(v)
			if blackHoleActive then pcall(function() ForcePart(v) end) end
		end)
		spawn(function()
			while blackHoleActive and RunService.RenderStepped:Wait() do
				if humanoidRootPart and Attachment1 then 
					Attachment1.WorldCFrame = humanoidRootPart.CFrame 
				end
			end
		end)
	else
		Button.Text = "Bring Parts | Off"
		if DescendantAddedConnection then DescendantAddedConnection:Disconnect() end
	end
end

-- ===== GUI PANEL =====
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Parent = PlayerGui

-- PANEL UTAMA
local MainPanel = Instance.new("Frame")
MainPanel.Size = UDim2.new(0,220,0,100)
MainPanel.Position = UDim2.new(0,20,0,20)
MainPanel.BackgroundColor3 = Color3.fromRGB(50,50,50)
MainPanel.BorderSizePixel = 0
MainPanel.Parent = ScreenGui

-- TITLE
local TitleLabel = Instance.new("TextLabel")
TitleLabel.Size = UDim2.new(1,0,0,40)
TitleLabel.Position = UDim2.new(0,0,0,0)
TitleLabel.BackgroundColor3 = Color3.fromRGB(255,0,0)
TitleLabel.Text = "KING BERLIAN👑"
TitleLabel.TextColor3 = Color3.fromRGB(0,170,255)
TitleLabel.Font = Enum.Font.SourceSansBold
TitleLabel.TextSize = 18
TitleLabel.Parent = MainPanel

-- Animasi teks biru menyala
spawn(function()
	while true do
		for i=0,1,0.05 do
			TitleLabel.TextColor3 = Color3.fromRGB(0, math.floor(170 + 85*i), 255)
			wait(0.05)
		end
		for i=0,1,0.05 do
			TitleLabel.TextColor3 = Color3.fromRGB(0, math.floor(255 - 85*i), 255)
			wait(0.05)
		end
	end
end)

-- BUTTON
local Button = Instance.new("TextButton")
Button.Size = UDim2.new(1, -20,0,40)
Button.Position = UDim2.new(0,10,0,50)
Button.Text = "Bring Parts | Off"
Button.BackgroundColor3 = Color3.fromRGB(50,150,255)
Button.TextColor3 = Color3.fromRGB(255,255,255)
Button.Font = Enum.Font.SourceSansBold
Button.TextSize = 16
Button.Parent = MainPanel

-- Hubungkan Button dengan toggleBlackHole
Button.MouseButton1Click:Connect(function()
	toggleBlackHole()
	if blackHoleActive then 
		Button.Text = "Bring Parts | On" 
	else 
		Button.Text = "Bring Parts | Off" 
	end
end)

-- DRAG PANEL
local dragging, dragInput, dragStart, startPos
MainPanel.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStart = input.Position
		startPos = MainPanel.Position
		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then dragging = false end
		end)
	end
end)
MainPanel.InputChanged:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then dragInput = input end
end)
game:GetService("RunService").RenderStepped:Connect(function()
	if dragging and dragInput then
		local delta = dragInput.Position - dragStart
		MainPanel.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X,
										startPos.Y.Scale, startPos.Y.Offset + delta.Y)
	end
end)
