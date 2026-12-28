
-- UGC AI ASSISTANT V2.1
-- MOBILE FIRST EDITION
-- No DockWidgetPluginGui
-- No automatic keyboard focus
-- No FocusLost auto-submit

local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local Workspace = game:GetService("Workspace")
local Selection = game:GetService("Selection")
local TextService = game:GetService("TextService")

local COLORS = {
    bg = Color3.fromRGB(12, 14, 24),
    panel = Color3.fromRGB(22, 25, 39),
    panel2 = Color3.fromRGB(31, 35, 53),
    purple = Color3.fromRGB(139, 92, 246),
    cyan = Color3.fromRGB(75, 210, 220),
    white = Color3.fromRGB(240, 242, 255),
    muted = Color3.fromRGB(150, 157, 180),
    green = Color3.fromRGB(80, 210, 150),
    red = Color3.fromRGB(235, 90, 110)
}

local STUDIO_NAME = "UGC_Creation_Studio"
local generatedCode = ""

-- Remove previous UI
pcall(function()
    local old = CoreGui:FindFirstChild("UGCAssistantV21")
    if old then old:Destroy() end
end)

local function create(class, parent, props)
    local obj = Instance.new(class)
    for k, v in pairs(props or {}) do
        pcall(function()
            obj[k] = v
        end)
    end
    obj.Parent = parent
    return obj
end

local function round(obj, radius)
    create("UICorner", obj, {
        CornerRadius = UDim.new(0, radius or 10)
    })
end

local function outline(obj, color)
    create("UIStroke", obj, {
        Color = color or COLORS.purple,
        Transparency = 0.65,
        Thickness = 1
    })
end

local function button(parent, text, size, position, color)
    local b = create("TextButton", parent, {
        Size = size,
        Position = position,
        BackgroundColor3 = color or COLORS.panel2,
        Text = text,
        TextColor3 = COLORS.white,
        Font = Enum.Font.GothamBold,
        TextSize = 11,
        BorderSizePixel = 0,
        AutoButtonColor = true
    })
    round(b, 9)
    return b
end

-- ==================================================
-- SCREEN GUI
-- ==================================================

local screen = create("ScreenGui", CoreGui, {
    Name = "UGCAssistantV21",
    DisplayOrder = 999,
    IgnoreGuiInset = true,
    ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling
})

local main = create("Frame", screen, {
    Name = "Main",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.new(0.94, 0, 0.82, 0),
    BackgroundColor3 = COLORS.bg,
    BorderSizePixel = 0,
    ClipsDescendants = true
})
round(main, 15)
outline(main, COLORS.purple)

-- Header
local header = create("Frame", main, {
    Size = UDim2.new(1, 0, 0, 55),
    BackgroundColor3 = COLORS.panel,
    BorderSizePixel = 0
})

create("TextLabel", header, {
    Position = UDim2.fromOffset(13, 7),
    Size = UDim2.new(1, -65, 0, 23),
    BackgroundTransparency = 1,
    Text = "UGC AI ASSISTANT",
    TextColor3 = COLORS.white,
    Font = Enum.Font.GothamBold,
    TextSize = 15,
    TextXAlignment = Enum.TextXAlignment.Left
})

create("TextLabel", header, {
    Position = UDim2.fromOffset(14, 31),
    Size = UDim2.new(1, -65, 0, 15),
    BackgroundTransparency = 1,
    Text = "V2.1 MOBILE • LOCAL MODE",
    TextColor3 = COLORS.cyan,
    Font = Enum.Font.GothamBold,
    TextSize = 9,
    TextXAlignment = Enum.TextXAlignment.Left
})

local closeButton = button(
    header,
    "✕",
    UDim2.fromOffset(35, 35),
    UDim2.new(1, -44, 0, 10),
    COLORS.red
)

-- Tabs
local tabs = create("Frame", main, {
    Position = UDim2.fromOffset(9, 62),
    Size = UDim2.new(1, -18, 0, 35),
    BackgroundTransparency = 1
})

