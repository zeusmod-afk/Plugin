
--[[
    UGC AI ASSISTANT V1
    Custom Rustudio Plugin
    Local Builder Edition
]]

local toolbar = plugin:CreateToolbar("UGC AI")
local openButton = toolbar:CreateButton(
    "UGCAssistant",
    "Open UGC AI Assistant",
    ""
)

openButton.ClickableWhenViewportHidden = true

local widgetInfo = DockWidgetPluginGuiInfo.new(
    Enum.InitialDockState.Right,
    true,
    false,
    380,
    550,
    300,
    400
)

local widget = plugin:CreateDockWidgetPluginGui(
    "UGC_AI_ASSISTANT_V1",
    widgetInfo
)

widget.Title = "UGC AI Assistant"

-- COLORS

local BG = Color3.fromRGB(16, 18, 27)
local PANEL = Color3.fromRGB(25, 28, 40)
local PURPLE = Color3.fromRGB(137, 101, 255)
local WHITE = Color3.fromRGB(240, 240, 250)
local MUTED = Color3.fromRGB(155, 160, 180)

-- UI HELPERS

local function create(class, props, parent)
    local obj = Instance.new(class)

    for key, value in pairs(props) do
        obj[key] = value
    end

    obj.Parent = parent
    return obj
end

local main = create("Frame", {
    Size = UDim2.fromScale(1, 1),
    BackgroundColor3 = BG,
    BorderSizePixel = 0
}, widget)

local header = create("Frame", {
    Size = UDim2.new(1, 0, 0, 65),
    BackgroundColor3 = PANEL,
    BorderSizePixel = 0
}, main)

create("TextLabel", {
    Position = UDim2.new(0, 15, 0, 8),
    Size = UDim2.new(1, -30, 0, 27),
    BackgroundTransparency = 1,
    Text = "UGC AI ASSISTANT",
    TextColor3 = WHITE,
    Font = Enum.Font.GothamBold,
    TextSize = 17,
    TextXAlignment = Enum.TextXAlignment.Left
}, header)

create("TextLabel", {
    Position = UDim2.new(0, 15, 0, 35),
    Size = UDim2.new(1, -30, 0, 18),
    BackgroundTransparency = 1,
    Text = "LOCAL BUILDER V1",
    TextColor3 = PURPLE,
    Font = Enum.Font.GothamMedium,
    TextSize = 10,
    TextXAlignment = Enum.TextXAlignment.Left
}, header)

local output = create("ScrollingFrame", {
    Position = UDim2.new(0, 10, 0, 75),
    Size = UDim2.new(1, -20, 1, -175),
    BackgroundColor3 = PANEL,
    BorderSizePixel = 0,
    ScrollBarThickness = 4,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y
}, main)

create("UIPadding", {
    PaddingTop = UDim.new(0, 10),
    PaddingBottom = UDim.new(0, 10),
    PaddingLeft = UDim.new(0, 10),
    PaddingRight = UDim.new(0, 10)
}, output)

create("UIListLayout", {
    Padding = UDim.new(0, 8),
    SortOrder = Enum.SortOrder.LayoutOrder
}, output)

local function message(text, isAI)
    local label = create("TextLabel", {
        Size = UDim2.new(1, -5, 0, 45),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = isAI and BG or Color3.fromRGB(45, 37, 72),
        BorderSizePixel = 0,
        Text = text,
        TextColor3 = isAI and WHITE or Color3.fromRGB(220, 210, 255),
        TextSize = 12,
        Font = Enum.Font.Gotham,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top
    }, output)

    create("UIPadding", {
        PaddingTop = UDim.new(0, 10),
        PaddingBottom = UDim.new(0, 10),
        PaddingLeft = UDim.new(0, 10),
        PaddingRight = UDim.new(0, 10)
    }, label)

    task.defer(function()
        output.CanvasPosition = Vector2.new(
            0,
            math.max(0, output.AbsoluteCanvasSize.Y)
        )
    end)
end

-- BUILDER FUNCTIONS

