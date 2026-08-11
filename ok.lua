--// 🌊 Sea Fly Controller - Compact UI
--// LocalScript
--// StarterPlayer > StarterPlayerScripts

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer

--==================================================
-- SETTINGS
--==================================================

local speed = 50
local minSpeed = 10
local maxSpeed = 200
local speedStep = 10

local SEA_IMAGE_ID = "rbxassetid://YOUR_SEA_IMAGE_ID"

local flying = false
local minimized = false

local character
local humanoid
local rootPart

local bodyVelocity
local bodyGyro

local originalCollision = {}

--==================================================
-- CHARACTER
--==================================================

local function setupCharacter(char)
	character = char
	humanoid = char:WaitForChild("Humanoid")
	rootPart = char:WaitForChild("HumanoidRootPart")
end

setupCharacter(
	player.Character or player.CharacterAdded:Wait()
)

--==================================================
-- NOCLIP
--==================================================

local function enableNoclip()

	if not character then
		return
	end

	for _, part in ipairs(character:GetDescendants()) do

		if part:IsA("BasePart") then

			if originalCollision[part] == nil then
				originalCollision[part] = part.CanCollide
			end

			part.CanCollide = false

		end
	end
end

local function disableNoclip()

	for part, oldValue in pairs(originalCollision) do

		if part and part.Parent then
			part.CanCollide = oldValue
		end

	end

	table.clear(originalCollision)
end

--==================================================
-- GUI
--==================================================

local gui = Instance.new("ScreenGui")
gui.Name = "SeaFlyControllerUI"
gui.ResetOnSpawn = false
gui.DisplayOrder = 100
gui.Parent = player:WaitForChild("PlayerGui")

--==================================================
-- MAIN COMPACT WINDOW
--==================================================

local main = Instance.new("Frame")
main.Name = "Main"

-- ⭐ ลดขนาดหน้าต่างให้เล็กลง
main.Size = UDim2.new(0, 270, 0, 105)

main.Position = UDim2.new(0.5, -135, 0.5, -52)

main.BackgroundColor3 = Color3.fromRGB(20, 100, 140)
main.BorderSizePixel = 0
main.Active = true
main.ClipsDescendants = true
main.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 16)
corner.Parent = main

--==================================================
-- SEA BACKGROUND
--==================================================

local seaImage = Instance.new("ImageLabel")
seaImage.Name = "SeaBackground"
seaImage.Size = UDim2.new(1, 0, 1, 0)
seaImage.BackgroundColor3 = Color3.fromRGB(30, 130, 170)
seaImage.BackgroundTransparency = 0
seaImage.Image = SEA_IMAGE_ID
seaImage.ImageTransparency = 0.15
seaImage.ScaleType = Enum.ScaleType.Crop
seaImage.ZIndex = 1
seaImage.Parent = main

local seaCorner = Instance.new("UICorner")
seaCorner.CornerRadius = UDim.new(0, 16)
seaCorner.Parent = seaImage

--==================================================
-- OVERLAY
--==================================================

local overlay = Instance.new("Frame")
overlay.Size = UDim2.new(1, 0, 1, 0)
overlay.BackgroundColor3 = Color3.fromRGB(0, 40, 60)
overlay.BackgroundTransparency = 0.45
overlay.BorderSizePixel = 0
overlay.ZIndex = 2
overlay.Parent = main

local overlayCorner = Instance.new("UICorner")
overlayCorner.CornerRadius = UDim.new(0, 16)
overlayCorner.Parent = overlay

--==================================================
-- TITLE
--==================================================

local title = Instance.new("TextLabel")

title.Size = UDim2.new(1, -85, 0, 32)
title.Position = UDim2.new(0, 12, 0, 4)

title.BackgroundTransparency = 1
title.Text = "🌊  Sea Fly Controller"
title.TextColor3 = Color3.new(1, 1, 1)
title.TextSize = 17
title.Font = Enum.Font.GothamBold
title.TextXAlignment = Enum.TextXAlignment.Left
title.Active = true
title.ZIndex = 3
title.Parent = main