local chatTab = button(
    tabs,
    "CHAT",
    UDim2.new(0.5, -4, 1, 0),
    UDim2.new(0, 0, 0, 0),
    COLORS.purple
)

local codeTab = button(
    tabs,
    "SCRIPT",
    UDim2.new(0.5, -4, 1, 0),
    UDim2.new(0.5, 4, 0, 0)
)

-- Content containers
local chatPage = create("Frame", main, {
    Position = UDim2.fromOffset(9, 105),
    Size = UDim2.new(1, -18, 1, -164),
    BackgroundTransparency = 1
})

local codePage = create("Frame", main, {
    Position = UDim2.fromOffset(9, 105),
    Size = UDim2.new(1, -18, 1, -164),
    BackgroundTransparency = 1,
    Visible = false
})

-- Chat history
local chat = create("ScrollingFrame", chatPage, {
    Size = UDim2.new(1, 0, 1, -92),
    BackgroundColor3 = COLORS.panel,
    BorderSizePixel = 0,
    ScrollBarThickness = 3,
    ScrollBarImageColor3 = COLORS.purple,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y
})
round(chat, 10)

create("UIPadding", chat, {
    PaddingTop = UDim.new(0, 8),
    PaddingBottom = UDim.new(0, 8),
    PaddingLeft = UDim.new(0, 8),
    PaddingRight = UDim.new(0, 8)
})

local list = create("UIListLayout", chat, {
    Padding = UDim.new(0, 7),
    SortOrder = Enum.SortOrder.LayoutOrder
})

local function addMessage(role, message)
    message = tostring(message)

    local width = math.max(100, chat.AbsoluteSize.X - 38)
    local measured = TextService:GetTextSize(
        message,
        12,
        Enum.Font.Gotham,
        Vector2.new(width, 2000)
    )

    local h = math.max(47, measured.Y + 32)

    local card = create("Frame", chat, {
        Size = UDim2.new(1, -3, 0, h),
        BackgroundColor3 = role == "YOU"
            and Color3.fromRGB(40, 38, 65)
            or COLORS.panel2,
        BorderSizePixel = 0
    })
    round(card, 8)

    create("TextLabel", card, {
        Position = UDim2.fromOffset(9, 5),
        Size = UDim2.new(1, -18, 0, 14),
        BackgroundTransparency = 1,
        Text = role == "YOU" and "YOU" or "ASSISTANT",
        TextColor3 = role == "YOU" and COLORS.cyan or COLORS.purple,
        Font = Enum.Font.GothamBold,
        TextSize = 9,
        TextXAlignment = Enum.TextXAlignment.Left
    })

    create("TextLabel", card, {
        Position = UDim2.fromOffset(9, 21),
        Size = UDim2.new(1, -18, 1, -25),
        BackgroundTransparency = 1,
        Text = message,
        TextColor3 = COLORS.white,
        Font = Enum.Font.Gotham,
        TextSize = 12,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top
    })

    task.defer(function()
        chat.CanvasPosition = Vector2.new(
            0,
            math.max(0, list.AbsoluteContentSize.Y)
        )
    end)
end

-- Input area
local inputArea = create("Frame", chatPage, {
    Position = UDim2.new(0, 0, 1, -82),
    Size = UDim2.new(1, 0, 0, 78),
    BackgroundColor3 = COLORS.panel,
    BorderSizePixel = 0
})
round(inputArea, 10)

local input = create("TextBox", inputArea, {
    Position = UDim2.fromOffset(7, 7),
    Size = UDim2.new(1, -75, 1, -14),
    BackgroundColor3 = COLORS.panel2,
    BorderSizePixel = 0,
    PlaceholderText = "Tulis perintah...",
    PlaceholderColor3 = COLORS.muted,
    Text = "",
    TextColor3 = COLORS.white,
    Font = Enum.Font.Gotham,
    TextSize = 12,
    ClearTextOnFocus = false,
    MultiLine = false,
    TextXAlignment = Enum.TextXAlignment.Left
})
round(input, 8)

