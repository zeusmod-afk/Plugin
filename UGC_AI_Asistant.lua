
--[[
    UGC AI ASSISTANT V2
    Local smart assistant for Rustudio
    Replace the complete V1 plugin code with this.
]]

local Selection = game:GetService("Selection")
local TextService = game:GetService("TextService")
local Workspace = game:GetService("Workspace")

local TOOLBAR_NAME = "UGC Assistant"
local WIDGET_ID = "UGC_AI_ASSISTANT_V2"
local STUDIO_NAME = "UGC_Creation_Studio"
local DUMMY_NAME = "UGC_Dummy"

local COLORS = {
    Background = Color3.fromRGB(12, 14, 24),
    Panel = Color3.fromRGB(19, 22, 36),
    PanelLight = Color3.fromRGB(27, 31, 48),
    Purple = Color3.fromRGB(139, 92, 246),
    Cyan = Color3.fromRGB(73, 210, 220),
    White = Color3.fromRGB(240, 242, 255),
    Muted = Color3.fromRGB(145, 153, 180),
    Green = Color3.fromRGB(85, 220, 160),
    Red = Color3.fromRGB(245, 100, 120),
}

local function new(className, parent, properties)
    local object = Instance.new(className)
    object.Parent = parent

    for property, value in pairs(properties or {}) do
        pcall(function()
            object[property] = value
        end)
    end

    return object
end

local function corner(parent, radius)
    new("UICorner", parent, {
        CornerRadius = UDim.new(0, radius or 10)
    })
end

local function stroke(parent, color, transparency)
    new("UIStroke", parent, {
        Color = color or COLORS.Purple,
        Transparency = transparency or 0.65,
        Thickness = 1
    })
end

local function makeFolder()
    local folder = Workspace:FindFirstChild(STUDIO_NAME)

    if not folder then
        folder = Instance.new("Folder")
        folder.Name = STUDIO_NAME
        folder.Parent = Workspace
    end

    return folder
end

local function getFolder()
    return Workspace:FindFirstChild(STUDIO_NAME)
end

local function makePart(parent, name, size, position, color, material, rotation)
    local part = Instance.new("Part")
    part.Name = name
    part.Size = size
    part.Anchored = true
    part.CanCollide = true
    part.Material = material or Enum.Material.SmoothPlastic
    part.Color = color or COLORS.Purple
    part.TopSurface = Enum.SurfaceType.Smooth
    part.BottomSurface = Enum.SurfaceType.Smooth

    local angles = rotation or Vector3.zero
    part.CFrame =
        CFrame.new(position)
        * CFrame.Angles(
            math.rad(angles.X),
            math.rad(angles.Y),
            math.rad(angles.Z)
        )

    part.Parent = parent
    return part
end

local function containsAny(text, words)
    for _, word in ipairs(words) do
        if string.find(text, word, 1, true) then
            return true
        end
    end

    return false
end

local function getColor(text)
    local colors = {
        {{"merah", "red"}, Color3.fromRGB(235, 75, 85)},
        {{"biru", "blue"}, Color3.fromRGB(65, 125, 245)},
        {{"hijau", "green"}, Color3.fromRGB(70, 190, 115)},
        {{"kuning", "yellow"}, Color3.fromRGB(250, 210, 75)},
        {{"ungu", "purple"}, Color3.fromRGB(139, 92, 246)},
        {{"pink", "merah muda"}, Color3.fromRGB(245, 115, 190)},
        {{"putih", "white"}, Color3.fromRGB(240, 240, 240)},
        {{"hitam", "black"}, Color3.fromRGB(30, 32, 40)},
        {{"cyan", "toska"}, Color3.fromRGB(65, 210, 220)},
        {{"orange", "oren", "jingga"}, Color3.fromRGB(245, 140, 55)},
        {{"abu", "gray", "grey"}, Color3.fromRGB(135, 140, 150)},
        {{"emas", "gold"}, Color3.fromRGB(235, 190, 75)},
    }

    for _, entry in ipairs(colors) do
        if containsAny(text, entry[1]) then
            return entry[2]
        end
    end

    return COLORS.Purple
