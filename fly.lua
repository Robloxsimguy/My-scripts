local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

local flying = false
local flySpeed = 50
local bodyVelocity = nil
local bodyGyro = nil

-- Create Mobile-Friendly GUI (Delta / Executor compatible)
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "MobileFlyGui"
screenGui.ResetOnSpawn = false
screenGui.DisplayOrder = 999
screenGui.Parent = (gethui and gethui()) or game:GetService("CoreGui") or player:WaitForChild("PlayerGui")

local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 150, 0, 85)
mainFrame.Position = UDim2.new(0, 15, 0.4, 0)
mainFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Draggable = true
mainFrame.Parent = screenGui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 10)
corner.Parent = mainFrame

local toggleButton = Instance.new("TextButton")
toggleButton.Size = UDim2.new(1, -16, 0, 36)
toggleButton.Position = UDim2.new(0, 8, 0, 8)
toggleButton.BackgroundColor3 = Color3.fromRGB(45, 45, 60)
toggleButton.TextColor3 = Color3.fromRGB(255, 255, 255)
toggleButton.Font = Enum.Font.GothamBold
toggleButton.TextSize = 14
toggleButton.Text = "Fly: OFF"
toggleButton.Parent = mainFrame

local toggleCorner = Instance.new("UICorner")
toggleCorner.CornerRadius = UDim.new(0, 8)
toggleCorner.Parent = toggleButton

local minusBtn = Instance.new("TextButton")
minusBtn.Size = UDim2.new(0, 36, 0, 28)
minusBtn.Position = UDim2.new(0, 8, 0, 50)
minusBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 60)
minusBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
minusBtn.Font = Enum.Font.GothamBold
minusBtn.TextSize = 16
minusBtn.Text = "-"
minusBtn.Parent = mainFrame

local speedLabel = Instance.new("TextLabel")
speedLabel.Size = UDim2.new(0, 54, 0, 28)
speedLabel.Position = UDim2.new(0, 48, 0, 50)
speedLabel.BackgroundTransparency = 1
speedLabel.TextColor3 = Color3.fromRGB(220, 220, 220)
speedLabel.Font = Enum.Font.GothamSemibold
speedLabel.TextSize = 13
speedLabel.Text = "Spd: " .. flySpeed
speedLabel.Parent = mainFrame

local plusBtn = Instance.new("TextButton")
plusBtn.Size = UDim2.new(0, 36, 0, 28)
plusBtn.Position = UDim2.new(0, 106, 0, 50)
plusBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 60)
plusBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
plusBtn.Font = Enum.Font.GothamBold
plusBtn.TextSize = 16
plusBtn.Text = "+"
plusBtn.Parent = mainFrame

local function stopFlying()
	flying = false
	toggleButton.Text = "Fly: OFF"
	toggleButton.BackgroundColor3 = Color3.fromRGB(45, 45, 60)
	if bodyVelocity then
		bodyVelocity:Destroy()
		bodyVelocity = nil
	end
	if bodyGyro then
		bodyGyro:Destroy()
		bodyGyro = nil
	end
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid.PlatformStand = false
	end
end

local function startFlying()
	local character = player.Character
	local rootPart = character and character:FindFirstChild("HumanoidRootPart")
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not rootPart or not humanoid then return end

	flying = true
	toggleButton.Text = "Fly: ON"
	toggleButton.BackgroundColor3 = Color3.fromRGB(40, 140, 80)
	humanoid.PlatformStand = true

	bodyVelocity = Instance.new("BodyVelocity")
	bodyVelocity.MaxForce = Vector3.new(1e5, 1e5, 1e5)
	bodyVelocity.Velocity = Vector3.zero
	bodyVelocity.Parent = rootPart

	bodyGyro = Instance.new("BodyGyro")
	bodyGyro.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
	bodyGyro.P = 3000
	bodyGyro.CFrame = rootPart.CFrame
	bodyGyro.Parent = rootPart
end

toggleButton.Activated:Connect(function()
	if flying then
		stopFlying()
	else
		startFlying()
	end
end)

minusBtn.Activated:Connect(function()
	flySpeed = math.max(10, flySpeed - 10)
	speedLabel.Text = "Spd: " .. flySpeed
end)

plusBtn.Activated:Connect(function()
	flySpeed = math.min(300, flySpeed + 10)
	speedLabel.Text = "Spd: " .. flySpeed
end)

RunService.RenderStepped:Connect(function()
	if not flying then return end
	local character = player.Character
	local rootPart = character and character:FindFirstChild("HumanoidRootPart")
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not rootPart or not humanoid or not bodyVelocity or not bodyGyro then return end

	local moveDir = humanoid.MoveDirection
	if moveDir.Magnitude > 0 then
		local camCF = camera.CFrame
		local flatLook = Vector3.new(camCF.LookVector.X, 0, camCF.LookVector.Z)
		if flatLook.Magnitude > 0 then
			flatLook = flatLook.Unit
		end
		local flatRight = Vector3.new(camCF.RightVector.X, 0, camCF.RightVector.Z)
		if flatRight.Magnitude > 0 then
			flatRight = flatRight.Unit
		end

		local forwardInput = moveDir:Dot(flatLook)
		local rightInput = moveDir:Dot(flatRight)
		local flyVector = (camCF.LookVector * forwardInput) + (camCF.RightVector * rightInput)

		if flyVector.Magnitude > 0 then
			bodyVelocity.Velocity = flyVector.Unit * flySpeed
		else
			bodyVelocity.Velocity = Vector3.zero
		end
	else
		bodyVelocity.Velocity = Vector3.zero
	end

	bodyGyro.CFrame = camera.CFrame
end)

player.CharacterAdded:Connect(function()
	stopFlying()
end)