local send = button(
    inputArea,
    "SEND",
    UDim2.new(0, 59, 1, -14),
    UDim2.new(1, -66, 0, 7),
    COLORS.purple
)

-- Quick actions
local quick = create("Frame", chatPage, {
    Position = UDim2.new(0, 0, 1, -132),
    Size = UDim2.new(1, 0, 0, 42),
    BackgroundTransparency = 1
})

local function quickButton(text, x, callback)
    local b = button(
        quick,
        text,
        UDim2.new(0.25, -5, 1, 0),
        UDim2.new(x, 0, 0, 0)
    )
    b.MouseButton1Click:Connect(callback)
    return b
end

-- ==================================================
-- GENERATORS
-- ==================================================

local function getFolder()
    local folder = Workspace:FindFirstChild(STUDIO_NAME)
    if not folder then
        folder = Instance.new("Folder")
        folder.Name = STUDIO_NAME
        folder.Parent = Workspace
    end
    return folder
end

local function makePart(parent, name, size, position, color)
    local p = Instance.new("Part")
    p.Name = name
    p.Size = size
    p.Position = position
    p.Anchored = true
    p.Material = Enum.Material.SmoothPlastic
    p.Color = color or COLORS.purple
    p.TopSurface = Enum.SurfaceType.Smooth
    p.BottomSurface = Enum.SurfaceType.Smooth
    p.Parent = parent
    return p
end

local function createStudio()
    local old = Workspace:FindFirstChild(STUDIO_NAME)
    if old then old:Destroy() end

    local folder = getFolder()

    makePart(
        folder, "Studio_Floor",
        Vector3.new(60, 1, 60),
        Vector3.new(0, 0, 0),
        Color3.fromRGB(35, 38, 55)
    )

    makePart(
        folder, "Studio_Back_Wall",
        Vector3.new(60, 15, 1),
        Vector3.new(0, 7.5, -30),
        COLORS.panel2
    )

    makePart(
        folder, "Studio_Left_Wall",
        Vector3.new(1, 15, 60),
        Vector3.new(-30, 7.5, 0),
        COLORS.panel2
    )

    makePart(
        folder, "Studio_Right_Wall",
        Vector3.new(1, 15, 60),
        Vector3.new(30, 7.5, 0),
        COLORS.panel2
    )

    makePart(
        folder, "Avatar_Platform",
        Vector3.new(12, 1, 12),
        Vector3.new(0, 1, 0),
        COLORS.purple
    )

    makePart(
        folder, "Preview_Platform",
        Vector3.new(8, 0.5, 8),
        Vector3.new(0, 1.75, -15),
        COLORS.cyan
    )
end

local function createDummy()
    local folder = getFolder()

    local old = folder:FindFirstChild("UGC_Dummy")
    if old then old:Destroy() end

    local model = Instance.new("Model")
    model.Name = "UGC_Dummy"

    local base = Vector3.new(0, 3, 0)
    local skin = Color3.fromRGB(235, 190, 145)
    local shirt = Color3.fromRGB(90, 95, 155)

    local function body(name, size, offset, color, invisible)
        local p = Instance.new("Part")
        p.Name = name
        p.Size = size
        p.CFrame = CFrame.new(base + offset)
        p.Color = color
        p.Anchored = false
        p.CanCollide = false
        p.Transparency = invisible and 1 or 0
        p.Parent = model
        return p
    end

    local root = body(
        "HumanoidRootPart",
        Vector3.new(2, 2, 1),
        Vector3.zero,
        skin,
        true
    )
    root.Anchored = true

    local torso = body(
        "Torso",
        Vector3.new(2, 2, 1),
        Vector3.zero,
        shirt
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
        shirt
    )

    local rightLeg = body(
        "Right Leg",
        Vector3.new(1, 2, 1),
        Vector3.new(0.5, -2, 0),
        shirt
    )

    local function motor(parent, name, a, b, c0, c1)
        local m = Instance.new("Motor6D")
        m.Name = name
        m.Part0 = a
        m.Part1 = b
        m.C0 = c0
        m.C1 = c1
        m.Parent = parent
    end

    motor(root, "RootJoint", root, torso, CFrame.new(), CFrame.new())
    motor(torso, "Neck", torso, head,
        CFrame.new(0, 1, 0), CFrame.new(0, -0.5, 0))
    motor(torso, "Left Shoulder", torso, leftArm,
        CFrame.new(-1, 0.5, 0), CFrame.new(0.5, 0.5, 0))
    motor(torso, "Right Shoulder", torso, rightArm,
        CFrame.new(1, 0.5, 0), CFrame.new(-0.5, 0.5, 0))
    motor(torso, "Left Hip", torso, leftLeg,
        CFrame.new(-0.5, -1, 0), CFrame.new(0, 1, 0))
    motor(torso, "Right Hip", torso, rightLeg,
        CFrame.new(0.5, -1, 0), CFrame.new(0, 1, 0))

    local humanoid = Instance.new("Humanoid")
    humanoid.DisplayName = "UGC Dummy"
    humanoid.Parent = model

    model.PrimaryPart = root
    model.Parent = folder
