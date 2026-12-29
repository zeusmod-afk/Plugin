
-- FLOATING SCRIPT RUNNER
-- RuStudio | Mobile Friendly

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")

local player = Players.LocalPlayer
local gui = Instance.new("ScreenGui")
gui.Name = "FloatingScriptRunner"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.Parent = player:WaitForChild("PlayerGui")

local function create(class, props, parent)
	local obj = Instance.new(class)
	for k, v in pairs(props) do
		obj[k] = v
	end
	obj.Parent = parent
	return obj
end

local function corner(obj, radius)
	create("UICorner", {
		CornerRadius = UDim.new(0, radius)
	}, obj)
end

-- Floating bubble
local bubble = create("TextButton", {
	Size = UDim2.fromOffset(55, 55),
	Position = UDim2.new(0, 15, 0.5, -27),
	BackgroundColor3 = Color3.fromRGB(25, 140, 190),
	Text = "RUN",
	TextColor3 = Color3.new(1,1,1),
	TextSize = 15,
	Font = Enum.Font.GothamBold,
	BorderSizePixel = 0,
}, gui)
corner(bubble, 50)

-- Main panel
local panel = create("Frame", {
	Size = UDim2.new(0.85, 0, 0, 260),
	Position = UDim2.new(0.075, 0, 0.5, -130),
	BackgroundColor3 = Color3.fromRGB(12, 15, 20),
	BorderSizePixel = 0,
	Visible = true,
}, gui)
corner(panel, 18)

create("UIStroke", {
	Color = Color3.fromRGB(35, 150, 195),
	Thickness = 1.5,
}, panel)

-- Header
local header = create("TextButton", {
	Size = UDim2.new(1, 0, 0, 38),
	BackgroundColor3 = Color3.fromRGB(18, 35, 48),
	Text = "  SCRIPT RUNNER",
	TextColor3 = Color3.new(1,1,1),
	TextSize = 13,
	Font = Enum.Font.GothamBold,
	TextXAlignment = Enum.TextXAlignment.Left,
	BorderSizePixel = 0,
}, panel)
corner(header, 15)

local close = create("TextButton", {
	Size = UDim2.fromOffset(32, 30),
	Position = UDim2.new(1, -36, 0, 4),
	BackgroundColor3 = Color3.fromRGB(160, 55, 65),
	Text = "×",
	TextColor3 = Color3.new(1,1,1),
	TextSize = 21,
	Font = Enum.Font.GothamBold,
	BorderSizePixel = 0,
}, panel)
corner(close, 8)

-- Run button
local run = create("TextButton", {
	Size = UDim2.new(1, -24, 0, 35),
	Position = UDim2.new(0, 12, 0, 47),
	BackgroundColor3 = Color3.fromRGB(20, 140, 190),
	Text = "RUN SCRIPT",
	TextColor3 = Color3.new(1,1,1),
	TextSize = 14,
	Font = Enum.Font.GothamBold,
	BorderSizePixel = 0,
}, panel)
corner(run, 9)

-- Script textbox
local input = create("TextBox", {
	Size = UDim2.new(1, -24, 0, 125),
	Position = UDim2.new(0, 12, 0, 90),
	BackgroundColor3 = Color3.fromRGB(25, 105, 140),
	TextColor3 = Color3.new(1,1,1),
	PlaceholderColor3 = Color3.fromRGB(205, 225, 235),
	PlaceholderText = "paste/tulis perintah disini...",
	Text = "",
	TextSize = 14,
	Font = Enum.Font.Code,
	TextWrapped = true,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Top,
	ClearTextOnFocus = false,
	MultiLine = true,
	BorderSizePixel = 0,
}, panel)
corner(input, 12)

create("UIPadding", {
	PaddingTop = UDim.new(0, 10),
	PaddingLeft = UDim.new(0, 10),
	PaddingRight = UDim.new(0, 10),
}, input)

-- Status
local status = create("TextLabel", {
	Size = UDim2.new(1, -24, 0, 23),
	Position = UDim2.new(0, 12, 1, -28),
	BackgroundTransparency = 1,
	Text = "Ready",
	TextColor3 = Color3.fromRGB(100, 210, 180),
	TextSize = 11,
	Font = Enum.Font.Gotham,
	TextXAlignment = Enum.TextXAlignment.Left,
}, panel)

-- Drag system
local dragging = false
local dragStart
local startPosition

header.InputBegan:Connect(function(inputObject)
	if inputObject.UserInputType == Enum.UserInputType.MouseButton1
	or inputObject.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStart = inputObject.Position
		startPosition = panel.Position
	end
end)

UIS.InputChanged:Connect(function(inputObject)
	if dragging and (
		inputObject.UserInputType == Enum.UserInputType.MouseMovement
		or inputObject.UserInputType == Enum.UserInputType.Touch
	) then
		local delta = inputObject.Position - dragStart
		panel.Position = UDim2.new(
			startPosition.X.Scale,
			startPosition.X.Offset + delta.X,
			startPosition.Y.Scale,
			startPosition.Y.Offset + delta.Y
		)
	end
end)

UIS.InputEnded:Connect(function(inputObject)
	if inputObject.UserInputType == Enum.UserInputType.MouseButton1
	or inputObject.UserInputType == Enum.UserInputType.Touch then
		dragging = false
	end
end)

-- Commands
local function execute(command)
	local args = string.split(command, " ")
	local cmd = string.lower(args[1] or "")

	if cmd == "" then return end

	if cmd == "help" then
		status.Text = "Commands: print, part, clear, speed, jump"
		return

	elseif cmd == "print" then
		print(command:sub(7))
		status.Text = "Printed successfully"

	elseif cmd == "part" then
		local part = Instance.new("Part")
		part.Name = "RunnerPart"
		part.Size = Vector3.new(4, 1, 4)
		part.Position = player.Character
			and player.Character:GetPivot().Position
			or Vector3.new(0, 5, 0)
		part.Anchored = true
		part.Parent = workspace
		status.Text = "Part created"

	elseif cmd == "clear" then
		for _, obj in ipairs(workspace:GetChildren()) do
			if obj.Name == "RunnerPart" then
				obj:Destroy()
			end
		end
		status.Text = "Runner parts cleared"

	elseif cmd == "speed" then
		local humanoid = player.Character
			and player.Character:FindFirstChildOfClass("Humanoid")
		local value = tonumber(args[2])

		if humanoid and value then
			humanoid.WalkSpeed = math.clamp(value, 0, 100)
			status.Text = "Speed changed"
		else
			status.Text = "Usage: speed 30"
		end

	elseif cmd == "jump" then
		local humanoid = player.Character
			and player.Character:FindFirstChildOfClass("Humanoid")
		local value = tonumber(args[2])

		if humanoid and value then
			humanoid.JumpPower = math.clamp(value, 0, 150)
			status.Text = "Jump changed"
		else
			status.Text = "Usage: jump 50"
		end

	else
		status.Text = "Unknown command: " .. cmd
	end
end

run.Activated:Connect(function()
	local success, err = pcall(function()
		local lines = string.split(input.Text, "\n")

		for _, line in ipairs(lines) do
			execute(line)
		end
	end)

	if not success then
		status.Text = "Error: " .. tostring(err)
	end
end)

close.Activated:Connect(function()
	panel.Visible = false
	bubble.Visible = true
end)

bubble.Activated:Connect(function()
	panel.Visible = true
	bubble.Visible = false
end)

bubble.Visible = false

print("Floating Script Runner loaded!")