end

local function selectedObjects()
    local ok, objects = pcall(function()
        return Selection:Get()
    end)

    if ok and objects then
        return objects
    end

    return {}
end

local function selectedParts()
    local result = {}

    for _, object in ipairs(selectedObjects()) do
        if object:IsA("BasePart") then
            table.insert(result, object)
        elseif object:IsA("Model") then
            for _, descendant in ipairs(object:GetDescendants()) do
                if descendant:IsA("BasePart") then
                    table.insert(result, descendant)
                end
            end
        end
    end

    return result
end

-- =====================================================
-- PLUGIN WINDOW
-- =====================================================

local toolbar = plugin:CreateToolbar(TOOLBAR_NAME)

local openButton = toolbar:CreateButton(
    "OpenUGCAssistant",
    "Open UGC AI Assistant V2",
    ""
)

local widgetInfo = DockWidgetPluginGuiInfo.new(
    Enum.InitialDockState.Right,
    true,
    false,
    430,
    620,
    320,
    430
)

local widget = plugin:CreateDockWidgetPluginGui(
    WIDGET_ID,
    widgetInfo
)

widget.Title = "UGC AI Assistant V2"
widget.Enabled = true

openButton.Click:Connect(function()
    widget.Enabled = not widget.Enabled
end)

local root = new("Frame", widget, {
    Size = UDim2.fromScale(1, 1),
    BackgroundColor3 = COLORS.Background,
    BorderSizePixel = 0
})

-- Header
local header = new("Frame", root, {
    Size = UDim2.new(1, 0, 0, 64),
    BackgroundColor3 = COLORS.Panel,
    BorderSizePixel = 0
})

new("TextLabel", header, {
    Position = UDim2.fromOffset(15, 8),
    Size = UDim2.new(1, -30, 0, 27),
    BackgroundTransparency = 1,
    Text = "UGC AI ASSISTANT",
    TextColor3 = COLORS.White,
    TextSize = 17,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left
})

new("TextLabel", header, {
    Position = UDim2.fromOffset(16, 35),
    Size = UDim2.new(1, -30, 0, 17),
    BackgroundTransparency = 1,
    Text = "V2  |  SMART LOCAL MODE",
    TextColor3 = COLORS.Cyan,
    TextSize = 10,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left
})

-- Quick actions
local quickActions = new("Frame", root, {
    Position = UDim2.fromOffset(10, 72),
    Size = UDim2.new(1, -20, 0, 38),
    BackgroundTransparency = 1
})

local function quickButton(text, x, width)
    local button = new("TextButton", quickActions, {
        Position = UDim2.new(x, 0, 0, 0),
        Size = UDim2.new(width, -5, 1, 0),
        BackgroundColor3 = COLORS.PanelLight,
        Text = text,
        TextColor3 = COLORS.White,
        TextSize = 11,
        Font = Enum.Font.GothamBold,
        BorderSizePixel = 0,
        AutoButtonColor = true
    })

    corner(button, 8)
    stroke(button, COLORS.Purple, 0.75)
    return button
end

local studioButton = quickButton("STUDIO", 0, 0.25)
local dummyButton = quickButton("DUMMY", 0.25, 0.25)
local partButton = quickButton("PART", 0.50, 0.25)
local scriptButton = quickButton("SCRIPT", 0.75, 0.25)

-- Chat
local chatTitle = new("TextLabel", root, {
    Position = UDim2.fromOffset(14, 115),
    Size = UDim2.new(1, -28, 0, 20),
    BackgroundTransparency = 1,
    Text = "CHAT ASSISTANT",
    TextColor3 = COLORS.Muted,
    TextSize = 10,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left
})

local chat = new("ScrollingFrame", root, {
    Position = UDim2.fromOffset(12, 138),
    Size = UDim2.new(1, -24, 1, -330),
    BackgroundColor3 = COLORS.Panel,
    BorderSizePixel = 0,
    ScrollBarThickness = 4,
    ScrollBarImageColor3 = COLORS.Purple,
    CanvasSize = UDim2.new(0, 0, 0, 0)
})

