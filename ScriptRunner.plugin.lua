
-- SCRIPT RUNNER PRO
-- RuStudio Plugin
-- No API / No External Assets

local ChangeHistoryService = game:GetService("ChangeHistoryService")
local ServerScriptService = game:GetService("ServerScriptService")
local ScriptEditorService = game:GetService("ScriptEditorService")

local toolbar = plugin:CreateToolbar("Script Runner")

local toggle = toolbar:CreateButton(
	"ScriptRunner",
	"Open Script Runner",
	""
)

toggle.ClickableWhenViewportHidden = true

local widgetInfo = DockWidgetPluginGuiInfo.new(
	Enum.InitialDockState.Float,
	true,
	false,
	460,
	540,
	320,
	350
)

local widget = plugin:CreateDockWidgetPluginGui(
	"ScriptRunnerPro",
	widgetInfo
)

widget.Title = "Script Runner"

-- COLORS
local BG = Color3.fromRGB(13, 16, 23)
local PANEL = Color3.fromRGB(22, 27, 37)
local BLUE = Color3.fromRGB(25, 145, 200)
local WHITE = Color3.fromRGB(240, 245, 255)

local function make(class, props, parent)
	local obj = Instance.new(class)
	for key, value in pairs(props) do
		obj[key] = value
	end
	obj.Parent = parent
	return obj
end

local function round(obj, radius)
	make("UICorner", {
		CornerRadius = UDim.new(0, radius)
	}, obj)
end

local root = make("Frame", {
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = BG,
	BorderSizePixel = 0
}, widget)

local padding = make("UIPadding", {
	PaddingTop = UDim.new(0, 14),
	PaddingBottom = UDim.new(0, 14),
	PaddingLeft = UDim.new(0, 14),
	PaddingRight = UDim.new(0, 14)
}, root)

local layout = make("UIListLayout", {
	Padding = UDim.new(0, 10),
	SortOrder = Enum.SortOrder.LayoutOrder
}, root)

local function label(text, height, size)
	return make("TextLabel", {
		Size = UDim2.new(1, 0, 0, height),
		BackgroundTransparency = 1,
		Text = text,
		TextColor3 = WHITE,
		TextSize = size,
		Font = Enum.Font.GothamBold,
		TextXAlignment = Enum.TextXAlignment.Left,
		LayoutOrder = 1
	}, root)
end

local title = label("SCRIPT RUNNER", 35, 22)

local subtitle = label(
	"Local Studio Script Installer  |  No API Required",
	22,
	11
)
subtitle.TextColor3 = Color3.fromRGB(145, 160, 180)

local editorFrame = make("Frame", {
	Size = UDim2.new(1, 0, 1, -175),
	BackgroundColor3 = PANEL,
	BorderSizePixel = 0,
	LayoutOrder = 2
}, root)
round(editorFrame, 10)

local editor = make("TextBox", {
	Size = UDim2.new(1, -20, 1, -20),
	Position = UDim2.fromOffset(10, 10),
	BackgroundTransparency = 1,
	Text = "",
	PlaceholderText = "-- Paste Luau script here...",
	PlaceholderColor3 = Color3.fromRGB(110, 125, 145),
	TextColor3 = Color3.fromRGB(180, 225, 245),
	TextSize = 13,
	Font = Enum.Font.Code,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Top,
	ClearTextOnFocus = false,
	MultiLine = true,
	TextWrapped = false
}, editorFrame)

local run = make("TextButton", {
	Size = UDim2.new(1, 0, 0, 43),
	BackgroundColor3 = BLUE,
	Text = "▶   RUN SCRIPT",
	TextColor3 = WHITE,
	TextSize = 14,
	Font = Enum.Font.GothamBold,
	BorderSizePixel = 0,
	LayoutOrder = 3
}, root)
round(run, 9)

local clear = make("TextButton", {
	Size = UDim2.new(1, 0, 0, 34),
	BackgroundColor3 = PANEL,
	Text = "CLEAR EDITOR",
	TextColor3 = WHITE,
	TextSize = 12,
	Font = Enum.Font.GothamBold,
	BorderSizePixel = 0,
	LayoutOrder = 4
}, root)
round(clear, 8)

local status = make("TextLabel", {
	Size = UDim2.new(1, 0, 0, 25),
	BackgroundTransparency = 1,
	Text = "● READY",
	TextColor3 = Color3.fromRGB(100, 220, 160),
	TextSize = 11,
	Font = Enum.Font.Gotham,
	TextXAlignment = Enum.TextXAlignment.Left,
	LayoutOrder = 5
}, root)

local function setStatus(message, color)
	status.Text = "● " .. message
	status.TextColor3 = color
end

local GREEN = Color3.fromRGB(100, 220, 160)
local RED = Color3.fromRGB(255, 100, 100)
local YELLOW = Color3.fromRGB(255, 195, 90)

run.MouseButton1Click:Connect(function()
	local source = editor.Text

	if source == "" or source:match("^%s*$") then
		setStatus("EDITOR IS EMPTY", RED)
		return
	end

	run.Text = "PROCESSING..."

	local success, result = pcall(function()
		ChangeHistoryService:SetWaypoint("Before Script Runner")

		local old = ServerScriptService:FindFirstChild(
			"ScriptRunner_Installed"
		)

		if old then
			old:Destroy()
		end

		local newScript = Instance.new("Script")
		newScript.Name = "ScriptRunner_Installed"
		newScript.Source = source
		newScript.Parent = ServerScriptService

		ChangeHistoryService:SetWaypoint("Script Installed")

		return newScript
	end)

	run.Text = "▶   RUN SCRIPT"

	if success then
		setStatus("SCRIPT INSTALLED! PRESS PLAY TO RUN", GREEN)

		pcall(function()
			ScriptEditorService:OpenScriptDocumentAsync(result)
		end)
	else
		setStatus("ERROR: " .. tostring(result), RED)
	end
end)

clear.MouseButton1Click:Connect(function()
	editor.Text = ""
	setStatus("EDITOR CLEARED", YELLOW)
end)

toggle.Click:Connect(function()
	widget.Enabled = not widget.Enabled
end)

widget:BindToClose(function()
	widget.Enabled = false
end)

print("Script Runner Pro loaded!")