--==================================================
-- DRAG
--==================================================

local dragging = false
local dragStart
local startPos

title.InputBegan:Connect(function(input)

	if input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch then

		dragging = true
		dragStart = input.Position
		startPos = main.Position

	end

end)

title.InputChanged:Connect(function(input)

	if input.UserInputType == Enum.UserInputType.MouseMovement
		or input.UserInputType == Enum.UserInputType.Touch then

		input.Changed:Connect(function()

			if input.UserInputState == Enum.UserInputState.End then
				dragging = false
			end

		end)

	end

end)

UserInputService.InputChanged:Connect(function(input)

	if dragging and (
		input.UserInputType == Enum.UserInputType.MouseMovement
		or input.UserInputType == Enum.UserInputType.Touch
	) then

		local delta = input.Position - dragStart

		main.Position = UDim2.new(
			startPos.X.Scale,
			startPos.X.Offset + delta.X,
			startPos.Y.Scale,
			startPos.Y.Offset + delta.Y
		)

	end

end)

--==================================================
-- MINIMIZE
--==================================================

local minimize = Instance.new("TextButton")

minimize.Size = UDim2.new(0, 28, 0, 28)
minimize.Position = UDim2.new(1, -64, 0, 6)

minimize.BackgroundColor3 = Color3.fromRGB(20, 110, 150)
minimize.BackgroundTransparency = 0.15

minimize.Text = "−"
minimize.TextColor3 = Color3.new(1, 1, 1)
minimize.TextSize = 20
minimize.Font = Enum.Font.GothamBold

minimize.ZIndex = 4
minimize.Parent = main

local minCorner = Instance.new("UICorner")
minCorner.CornerRadius = UDim.new(0, 8)
minCorner.Parent = minimize

--==================================================
-- CLOSE
--==================================================

local close = Instance.new("TextButton")

close.Size = UDim2.new(0, 28, 0, 28)
close.Position = UDim2.new(1, -32, 0, 6)

close.BackgroundColor3 = Color3.fromRGB(190, 55, 55)

close.Text = "X"
close.TextColor3 = Color3.new(1, 1, 1)
close.TextSize = 15
close.Font = Enum.Font.GothamBold

close.ZIndex = 4
close.Parent = main

local closeCorner = Instance.new("UICorner")
closeCorner.CornerRadius = UDim.new(0, 8)
closeCorner.Parent = close

--==================================================
-- ⭐ COMPACT CONTROL ROW
--==================================================

--==================================================
-- FLY BUTTON
--==================================================

local flyButton = Instance.new("TextButton")

flyButton.Size = UDim2.new(0, 115, 0, 38)
flyButton.Position = UDim2.new(0, 12, 0, 48)

flyButton.BackgroundColor3 = Color3.fromRGB(30, 145, 90)

flyButton.Text = "✈️ FLY : OFF"
flyButton.TextColor3 = Color3.new(1, 1, 1)
flyButton.TextSize = 15
flyButton.Font = Enum.Font.GothamBold

flyButton.ZIndex = 4
flyButton.Parent = main

local flyCorner = Instance.new("UICorner")
flyCorner.CornerRadius = UDim.new(0, 9)
flyCorner.Parent = flyButton

--==================================================
-- ⭐ SPEED
--==================================================

local speedLabel = Instance.new("TextLabel")

-- ย้าย Speed ขึ้นมาอยู่ข้างปุ่ม FLY
speedLabel.Size = UDim2.new(0, 70, 0, 28)
speedLabel.Position = UDim2.new(0, 132, 0, 47)

speedLabel.BackgroundTransparency = 1

speedLabel.Text = "Speed: 50"
speedLabel.TextColor3 = Color3.new(1, 1, 1)
speedLabel.TextSize = 14
speedLabel.Font = Enum.Font.GothamBold