corner(chat, 10)

local messageLayout = new("UIListLayout", chat, {
    Padding = UDim.new(0, 8),
    SortOrder = Enum.SortOrder.LayoutOrder
})

new("UIPadding", chat, {
    PaddingTop = UDim.new(0, 8),
    PaddingBottom = UDim.new(0, 8),
    PaddingLeft = UDim.new(0, 8),
    PaddingRight = UDim.new(0, 8)
})

messageLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    chat.CanvasSize = UDim2.new(
        0,
        0,
        0,
        messageLayout.AbsoluteContentSize.Y + 20
    )
end)

local function addMessage(role, text)
    local width = math.max(220, chat.AbsoluteSize.X - 40)

    local bounds = TextService:GetTextSize(
        tostring(text),
        12,
        Enum.Font.Gotham,
        Vector2.new(width, 1000)
    )

    local messageHeight = math.max(49, bounds.Y + 37)

    local card = new("Frame", chat, {
        Size = UDim2.new(1, -4, 0, messageHeight),
        BackgroundColor3 = role == "YOU"
            and Color3.fromRGB(34, 34, 58)
            or COLORS.PanelLight,
        BorderSizePixel = 0
    })

    corner(card, 8)

    new("TextLabel", card, {
        Position = UDim2.fromOffset(10, 6),
        Size = UDim2.new(1, -20, 0, 15),
        BackgroundTransparency = 1,
        Text = role == "YOU" and "YOU" or "UGC ASSISTANT",
        TextColor3 = role == "YOU" and COLORS.Cyan or COLORS.Purple,
        TextSize = 9,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left
    })

    new("TextLabel", card, {
        Position = UDim2.fromOffset(10, 23),
        Size = UDim2.new(1, -20, 1, -28),
        BackgroundTransparency = 1,
        Text = tostring(text),
        TextColor3 = COLORS.White,
        TextSize = 12,
        Font = Enum.Font.Gotham,
        TextWrapped = true,
        TextYAlignment = Enum.TextYAlignment.Top,
        TextXAlignment = Enum.TextXAlignment.Left
    })

    task.defer(function()
        chat.CanvasPosition = Vector2.new(
            0,
            math.max(0, messageLayout.AbsoluteContentSize.Y)
        )
    end)
end

-- Input
local input = new("TextBox", root, {
    Position = UDim2.new(0, 12, 1, -181),
    Size = UDim2.new(1, -91, 0, 40),
    BackgroundColor3 = COLORS.PanelLight,
    BorderSizePixel = 0,
    PlaceholderText = "Ketik perintah di sini...",
    PlaceholderColor3 = COLORS.Muted,
    Text = "",
    TextColor3 = COLORS.White,
    TextSize = 12,
    Font = Enum.Font.Gotham,
    ClearTextOnFocus = false
})

corner(input, 9)
stroke(input, COLORS.Purple, 0.75)

local sendButton = new("TextButton", root, {
    Position = UDim2.new(1, -70, 1, -181),
    Size = UDim2.fromOffset(58, 40),
    BackgroundColor3 = COLORS.Purple,
    Text = "SEND",
    TextColor3 = COLORS.White,
    TextSize = 11,
    Font = Enum.Font.GothamBold,
    BorderSizePixel = 0
})

corner(sendButton, 9)

-- Generated code panel
new("TextLabel", root, {
    Position = UDim2.new(0, 14, 1, -137),
    Size = UDim2.new(1, -28, 0, 17),
    BackgroundTransparency = 1,
    Text = "GENERATED SCRIPT",
    TextColor3 = COLORS.Cyan,
    TextSize = 10,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left
})