local function makePart(name, size, position, color, parent)
    local part = Instance.new("Part")
    part.Name = name
    part.Size = size
    part.Position = position
    part.Color = color
    part.Anchored = true
    part.TopSurface = Enum.SurfaceType.Smooth
    part.BottomSurface = Enum.SurfaceType.Smooth
    part.Parent = parent

    return part
end

local function createStudio()
    local old = workspace:FindFirstChild("UGC_Creation_Studio")

    if old then
        old:Destroy()
    end

    local studio = Instance.new("Model")
    studio.Name = "UGC_Creation_Studio"
    studio.Parent = workspace

    local dark = Color3.fromRGB(25, 27, 42)

    makePart(
        "StudioFloor",
        Vector3.new(36, 1, 30),
        Vector3.new(0, 0, 0),
        dark,
        studio
    )

    makePart(
        "BackWall",
        Vector3.new(36, 15, 1),
        Vector3.new(0, 7.5, -15),
        Color3.fromRGB(36, 35, 60),
        studio
    )

    makePart(
        "LeftWall",
        Vector3.new(1, 15, 30),
        Vector3.new(-18, 7.5, 0),
        dark,
        studio
    )

    makePart(
        "RightWall",
        Vector3.new(1, 15, 30),
        Vector3.new(18, 7.5, 0),
        dark,
        studio
    )

    makePart(
        "AvatarPlatform",
        Vector3.new(9, 0.5, 9),
        Vector3.new(0, 1, -2),
        PURPLE,
        studio
    )

    local lightPart = makePart(
        "StudioLight",
        Vector3.new(1, 1, 1),
        Vector3.new(0, 12, -2),
        WHITE,
        studio
    )

    lightPart.Transparency = 1
    lightPart.CanCollide = false

    local light = Instance.new("PointLight")
    light.Brightness = 3
    light.Range = 30
    light.Color = PURPLE
    light.Parent = lightPart

    return studio
end

local function createDummy(parent)
    local previous = parent:FindFirstChild("UGC_Dummy")

    if previous then
        previous:Destroy()
    end

    local dummy = Instance.new("Model")
    dummy.Name = "UGC_Dummy"

    local origin = Vector3.new(0, 4, -2)
    local skin = Color3.fromRGB(235, 195, 160)

    local function body(name, size, offset, color)
        local part = Instance.new("Part")
        part.Name = name
        part.Size = size
        part.Position = origin + offset
        part.Color = color
        part.Anchored = false
        part.CanCollide = false
        part.Parent = dummy
        return part
    end

    local root = body(
        "HumanoidRootPart",
        Vector3.new(2, 2, 1),
        Vector3.new(0, 0, 0),
        skin
    )

    root.Transparency = 1
    root.Anchored = true

    local torso = body(
        "Torso",
        Vector3.new(2, 2, 1),
        Vector3.new(0, 0, 0),
        Color3.fromRGB(100, 85, 210)
    )

    local head = body(
        "Head",
        Vector3.new(2, 1, 1),
        Vector3.new(0, 1.5, 0),
        skin
    )

    local leftArm = body(
        "Left Arm",
        Vector3.new(1, 2, 1),
        Vector3.new(-1.5, 0, 0),
        skin
    )

    local rightArm = body(
        "Right Arm",
        Vector3.new(1, 2, 1),
        Vector3.new(1.5, 0, 0),
        skin
    )

    local leftLeg = body(
        "Left Leg",
        Vector3.new(1, 2, 1),
        Vector3.new(-0.5, -2, 0),
        Color3.fromRGB(40, 45, 75)
    )

    local rightLeg = body(
        "Right Leg",
        Vector3.new(1, 2, 1),
        Vector3.new(0.5, -2, 0),
        Color3.fromRGB(40, 45, 75)
    )

    local function motor(name, p0, p1, c0, c1)
        local m = Instance.new("Motor6D")
        m.Name = name
        m.Part0 = p0
        m.Part1 = p1
        m.C0 = c0
        m.C1 = c1
        m.Parent = p0
    end

    motor("RootJoint", root, torso,
        CFrame.new(), CFrame.new())

    motor("Neck", torso, head,
        CFrame.new(0, 1, 0),
        CFrame.new(0, -0.5, 0))

    motor("Left Shoulder", torso, leftArm,
        CFrame.new(-1, 0.5, 0),
        CFrame.new(0.5, 0.5, 0))

    motor("Right Shoulder", torso, rightArm,
        CFrame.new(1, 0.5, 0),
        CFrame.new(-0.5, 0.5, 0))

    motor("Left Hip", torso, leftLeg,
        CFrame.new(-0.5, -1, 0),
        CFrame.new(0, 1, 0))

    motor("Right Hip", torso, rightLeg,
        CFrame.new(0.5, -1, 0),
        CFrame.new(0, 1, 0))

    local humanoid = Instance.new("Humanoid")
    humanoid.RigType = Enum.HumanoidRigType.R6
    humanoid.Parent = dummy

    dummy.PrimaryPart = root
    dummy.Parent = parent

    return dummy