end

local function createParts(count, color)
    local folder = getFolder()
    count = math.clamp(count or 1, 1, 20)

    for i = 1, count do
        makePart(
            folder,
            "UGC_Part_" .. i,
            Vector3.new(4, 2, 4),
            Vector3.new((i - 1) * 5, 3, 10),
            color
        )
    end
end

-- ==================================================
-- SELECTION TOOLS
-- ==================================================

local function getParts()
    local result = {}

    for _, obj in ipairs(Selection:Get()) do
        if obj:IsA("BasePart") then
            table.insert(result, obj)
        elseif obj:IsA("Model") then
            for _, child in ipairs(obj:GetDescendants()) do
                if child:IsA("BasePart") then
                    table.insert(result, child)
                end
            end
        end
    end

    return result
end

local function colorSelected(color)
    local parts = getParts()
    for _, p in ipairs(parts) do
        p.Color = color
    end
    return #parts
end

local function moveSelected(offset)
    local objects = Selection:Get()

    for _, obj in ipairs(objects) do
        if obj:IsA("BasePart") then
            obj.Position = obj.Position + offset
        elseif obj:IsA("Model") then
            obj:PivotTo(obj:GetPivot() + offset)
        end
    end

    return #objects
end

local function duplicateSelected()
    local objects = Selection:Get()
    local clones = {}

    for _, obj in ipairs(objects) do
        local clone = obj:Clone()
        clone.Parent = obj.Parent

        if clone:IsA("BasePart") then
            clone.Position = clone.Position + Vector3.new(4, 0, 0)
        elseif clone:IsA("Model") then
            clone:PivotTo(clone:GetPivot() + Vector3.new(4, 0, 0))
        end

        table.insert(clones, clone)
    end

    if #clones > 0 then
        Selection:Set(clones)
    end

    return #clones
end

local function deleteSelected()
    local objects = Selection:Get()
    local count = #objects

    for _, obj in ipairs(objects) do
        obj:Destroy()
    end

    return count
end

-- ==================================================
-- SCRIPT GENERATOR
-- ==================================================