local output = new("TextBox", root, {
    Position = UDim2.new(0, 12, 1, -116),
    Size = UDim2.new(1, -24, 0, 76),
    BackgroundColor3 = Color3.fromRGB(9, 11, 18),
    BorderSizePixel = 0,
    Text = "-- Script akan muncul di sini",
    TextColor3 = Color3.fromRGB(190, 205, 235),
    TextSize = 11,
    Font = Enum.Font.Code,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Top,
    TextWrapped = false,
    ClearTextOnFocus = false,
    MultiLine = true,
    TextEditable = true
})

corner(output, 8)
stroke(output, COLORS.Cyan, 0.8)

local insertButton = new("TextButton", root, {
    Position = UDim2.new(0, 12, 1, -33),
    Size = UDim2.new(1, -24, 0, 25),
    BackgroundColor3 = COLORS.Purple,
    Text = "INSERT SCRIPT INTO SELECTED OBJECT",
    TextColor3 = COLORS.White,
    TextSize = 10,
    Font = Enum.Font.GothamBold,
    BorderSizePixel = 0
})

corner(insertButton, 7)

-- =====================================================
-- STUDIO GENERATOR
-- =====================================================

local function createStudio()
    local old = getFolder()

    if old then
        old:Destroy()
    end

    local folder = makeFolder()

    makePart(
        folder,
        "Studio_Floor",
        Vector3.new(64, 1, 64),
        Vector3.new(0, 0, 0),
        Color3.fromRGB(35, 38, 55)
    )

    makePart(
        folder,
        "Back_Wall",
        Vector3.new(64, 18, 1),
        Vector3.new(0, 9, -32),
        Color3.fromRGB(27, 30, 47)
    )

    makePart(
        folder,
        "Left_Wall",
        Vector3.new(1, 18, 64),
        Vector3.new(-32, 9, 0),
        Color3.fromRGB(27, 30, 47)
    )

    makePart(
        folder,
        "Right_Wall",
        Vector3.new(1, 18, 64),
        Vector3.new(32, 9, 0),
        Color3.fromRGB(27, 30, 47)
    )

    makePart(
        folder,
        "Studio_Platform",
        Vector3.new(16, 1, 16),
        Vector3.new(0, 1, 0),
        COLORS.Purple
    )

    makePart(
        folder,
        "Display_Platform",
        Vector3.new(9, 0.5, 9),
        Vector3.new(0, 1.75, -16),
        COLORS.Cyan
    )

    return folder
end

-- =====================================================
-- R6 DUMMY GENERATOR
-- =====================================================

local function createAttachment(part, name, position)
    local attachment = Instance.new("Attachment")
    attachment.Name = name
    attachment.Position = position
    attachment.Parent = part
    return attachment
end

local function createMotor(parent, name, part0, part1, c0, c1)
    local motor = Instance.new("Motor6D")
    motor.Name = name
    motor.Part0 = part0
    motor.Part1 = part1
    motor.C0 = c0
    motor.C1 = c1
    motor.Parent = parent
    return motor
end