speedLabel.ZIndex = 4
speedLabel.Parent = main

--==================================================
-- MINUS
--==================================================

local minus = Instance.new("TextButton")

-- ย้ายขึ้นมาอยู่ข้าง Speed
minus.Size = UDim2.new(0, 25, 0, 30)
minus.Position = UDim2.new(0, 202, 0, 46)

minus.BackgroundColor3 = Color3.fromRGB(20, 100, 145)

minus.Text = "−"
minus.TextColor3 = Color3.new(1, 1, 1)
minus.TextSize = 19
minus.Font = Enum.Font.GothamBold

minus.ZIndex = 4
minus.Parent = main

local minusCorner = Instance.new("UICorner")
minusCorner.CornerRadius = UDim.new(0, 7)
minusCorner.Parent = minus

--==================================================
-- PLUS
--==================================================

local plus = Instance.new("TextButton")

plus.Size = UDim2.new(0, 25, 0, 30)
plus.Position = UDim2.new(0, 231, 0, 46)

plus.BackgroundColor3 = Color3.fromRGB(20, 100, 145)

plus.Text = "+"
plus.TextColor3 = Color3.new(1, 1, 1)
plus.TextSize = 19
plus.Font = Enum.Font.GothamBold

plus.ZIndex = 4
plus.Parent = main

local plusCorner = Instance.new("UICorner")
plusCorner.CornerRadius = UDim.new(0, 7)
plusCorner.Parent = plus

--==================================================
-- SPEED UPDATE
--==================================================

local function updateSpeed()
	speedLabel.Text = "Speed: " .. speed
end

--==================================================
-- START FLY
--==================================================

local function startFly()

	if not rootPart or not humanoid then
		return
	end

	if flying then
		return
	end

	flying = true

	flyButton.Text = "✈️ FLY : ON"

	flyButton.BackgroundColor3 =
		Color3.fromRGB(25, 165, 220)

	humanoid.AutoRotate = false
	humanoid.PlatformStand = true

	enableNoclip()

	--================================================
	-- VELOCITY
	--================================================

	bodyVelocity = Instance.new("BodyVelocity")

	bodyVelocity.Name = "SeaFlyVelocity"

	bodyVelocity.MaxForce = Vector3.new(
		math.huge,
		math.huge,
		math.huge
	)

	bodyVelocity.P = 50000
	bodyVelocity.Velocity = Vector3.zero
	bodyVelocity.Parent = rootPart

	--================================================
	-- GYRO
	--================================================

	bodyGyro = Instance.new("BodyGyro")

	bodyGyro.Name = "SeaFlyGyro"

	bodyGyro.MaxTorque = Vector3.new(
		math.huge,
		math.huge,
		math.huge
	)

	bodyGyro.P = 50000
	bodyGyro.D = 1000
	bodyGyro.CFrame = rootPart.CFrame
	bodyGyro.Parent = rootPart

end

--==================================================
-- STOP FLY
--==================================================

local function stopFly()

	flying = false

	flyButton.Text = "✈️ FLY : OFF"

	flyButton.BackgroundColor3 =
		Color3.fromRGB(30, 145, 90)

	disableNoclip()

	if bodyVelocity then
		bodyVelocity:Destroy()
		bodyVelocity = nil
	end

	if bodyGyro then
		bodyGyro:Destroy()
		bodyGyro = nil
	end

	if humanoid then

		humanoid.PlatformStand = false
		humanoid.AutoRotate = true

		humanoid:ChangeState(
			Enum.HumanoidStateType.GettingUp
		)

	end
end

--==================================================
-- FLY TOGGLE
--==================================================

flyButton.MouseButton1Click:Connect(function()

	if flying then
		stopFly()
	else
		startFly()
	end

end)

--==================================================
-- SPEED +
--==================================================