local scripts = {
    rotate = [[
local part = script.Parent

while true do
    part.CFrame = part.CFrame * CFrame.Angles(0, math.rad(2), 0)
    task.wait(0.03)
end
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

    touch = [[
local part = script.Parent

part.Touched:Connect(function(hit)
    if not hit or not hit.Parent then return end

    part.Color = Color3.fromRGB(
        math.random(50, 255),
        math.random(50, 255),
        math.random(50, 255)
    )
end)
]]
}

local function makeScript(kind)
    generatedCode = scripts[kind] or scripts.rotate
    return "Script " .. kind .. " berhasil dibuat. Buka tab SCRIPT."
end

-- ==================================================
-- COMMAND ENGINE
-- ==================================================

local function has(text, words)
    for _, word in ipairs(words) do
        if string.find(text, word, 1, true) then
            return true
        end
    end
    return false
end

local function getColor(text)
    if has(text, {"merah", "red"}) then
        return Color3.fromRGB(235, 75, 85)
    elseif has(text, {"biru", "blue"}) then
        return Color3.fromRGB(65, 125, 245)
    elseif has(text, {"hijau", "green"}) then
        return Color3.fromRGB(70, 190, 115)
    elseif has(text, {"kuning", "yellow"}) then
        return Color3.fromRGB(250, 210, 75)
    elseif has(text, {"pink"}) then
        return Color3.fromRGB(245, 115, 190)
    elseif has(text, {"cyan", "toska"}) then
        return COLORS.cyan
    elseif has(text, {"hitam", "black"}) then
        return Color3.fromRGB(25, 27, 35)
    elseif has(text, {"putih", "white"}) then
        return Color3.fromRGB(240, 240, 240)
    end

    return COLORS.purple
end

local function command(raw)
    local text = string.lower(tostring(raw or ""))

    if has(text, {"help", "bantuan", "perintah"}) then
        return [[
DAFTAR PERINTAH

Studio:
buat studio
hapus studio

Karakter:
buat dummy
buat avatar

Objek:
buat part
buat 5 part biru

Script:
buat script putar
buat script neon
buat script sentuh

Edit pilihan:
warna merah
warna biru
geser atas
geser bawah
geser kanan
geser kiri
duplikat
hapus objek
]]
    end

    if has(text, {"buat studio", "bikin studio"}) then
        createStudio()
        return "Studio berhasil dibuat."
    end

    if has(text, {"hapus studio"}) then
        local folder = Workspace:FindFirstChild(STUDIO_NAME)
        if folder then
            folder:Destroy()
            return "Studio berhasil dihapus."
        end
        return "Studio belum ada."
    end

    if has(text, {"buat dummy", "buat avatar", "buat karakter"}) then
        createDummy()
        return "Dummy R6 berhasil dibuat."
    end

    if has(text, {"buat script", "bikin script"}) then
        if has(text, {"neon", "pelangi", "warna"}) then
            return makeScript("neon")
        elseif has(text, {"sentuh", "touch"}) then
            return makeScript("touch")
        else
            return makeScript("rotate")
        end
    end

    if has(text, {"buat part", "bikin part", "buat kotak"}) then
        local count = tonumber(string.match(text, "%d+")) or 1
        count = math.clamp(count, 1, 20)
        createParts(count, getColor(text))
        return tostring(count) .. " part berhasil dibuat."
    end

    if has(text, {"warna", "ubah warna", "ganti warna"}) then
        local count = colorSelected(getColor(text))
        return count > 0
            and tostring(count) .. " bagian berhasil diwarnai."
            or "Pilih objek terlebih dahulu."
    end

    if has(text, {"duplikat", "duplicate", "salin"}) then
        local count = duplicateSelected()
        return count > 0
            and tostring(count) .. " objek berhasil diduplikasi."
            or "Pilih objek terlebih dahulu."
    end

    if has(text, {"hapus objek", "hapus pilihan"}) then
        local count = deleteSelected()
        return count > 0
            and tostring(count) .. " objek berhasil dihapus."
            or "Tidak ada objek yang dipilih."
    end

    if has(text, {"geser", "pindahkan"}) then
        local offset = Vector3.new(0, 3, 0)

        if string.find(text, "bawah", 1, true) then
            offset = Vector3.new(0, -3, 0)
        elseif string.find(text, "kanan", 1, true) then
            offset = Vector3.new(3, 0, 0)
        elseif string.find(text, "kiri", 1, true) then
            offset = Vector3.new(-3, 0, 0)
        end

        local count = moveSelected(offset)
        return count > 0
            and tostring(count) .. " objek berhasil digeser."
            or "Pilih objek terlebih dahulu."
    end

    return 'Aku belum memahami perintah itu. Ketik "help" untuk melihat daftar perintah.'
end

-- ==================================================
-- SCRIPT PAGE
-- ==================================================

local codeBox = create("TextBox", codePage, {
    Size = UDim2.new(1, 0, 1, -47),
    BackgroundColor3 = Color3.fromRGB(8, 10, 17),
    BorderSizePixel = 0,
    Text = "-- Script akan muncul di sini",
    TextColor3 = COLORS.cyan,
    Font = Enum.Font.Code,
    TextSize = 11,
    TextWrapped = false,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Top,
    MultiLine = true,
    ClearTextOnFocus = false
})
round(codeBox, 9)

local insertScriptButton = button(
    codePage,
    "INSERT SCRIPT",
    UDim2.new(1, 0, 0, 38),
    UDim2.new(0, 0, 1, -38),
    COLORS.purple
)

insertScriptButton.MouseButton1Click:Connect(function()
    if generatedCode == "" then
        addMessage("AI", "Buat script terlebih dahulu.")
        chatPage.Visible = true
        codePage.Visible = false
        return
    end

    local target = getParts()[1]

    if not target then
        addMessage("AI", "Pilih part terlebih dahulu.")
        chatPage.Visible = true
        codePage.Visible = false
        return
    end

    local obj = Instance.new("Script")
    obj.Name = "UGC_GeneratedScript"

    local ok, err = pcall(function()
        obj.Source = generatedCode
    end)

    if not ok then
        obj:Destroy()
        addMessage("AI", "Rustudio tidak mengizinkan pemasangan script otomatis: " .. tostring(err))
        chatPage.Visible = true
        codePage.Visible = false
        return
    end

    obj.Parent = target
    addMessage("AI", "Script berhasil dimasukkan ke " .. target.Name)
    chatPage.Visible = true
    codePage.Visible = false
end)

-- ==================================================
-- TAB ACTIONS
-- ==================================================

chatTab.MouseButton1Click:Connect(function()
    chatPage.Visible = true
    codePage.Visible = false
    chatTab.BackgroundColor3 = COLORS.purple
    codeTab.BackgroundColor3 = COLORS.panel2
end)

codeTab.MouseButton1Click:Connect(function()
    chatPage.Visible = false
    codePage.Visible = true
    codeTab.BackgroundColor3 = COLORS.purple
    chatTab.BackgroundColor3 = COLORS.panel2
    codeBox.Text = generatedCode ~= "" and generatedCode
        or "-- Belum ada script"
end)

-- ==================================================
-- QUICK BUTTONS
-- ==================================================

quickButton("STUDIO", 0, function()
    createStudio()
    addMessage("AI", "Studio berhasil dibuat.")
end)

quickButton("DUMMY", 0.25, function()
    createDummy()
    addMessage("AI", "Dummy R6 berhasil dibuat.")
end)

quickButton("PART", 0.50, function()
    createParts(1, COLORS.purple)
    addMessage("AI", "Part berhasil dibuat.")
end)

quickButton("HELP", 0.75, function()
    addMessage("AI", command("help"))
end)

-- ==================================================
-- SEND BUTTON
-- ==================================================

local busy = false

send.MouseButton1Click:Connect(function()
    if busy then return end

    local message = input.Text
    if message == "" then return end

    busy = true
    input.Text = ""

    addMessage("YOU", message)

    local ok, result = pcall(function()
        return command(message)
    end)

    if ok then
        addMessage("AI", result)
    else
        addMessage("AI", "Error: " .. tostring(result))
    end

    busy = false
end)

-- Close and reopen using toolbar
closeButton.MouseButton1Click:Connect(function()
    main.Visible = false
end)

local toolbar = plugin:CreateToolbar("UGC Assistant")
local openButton = toolbar:CreateButton(
    "OpenUGCV21",
    "Buka UGC AI Assistant V2.1",
    ""
)

openButton.Click:Connect(function()
    main.Visible = not main.Visible
end)

addMessage(
    "AI",
    "UGC Assistant V2.1 aktif. Keyboard hanya dibuka ketika kolom input disentuh. Ketik help untuk melihat perintah."
)

print("UGC AI Assistant V2.1 Mobile loaded.")