local function createDummy()
    local folder = makeFolder()

    local old = folder:FindFirstChild(DUMMY_NAME)
    if old then
        old:Destroy()
    end

    local model = Instance.new("Model")
    model.Name = DUMMY_NAME

    local basePosition = Vector3.new(0, 3.6, 0)
    local bodyColor = Color3.fromRGB(235, 190, 145)
    local clothesColor = Color3.fromRGB(90, 95, 150)

    local function bodyPart(name, size, offset, color, transparency)
        local part = Instance.new("Part")
        part.Name = name
        part.Size = size
        part.Color = color
        part.Material = Enum.Material.SmoothPlastic
        part.Anchored = false
        part.CanCollide = false
        part.Transparency = transparency or 0
        part.CFrame = CFrame.new(basePosition + offset)
        part.Parent = model
        return part
    end

    local rootPart = bodyPart(
        "HumanoidRootPart",
        Vector3.new(2, 2, 1),
        Vector3.zero,
        bodyColor,
        1
    )

    rootPart.Anchored = true

    local torso = bodyPart(
        "Torso",
        Vector3.new(2, 2, 1),
        Vector3.zero,
        clothesColor
    )

    local head = bodyPart(
        "Head",
        Vector3.new(2, 1, 1),
        Vector3.new(0, 1.5, 0),
        bodyColor
    )

    local leftArm = bodyPart(
        "Left Arm",
        Vector3.new(1, 2, 1),
        Vector3.new(-1.5, 0, 0),
        bodyColor
    )

    local rightArm = bodyPart(
        "Right Arm",
        Vector3.new(1, 2, 1),
        Vector3.new(1.5, 0, 0),
        bodyColor
    )

    local leftLeg = bodyPart(
        "Left Leg",
        Vector3.new(1, 2, 1),
        Vector3.new(-0.5, -2, 0),
        clothesColor
    )

    local rightLeg = bodyPart(
        "Right Leg",
        Vector3.new(1, 2, 1),
        Vector3.new(0.5, -2, 0),
        clothesColor
    )

    createMotor(
        rootPart,
        "RootJoint",
        rootPart,
        torso,
        CFrame.new(),
        CFrame.new()
    )

    createMotor(
        torso,
        "Neck",
        torso,
        head,
        CFrame.new(0, 1, 0),
        CFrame.new(0, -0.5, 0)
    )

    createMotor(
        torso,
        "Left Shoulder",
        torso,
        leftArm,
        CFrame.new(-1, 0.5, 0),
        CFrame.new(0.5, 0.5, 0)
    )

    createMotor(
        torso,
        "Right Shoulder",
        torso,
        rightArm,
        CFrame.new(1, 0.5, 0),
        CFrame.new(-0.5, 0.5, 0)
    )

    createMotor(
        torso,
        "Left Hip",
        torso,
        leftLeg,
        CFrame.new(-0.5, -1, 0),
        CFrame.new(0, 1, 0)
    )

    createMotor(
        torso,
        "Right Hip",
        torso,
        rightLeg,
        CFrame.new(0.5, -1, 0),
        CFrame.new(0, 1, 0)
    )

    createAttachment(head, "HatAttachment", Vector3.new(0, 0.5, 0))
    createAttachment(head, "HairAttachment", Vector3.new(0, 0.5, 0))
    createAttachment(head, "FaceFrontAttachment", Vector3.new(0, 0, -0.5))
    createAttachment(head, "FaceCenterAttachment", Vector3.new(0, 0, 0))

    createAttachment(torso, "BodyFrontAttachment", Vector3.new(0, 0, -0.5))
    createAttachment(torso, "BodyBackAttachment", Vector3.new(0, 0, 0.5))
    createAttachment(torso, "WaistCenterAttachment", Vector3.new(0, -1, 0))

    local humanoid = Instance.new("Humanoid")
    humanoid.Name = "Humanoid"
    humanoid.DisplayName = "UGC Dummy"
    humanoid.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
    humanoid.Parent = model

    model.PrimaryPart = rootPart
    model.Parent = folder

    return model
end

-- =====================================================
-- OBJECT GENERATORS
-- =====================================================

local function createParts(count, color)
    local folder = makeFolder()

    count = math.clamp(count or 1, 1, 20)

    for i = 1, count do
        makePart(
            folder,
            "UGC_Object_" .. tostring(i),
            Vector3.new(4, 2, 4),
            Vector3.new((i - 1) * 5, 3, 10),
            color or COLORS.Purple
        )
    end

    return count
end

local function createPlatform()
    local folder = makeFolder()

    makePart(
        folder,
        "UGC_Custom_Platform",
        Vector3.new(24, 1, 18),
        Vector3.new(0, 1, 8),
        COLORS.Cyan
    )
end