end

-- COMMAND ENGINE

local function executeCommand(prompt)
    local text = string.lower(prompt)

    message(prompt, false)

    if string.find(text, "buat studio") or
       string.find(text, "create studio") then

        local studio = createStudio()
        message("Studio berhasil dibuat!", true)

    elseif string.find(text, "buat dummy") or
           string.find(text, "buat karakter") then

        local studio = workspace:FindFirstChild(
            "UGC_Creation_Studio"
        )

        if not studio then
            studio = createStudio()
        end

        createDummy(studio)
        message("Dummy R6 berhasil dibuat!", true)

    elseif string.find(text, "buat part") then

        local part = makePart(
            "UGC_Custom_Part",
            Vector3.new(2, 2, 2),
            Vector3.new(0, 5, 0),
            PURPLE,
            workspace
        )

        message("Part berhasil dibuat!", true)

    elseif string.find(text, "hapus studio") then

        local studio = workspace:FindFirstChild(
            "UGC_Creation_Studio"
        )

        if studio then
            studio:Destroy()
        end

        message("Studio dihapus.", true)

    elseif string.find(text, "help") or
           string.find(text, "bantuan") then

        message(
            "Perintah tersedia:\n" ..
            "- Buat studio\n" ..
            "- Buat dummy\n" ..
            "- Buat part\n" ..
            "- Hapus studio\n" ..
            "- Help",
            true
        )

    else

        message(
            "Perintah belum dikenali. Ketik 'help' untuk melihat perintah.",
            true
        )

    end
end

-- INPUT AREA

local inputArea = create("Frame", {
    Position = UDim2.new(0, 10, 1, -90),
    Size = UDim2.new(1, -20, 0, 80),
    BackgroundColor3 = PANEL,
    BorderSizePixel = 0
}, main)

local input = create("TextBox", {
    Position = UDim2.new(0, 8, 0, 8),
    Size = UDim2.new(1, -16, 0, 36),
    BackgroundColor3 = BG,
    BorderSizePixel = 0,
    PlaceholderText = "Ketik perintah...",
    PlaceholderColor3 = MUTED,
    Text = "",
    TextColor3 = WHITE,
    TextSize = 12,
    Font = Enum.Font.Gotham,
    ClearTextOnFocus = false,
    TextXAlignment = Enum.TextXAlignment.Left
}, inputArea)

local generate = create("TextButton", {
    Position = UDim2.new(0, 8, 0, 49),
    Size = UDim2.new(1, -16, 0, 25),
    BackgroundColor3 = PURPLE,
    BorderSizePixel = 0,
    Text = "EXECUTE COMMAND",
    TextColor3 = WHITE,
    TextSize = 11,
    Font = Enum.Font.GothamBold
}, inputArea)

local function submit()
    local prompt = input.Text

    if prompt == "" then
        return
    end

    input.Text = ""
    executeCommand(prompt)
end

generate.MouseButton1Click:Connect(submit)

input.FocusLost:Connect(function(enterPressed)
    if enterPressed then
        submit()
    end
end)

openButton.Click:Connect(function()
    widget.Enabled = not widget.Enabled
end)

message(
    "UGC Assistant siap!\nKetik 'help' untuk memulai.",
    true
)

print("[UGC AI] Local Builder V1 Loaded")
