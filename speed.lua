-- LocalScript: đặt trong StarterPlayer > StarterPlayerScripts
-- Menu chỉnh tốc độ chạy (WalkSpeed), tối đa 500.
-- Kéo thanh trượt, bấm nút + / - (mỗi lần 10) hoặc gõ số vào ô nhập.
-- Nhấn phím M để ẩn/hiện menu.

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer

local MIN_SPEED = 0
local MAX_SPEED = 500
local DEFAULT_SPEED = 16
local STEP = 10 -- mỗi lần bấm + hoặc - thay đổi bao nhiêu
local currentSpeed = DEFAULT_SPEED

-- ===== Giao diện =====
local gui = Instance.new("ScreenGui")
gui.Name = "SpeedMenu"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local frame = Instance.new("Frame")
frame.Size = UDim2.fromOffset(280, 150)
frame.Position = UDim2.new(0, 20, 0.5, -75)
frame.BackgroundColor3 = Color3.fromRGB(30, 30, 38)
frame.BorderSizePixel = 0
frame.Parent = gui
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 10)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 32)
title.BackgroundColor3 = Color3.fromRGB(45, 45, 58)
title.BorderSizePixel = 0
title.Text = "Speed Menu (tối đa " .. MAX_SPEED .. ")"
title.TextColor3 = Color3.new(1, 1, 1)
title.Font = Enum.Font.GothamBold
title.TextSize = 14
title.Parent = frame
Instance.new("UICorner", title).CornerRadius = UDim.new(0, 10)

local function makeStepButton(text, x)
	local btn = Instance.new("TextButton")
	btn.Position = UDim2.fromOffset(x, 44)
	btn.Size = UDim2.fromOffset(40, 28)
	btn.BackgroundColor3 = Color3.fromRGB(90, 170, 255)
	btn.BorderSizePixel = 0
	btn.Text = text
	btn.TextColor3 = Color3.new(1, 1, 1)
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 20
	btn.Parent = frame
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
	return btn
end

local minusBtn = makeStepButton("-", 16)
local plusBtn = makeStepButton("+", 224)

local box = Instance.new("TextBox")
box.Position = UDim2.fromOffset(62, 44)
box.Size = UDim2.fromOffset(156, 28)
box.BackgroundColor3 = Color3.fromRGB(55, 55, 70)
box.BorderSizePixel = 0
box.Text = tostring(currentSpeed)
box.PlaceholderText = "0 - " .. MAX_SPEED
box.TextColor3 = Color3.new(1, 1, 1)
box.Font = Enum.Font.GothamBold
box.TextSize = 14
box.ClearTextOnFocus = false
box.Parent = frame
Instance.new("UICorner", box).CornerRadius = UDim.new(0, 6)

local bar = Instance.new("Frame")
bar.Position = UDim2.fromOffset(16, 88)
bar.Size = UDim2.new(1, -32, 0, 12)
bar.BackgroundColor3 = Color3.fromRGB(70, 70, 90)
bar.BorderSizePixel = 0
bar.Parent = frame
Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)

local fill = Instance.new("Frame")
fill.Size = UDim2.new(0, 0, 1, 0)
fill.BackgroundColor3 = Color3.fromRGB(90, 170, 255)
fill.BorderSizePixel = 0
fill.Parent = bar
Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

local knob = Instance.new("Frame")
knob.Size = UDim2.fromOffset(18, 18)
knob.BackgroundColor3 = Color3.new(1, 1, 1)
knob.BorderSizePixel = 0
knob.ZIndex = 2
knob.Parent = bar
Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

local resetBtn = Instance.new("TextButton")
resetBtn.Position = UDim2.fromOffset(16, 110)
resetBtn.Size = UDim2.new(1, -32, 0, 30)
resetBtn.BackgroundColor3 = Color3.fromRGB(200, 70, 70)
resetBtn.BorderSizePixel = 0
resetBtn.Text = "Reset về " .. DEFAULT_SPEED
resetBtn.TextColor3 = Color3.new(1, 1, 1)
resetBtn.Font = Enum.Font.GothamBold
resetBtn.TextSize = 14
resetBtn.Parent = frame
Instance.new("UICorner", resetBtn).CornerRadius = UDim.new(0, 6)

-- ===== Logic tốc độ =====
local function applySpeed()
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid.WalkSpeed = currentSpeed
	end
end

local function updateUI()
	local ratio = (currentSpeed - MIN_SPEED) / (MAX_SPEED - MIN_SPEED)
	fill.Size = UDim2.new(ratio, 0, 1, 0)
	knob.Position = UDim2.new(ratio, -9, 0.5, -9)
	box.Text = tostring(currentSpeed)
end

local function setSpeed(value)
	value = tonumber(value)
	if not value then
		updateUI() -- nhập sai thì trả về giá trị cũ
		return
	end
	currentSpeed = math.clamp(math.floor(value + 0.5), MIN_SPEED, MAX_SPEED)
	applySpeed()
	updateUI()
end

box.FocusLost:Connect(function()
	setSpeed(box.Text)
end)

resetBtn.MouseButton1Click:Connect(function()
	setSpeed(DEFAULT_SPEED)
end)

minusBtn.MouseButton1Click:Connect(function()
	setSpeed(currentSpeed - STEP)
end)

plusBtn.MouseButton1Click:Connect(function()
	setSpeed(currentSpeed + STEP)
end)

-- Giữ tốc độ sau khi hồi sinh
player.CharacterAdded:Connect(function(character)
	character:WaitForChild("Humanoid")
	applySpeed()
end)

-- ===== Kéo thanh trượt + kéo menu =====
local draggingSlider = false
local draggingFrame = false
local dragStart, startPos

local function isPress(input)
	return input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch
end

local function isMove(input)
	return input.UserInputType == Enum.UserInputType.MouseMovement
		or input.UserInputType == Enum.UserInputType.Touch
end

local function sliderFromX(x)
	local ratio = math.clamp((x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
	setSpeed(MIN_SPEED + ratio * (MAX_SPEED - MIN_SPEED))
end

bar.InputBegan:Connect(function(input)
	if isPress(input) then
		draggingSlider = true
		sliderFromX(input.Position.X)
	end
end)

title.InputBegan:Connect(function(input)
	if isPress(input) then
		draggingFrame = true
		dragStart = input.Position
		startPos = frame.Position
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if not isMove(input) then return end
	if draggingSlider then
		sliderFromX(input.Position.X)
	elseif draggingFrame then
		local delta = input.Position - dragStart
		frame.Position = UDim2.new(
			startPos.X.Scale, startPos.X.Offset + delta.X,
			startPos.Y.Scale, startPos.Y.Offset + delta.Y
		)
	end
end)

UserInputService.InputEnded:Connect(function(input)
	if isPress(input) then
		draggingSlider = false
		draggingFrame = false
	end
end)

-- Phím M để ẩn/hiện menu
UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then return end
	if input.KeyCode == Enum.KeyCode.M then
		frame.Visible = not frame.Visible
	end
end)

updateUI()
applySpeed()