local function createHouse()
    local folder = makeFolder()
    local center = Vector3.new(12, 0, 4)
    local wallColor = Color3.fromRGB(225, 225, 235)
    local roofColor = Color3.fromRGB(160, 65, 85)

    makePart(
        folder,
        "House_Floor",
        Vector3.new(14, 1, 14),
        center + Vector3.new(0, 0.5, 0),
        Color3.fromRGB(115, 105, 95)
    )

    makePart(
        folder,
        "House_Back",
        Vector3.new(14, 8, 1),
        center + Vector3.new(0, 5, -7),
        wallColor
    )

    makePart(
        folder,
        "House_Left",
        Vector3.new(1, 8, 14),
        center + Vector3.new(-7, 5, 0),
        wallColor
    )

    makePart(
        folder,
        "House_Right",
        Vector3.new(1, 8, 14),
        center + Vector3.new(7, 5, 0),
        wallColor
    )

    makePart(
        folder,
        "House_Front_Left",
        Vector3.new(4, 8, 1),
        center + Vector3.new(-5, 5, 7),
        wallColor
    )

    makePart(
        folder,
        "House_Front_Right",
        Vector3.new(4, 8, 1),
        center + Vector3.new(5, 5, 7),
        wallColor
    )

    makePart(
        folder,
        "House_Roof_Left",
        Vector3.new(10, 1, 18),
        center + Vector3.new(-3, 9.5, 0),
        roofColor,
        Enum.Material.SmoothPlastic,
        Vector3.new(0, 0, -25)
    )

    makePart(
        folder,
        "House_Roof_Right",
        Vector3.new(10, 1, 18),
        center + Vector3.new(3, 9.5, 0),
        roofColor,
        Enum.Material.SmoothPlastic,
        Vector3.new(0, 0, 25)
    )
end

-- =====================================================
-- SELECTED OBJECT TOOLS
-- =====================================================

local function recolorSelection(color)
    local parts = selectedParts()

    for _, part in ipairs(parts) do
        part.Color = color
    end

    return #parts
end

local function moveSelection(direction)
    local offset = Vector3.new(0, 3, 0)

    if direction == "bawah" then
        offset = Vector3.new(0, -3, 0)
    elseif direction == "kanan" then
        offset = Vector3.new(3, 0, 0)
    elseif direction == "kiri" then
        offset = Vector3.new(-3, 0, 0)
    elseif direction == "depan" then
        offset = Vector3.new(0, 0, 3)
    elseif direction == "belakang" then
        offset = Vector3.new(0, 0, -3)
    end

    local objects = selectedObjects()

    for _, object in ipairs(objects) do
        if object:IsA("BasePart") then
            object.Position = object.Position + offset
        elseif object:IsA("Model") then
            object:PivotTo(object:GetPivot() + offset)
        end
    end

    return #objects
end

local function duplicateSelection()
    local objects = selectedObjects()
    local created = {}

    for _, object in ipairs(objects) do
        local clone = object:Clone()
        clone.Parent = object.Parent

        if clone:IsA("BasePart") then
            clone.Position = clone.Position + Vector3.new(4, 0, 0)
        elseif clone:IsA("Model") then
            clone:PivotTo(clone:GetPivot() + Vector3.new(4, 0, 0))
        end

        table.insert(created, clone)
    end

    if #created > 0 then
        pcall(function()
            Selection:Set(created)
        end)
    end

    return #created
end

local function deleteSelection()
    local objects = selectedObjects()
    local count = #objects

    for _, object in ipairs(objects) do
        object:Destroy()
    end

    return count
end

-- =====================================================
-- SCRIPT GENERATOR
-- =====================================================

local SCRIPT_TEMPLATES = {
    rotate = [[
local part = script.Parent

while true do
    part.CFrame = part.CFrame * CFrame.Angles(0, math.rad(2), 0)
    task.wait(0.03)
end
]],

    touch = [[
local part = script.Parent

part.Touched:Connect(function(hit)
    if not hit or not hit.Parent then
        return
    end

    part.Color = Color3.fromRGB(
        math.random(50, 255),
        math.random(50, 255),
        math.random(50, 255)
    )
end)
]],

    vanish = [[
local part = script.Parent
local busy = false

part.Touched:Connect(function(hit)
    if busy or not hit or not hit.Parent then
        return
    end

    busy = true
    task.wait(0.3)

    part.Transparency = 1
    part.CanCollide = false

    task.wait(3)

    part.Transparency = 0
    part.CanCollide = true
    busy = false
end)
]],

    neon = [[
local part = script.Parent
local hue = 0

while true do
    hue = (hue + 0.005) % 1
    part.Color = Color3.fromHSV(hue, 0.8, 1)
    part.Material = Enum.Material.Neon
    task.wait(0.03)
end
]],
}