plus.MouseButton1Click:Connect(function()

	speed = math.min(
		speed + speedStep,
		maxSpeed
	)

	updateSpeed()

end)

--==================================================
-- SPEED -
--==================================================

minus.MouseButton1Click:Connect(function()

	speed = math.max(
		speed - speedStep,
		minSpeed
	)

	updateSpeed()

end)

--==================================================
-- MINIMIZE
--==================================================

minimize.MouseButton1Click:Connect(function()

	minimized = not minimized

	if minimized then

		-- เหลือเฉพาะหัวด้านบน
		main.Size = UDim2.new(0, 270, 0, 42)

		flyButton.Visible = false
		speedLabel.Visible = false
		plus.Visible = false
		minus.Visible = false

		minimize.Text = "+"

	else

		main.Size = UDim2.new(0, 270, 0, 105)

		flyButton.Visible = true
		speedLabel.Visible = true
		plus.Visible = true
		minus.Visible = true

		minimize.Text = "−"

	end

end)

--==================================================
-- CLOSE
--==================================================

close.MouseButton1Click:Connect(function()

	stopFly()
	gui:Destroy()

end)

--==================================================
-- CHARACTER RESPAWN
--==================================================

player.CharacterAdded:Connect(function(char)

	flying = false

	if bodyVelocity then
		bodyVelocity:Destroy()
		bodyVelocity = nil
	end

	if bodyGyro then
		bodyGyro:Destroy()
		bodyGyro = nil
	end

	table.clear(originalCollision)

	setupCharacter(char)

	flyButton.Text = "✈️ FLY : OFF"

	flyButton.BackgroundColor3 =
		Color3.fromRGB(30, 145, 90)

end)

--==================================================
-- ✈️ FULL 3D FLIGHT
--==================================================

RunService.RenderStepped:Connect(function()

	if not flying then
		return
	end

	if not character or not humanoid or not rootPart then
		return
	end

	if not bodyVelocity or not bodyGyro then
		return
	end

	local camera = workspace.CurrentCamera

	if not camera then
		return
	end

	enableNoclip()

	local cameraCFrame = camera.CFrame

	local look = cameraCFrame.LookVector
	local right = cameraCFrame.RightVector

	-- FULL 3D ROTATION
	bodyGyro.CFrame = CFrame.lookAt(
		rootPart.Position,
		rootPart.Position + look,
		cameraCFrame.UpVector
	)

	-- MOVE INPUT
	local moveDirection = humanoid.MoveDirection

	if moveDirection.Magnitude <= 0.01 then

		bodyVelocity.Velocity =
			Vector3.zero

		return
	end

	-- HORIZONTAL LOOK
	local horizontalLook = Vector3.new(
		look.X,
		0,
		look.Z
	)

	-- HORIZONTAL RIGHT
	local horizontalRight = Vector3.new(
		right.X,
		0,
		right.Z
	)

	if horizontalLook.Magnitude > 0.001 then
		horizontalLook =
			horizontalLook.Unit
	else
		horizontalLook =
			Vector3.new(0, 0, -1)
	end

	if horizontalRight.Magnitude > 0.001 then
		horizontalRight =
			horizontalRight.Unit
	else
		horizontalRight =
			Vector3.new(1, 0, 0)
	end

	-- FORWARD / BACK
	local forwardAmount =
		moveDirection:Dot(horizontalLook)

	-- LEFT / RIGHT
	local sideAmount =
		moveDirection:Dot(horizontalRight)

	-- FULL 3D MOVEMENT
	local flightDirection =
		(look * forwardAmount) +
		(right * sideAmount)

	if flightDirection.Magnitude > 0.001 then

		flightDirection =
			flightDirection.Unit

	else

		flightDirection =
			Vector3.zero

	end

	-- APPLY SPEED
	bodyVelocity.Velocity =
		flightDirection * speed

end)

--==================================================
-- INITIAL
--==================================================

updateSpeed()