local generatedCode = ""

local function generateScript(topic)
    local code

    if containsAny(topic, {"sentuh", "touch", "tabrak"}) then
        code = SCRIPT_TEMPLATES.touch
    elseif containsAny(topic, {"hilang", "lenyap", "vanish"}) then
        code = SCRIPT_TEMPLATES.vanish
    elseif containsAny(topic, {"neon", "warna warni", "pelangi"}) then
        code = SCRIPT_TEMPLATES.neon
    else
        code = SCRIPT_TEMPLATES.rotate
    end

    generatedCode = code
    output.Text = code

    return "Script berhasil dibuat. Periksa panel GENERATED SCRIPT di bawah."
end

local function insertGeneratedScript()
    if generatedCode == "" then
        addMessage("AI", "Belum ada script. Buat script terlebih dahulu.")
        return
    end

    local target

    for _, part in ipairs(selectedParts()) do
        target = part
        break
    end

    if not target then
        local folder = makeFolder()

        target = makePart(
            folder,
            "UGC_Script_Target",
            Vector3.new(4, 1, 4),
            Vector3.new(0, 3, 15),
            COLORS.Purple
        )
    end

    local scriptObject = Instance.new("Script")
    scriptObject.Name = "UGC_GeneratedScript"

    local ok, err = pcall(function()
        scriptObject.Source = generatedCode
    end)

    if not ok then
        scriptObject:Destroy()
        addMessage(
            "AI",
            "Rustudio tidak mengizinkan pemasangan Source secara langsung. Script tetap tersedia di panel untuk disalin.\n\n" .. tostring(err)
        )
        return
    end

    scriptObject.Parent = target

    addMessage(
        "AI",
        "Script berhasil dimasukkan ke objek: " .. target.Name
    )
end

-- =====================================================
-- COMMAND ENGINE
-- =====================================================

local function runCommand(raw)
    local text = string.lower(tostring(raw or ""))
    text = string.gsub(text, "^%s+", "")
    text = string.gsub(text, "%s+$", "")

    if text == "" then
        return "Tulis perintah terlebih dahulu."
    end

    if containsAny(text, {"help", "bantuan", "perintah"}) then
        return [[
PERINTAH YANG TERSEDIA

Studio:
- buat studio
- hapus studio

Karakter:
- buat dummy
- buat avatar

Objek:
- buat part
- buat 5 part merah
- buat lantai
- buat panggung
- buat rumah

Script:
- buat script putar
- buat script sentuh
- buat script hilang
- buat script neon

Edit objek yang dipilih:
- warna merah
- warna biru
- geser ke atas
- geser ke bawah
- geser ke kanan
- geser ke kiri
- duplikat
- hapus objek
]]
    end

    if containsAny(text, {"hapus studio", "delete studio", "remove studio"}) then
        local folder = getFolder()

        if folder then
            folder:Destroy()
            return "Studio berhasil dihapus."
        end

        return "Studio belum tersedia."
    end

    if containsAny(text, {"buat studio", "bikin studio", "create studio"}) then
        createStudio()
        return "Studio berhasil dibuat. Sekarang kamu bisa membuat dummy dan objek."
    end

    if containsAny(text, {"buat dummy", "bikin dummy", "buat avatar", "buat karakter"}) then
        createDummy()
        return "Dummy R6 berhasil dibuat dengan Humanoid, Motor6D, dan attachment dasar."
    end

    if containsAny(text, {"buat rumah", "bikin rumah", "create house"}) then
        createHouse()
        return "Rumah sederhana berhasil dibuat."
    end

    if containsAny(text, {"buat script", "bikin script", "generate script"}) then
        return generateScript(text)
    end

    if containsAny(text, {"buat lantai", "buat panggung", "buat platform"}) then
        createPlatform()
        return "Platform berhasil dibuat."
    end

    if containsAny(text, {"buat part", "bikin part", "buat balok", "buat kotak"}) then
        local count = tonumber(string.match(text, "(%d+)")) or 1
        count = math.clamp(count, 1, 20)

        local color = getColor(text)
        local total = createParts(count, color)

        return tostring(total) .. " part berhasil dibuat."
    end

    if containsAny(text, {"warna ", "ubah warna", "ganti warna", "color "}) then
        local total = recolorSelection(getColor(text))

        if total == 0 then
            return "Pilih objek terlebih dahulu, lalu perintah warna."
        end

        return tostring(total) .. " bagian objek berhasil diwarnai."
    end

    if containsAny(text, {"duplikat", "duplicate", "salin objek"}) then
        local total = duplicateSelection()

        if total == 0 then
            return "Pilih objek yang ingin diduplikasi terlebih dahulu."
        end

        return tostring(total) .. " objek berhasil diduplikasi."
    end

    if containsAny(text, {"hapus objek", "hapus pilihan", "delete selected"}) then
        local total = deleteSelection()

        if total == 0 then
            return "Tidak ada objek yang dipilih."
        end

        return tostring(total) .. " objek berhasil dihapus."
    end

    if containsAny(text, {"geser", "pindahkan", "move"}) then
        local direction = "atas"

        if string.find(text, "bawah", 1, true) then
            direction = "bawah"
        elseif string.find(text, "kanan", 1, true) then
            direction = "kanan"
        elseif string.find(text, "kiri", 1, true) then
            direction = "kiri"
        elseif string.find(text, "depan", 1, true) then
            direction = "depan"
        elseif string.find(text, "belakang", 1, true) then
            direction = "belakang"
        end

        local total = moveSelection(direction)

        if total == 0 then
            return "Pilih objek yang ingin digeser terlebih dahulu."
        end

        return tostring(total) .. " objek digeser ke " .. direction .. "."
    end

    return [[
Aku belum memahami perintah itu.

Coba gunakan perintah yang lebih spesifik.
Contoh:
- Buat studio
- Buat dummy
- Buat 5 part biru
- Buat script putar

Ketik "help" untuk melihat daftar perintah.
]]
end

-- =====================================================
-- UI EVENTS
-- =====================================================

local function submitCommand()
    local command = input.Text

    if command == "" then
        return
    end

    input.Text = ""

    addMessage("YOU", command)

    local ok, response = pcall(function()
        return runCommand(command)
    end)

    if ok then
        addMessage("AI", response)
    else
        addMessage("AI", "Terjadi error:\n" .. tostring(response))
    end
end

sendButton.MouseButton1Click:Connect(submitCommand)

input.FocusLost:Connect(function(enterPressed)
    if enterPressed then
        submitCommand()
    end
end)

studioButton.MouseButton1Click:Connect(function()
    createStudio()
    addMessage("AI", "Studio berhasil dibuat.")
end)

dummyButton.MouseButton1Click:Connect(function()
    createDummy()
    addMessage("AI", "Dummy R6 berhasil dibuat.")
end)

partButton.MouseButton1Click:Connect(function()
    createParts(1, COLORS.Purple)
    addMessage("AI", "Part berhasil dibuat.")
end)

scriptButton.MouseButton1Click:Connect(function()
    local response = generateScript("putar")
    addMessage("AI", response)
end)

insertButton.MouseButton1Click:Connect(insertGeneratedScript)

-- =====================================================
-- STARTUP
-- =====================================================

addMessage(
    "AI",
    [[
UGC AI Assistant V2 aktif.

Aku bisa membantu membuat studio, dummy R6, objek 3D sederhana, dan script Luau.

Coba ketik:
"buat studio"

Ketik "help" untuk melihat semua perintah.
]]
)

print("UGC AI Assistant V2 loaded successfully.")
