-- UGC AI ASSISTANT V3
-- Compact Mobile Command Bar + Object Explorer
-- Local command assistant for Rustudio

local CoreGui = game:GetService("CoreGui")
local Workspace = game:GetService("Workspace")

-- Cleanup old version
pcall(function()
    local old = CoreGui:FindFirstChild("UGCAssistantV3")
    if old then old:Destroy() end
end)

-- Toolbar
local toolbar = plugin:CreateToolbar("UGC Assistant")
local openButton = toolbar:CreateButton(
    "OpenUGCAssistant",
    "Buka UGC Assistant",
    ""
)

-- GUI
local gui = Instance.new("ScreenGui")
gui.Name = "UGCAssistantV3"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 999
gui.Parent = CoreGui

local function create(class, props, parent)
    local obj = Instance.new(class)
    for k, v in pairs(props or {}) do
        obj[k] = v
    end
    obj.Parent = parent
    return obj
end

local function corner(parent, radius)
    create("UICorner", {
        CornerRadius = UDim.new(0, radius or 12)
    }, parent)
end

local function stroke(parent, color, thickness)
    create("UIStroke", {
        Color = color or Color3.fromRGB(35, 190, 220),
        Thickness = thickness or 1,
        Transparency = 0.25
    }, parent)
end

local function gradient(parent)
    create("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 95, 130)),
            ColorSequenceKeypoint.new(0.5, Color3.fromRGB(20, 155, 190)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 90, 125))
        }),
        Rotation = 0
    }, parent)
end

-- Main command bar
local bar = create("Frame", {
    Name = "CommandBar",
    AnchorPoint = Vector2.new(0.5, 1),
    Position = UDim2.new(0.5, 0, 1, -28),
    Size = UDim2.new(0.86, 0, 0, 54),
    BackgroundColor3 = Color3.fromRGB(0, 120, 155),
    BorderSizePixel = 0
}, gui)

corner(bar, 5)
gradient(bar)

local input = create("TextBox", {
    Name = "CommandInput",
    Position = UDim2.new(0, 12, 0, 5),
    Size = UDim2.new(1, -116, 1, -10),
    BackgroundTransparency = 1,
    Text = "",
    PlaceholderText = "tulis perintah di sini...",
    PlaceholderColor3 = Color3.fromRGB(210, 235, 240),
    TextColor3 = Color3.fromRGB(255, 255, 255),
    TextSize = 17,
    Font = Enum.Font.Gotham,
    TextXAlignment = Enum.TextXAlignment.Left,
    ClearTextOnFocus = false
}, bar)

local objectButton = create("TextButton", {
    Name = "ObjectButton",
    Position = UDim2.new(1, -100, 0, 7),
    Size = UDim2.new(0, 43, 1, -14),
    BackgroundColor3 = Color3.fromRGB(0, 65, 85),
    Text = "OBJ",
    TextColor3 = Color3.fromRGB(255, 255, 255),
    TextSize = 13,
    Font = Enum.Font.GothamBold,
    BorderSizePixel = 0
}, bar)
corner(objectButton, 6)

local sendButton = create("TextButton", {
    Name = "EnterButton",
    Position = UDim2.new(1, -51, 0, 7),
    Size = UDim2.new(0, 44, 1, -14),
    BackgroundColor3 = Color3.fromRGB(0, 65, 85),
    Text = "ENTER",
    TextColor3 = Color3.fromRGB(255, 255, 255),
    TextSize = 10,
    Font = Enum.Font.GothamBold,
    BorderSizePixel = 0
}, bar)
corner(sendButton, 6)

-- Status text
local status = create("TextLabel", {
    Name = "Status",
    AnchorPoint = Vector2.new(0.5, 1),
    Position = UDim2.new(0.5, 0, 1, -88),
    Size = UDim2.new(0.86, 0, 0, 22),
    BackgroundTransparency = 1,
    Text = "UGC Assistant siap",
    TextColor3 = Color3.fromRGB(150, 220, 230),
    TextSize = 11,
    Font = Enum.Font.Gotham,
    TextXAlignment = Enum.TextXAlignment.Center
}, gui)

local function notify(message)
    status.Text = tostring(message)
end

-- Object explorer panel
local explorer = create("Frame", {
    Name = "ObjectExplorer",
    AnchorPoint = Vector2.new(0.5, 1),
    Position = UDim2.new(0.5, 0, 1, -96),
    Size = UDim2.new(0.88, 0, 0.48, 0),
    BackgroundColor3 = Color3.fromRGB(12, 18, 25),
    BorderSizePixel = 0,
    Visible = false
}, gui)

corner(explorer, 10)
stroke(explorer, Color3.fromRGB(20, 160, 190), 1)

local explorerTitle = create("TextLabel", {
    Position = UDim2.new(0, 12, 0, 7),
    Size = UDim2.new(1, -75, 0, 28),
    BackgroundTransparency = 1,
    Text = "PROJECT OBJECTS",
    TextColor3 = Color3.fromRGB(225, 245, 250),
    TextSize = 13,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left
}, explorer)

local refreshButton = create("TextButton", {
    Position = UDim2.new(1, -65, 0, 7),
    Size = UDim2.new(0, 28, 0, 26),
    BackgroundColor3 = Color3.fromRGB(25, 65, 80),
    Text = "↻",
    TextColor3 = Color3.new(1, 1, 1),
    TextSize = 18,
    Font = Enum.Font.GothamBold,
    BorderSizePixel = 0
}, explorer)
corner(refreshButton, 5)

local closeExplorer = create("TextButton", {
    Position = UDim2.new(1, -32, 0, 7),
    Size = UDim2.new(0, 25, 0, 26),
    BackgroundColor3 = Color3.fromRGB(100, 40, 45),
    Text = "×",
    TextColor3 = Color3.new(1, 1, 1),
    TextSize = 18,
    Font = Enum.Font.GothamBold,
    BorderSizePixel = 0
}, explorer)
corner(closeExplorer, 5)

-- Service filters
local serviceBar = create("Frame", {
    Position = UDim2.new(0, 8, 0, 40),
    Size = UDim2.new(1, -16, 0, 30),
    BackgroundTransparency = 1
}, explorer)

local serviceScroll = create("ScrollingFrame", {
    Size = UDim2.new(1, 0, 1, 0),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 2,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    ScrollingDirection = Enum.ScrollingDirection.X
}, serviceBar)

local services = {
    "Workspace",
    "StarterGui",
    "ReplicatedStorage",
    "ServerStorage",
    "ServerScriptService",
    "StarterPack",
    "Lighting",
    "SoundService"
}

local currentService = "Workspace"
local serviceButtons = {}

for i, serviceName in ipairs(services) do
    local btn = create("TextButton", {
        Position = UDim2.new(0, (i - 1) * 112, 0, 0),
        Size = UDim2.new(0, 106, 0, 27),
        BackgroundColor3 = serviceName == currentService
            and Color3.fromRGB(0, 130, 160)
            or Color3.fromRGB(30, 40, 50),
        Text = serviceName,
        TextColor3 = Color3.fromRGB(230, 240, 245),
        TextSize = 10,
        Font = Enum.Font.Gotham,
        BorderSizePixel = 0
    }, serviceScroll)

    corner(btn, 5)
    serviceButtons[serviceName] = btn

    btn.MouseButton1Click:Connect(function()
        currentService = serviceName

        for name, button in pairs(serviceButtons) do
            button.BackgroundColor3 =
                name == currentService
                and Color3.fromRGB(0, 130, 160)
                or Color3.fromRGB(30, 40, 50)
        end

        -- Refresh object list
        task.defer(function()
            refreshObjects()
        end)
    end)
end

serviceScroll.CanvasSize = UDim2.new(0, #services * 112, 0, 0)

-- Object list
local objectList = create("ScrollingFrame", {
    Position = UDim2.new(0, 8, 0, 77),
    Size = UDim2.new(1, -16, 1, -85),
    BackgroundColor3 = Color3.fromRGB(7, 12, 18),
    BorderSizePixel = 0,
    ScrollBarThickness = 4,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y
}, explorer)
corner(objectList, 6)

local listLayout = create("UIListLayout", {
    Padding = UDim.new(0, 4),
    SortOrder = Enum.SortOrder.LayoutOrder
}, objectList)

create("UIPadding", {
    PaddingTop = UDim.new(0, 5),
    PaddingBottom = UDim.new(0, 5),
    PaddingLeft = UDim.new(0, 5),
    PaddingRight = UDim.new(0, 5)
}, objectList)

local function getService(name)
    local ok, result = pcall(function()
        return game:GetService(name)
    end)

    if ok then
        return result
    end

    return nil
end

local function clearObjectRows()
    for _, child in ipairs(objectList:GetChildren()) do
        if child:IsA("Frame") then
            child:Destroy()
        end
    end
end

function refreshObjects()
    clearObjectRows()

    local root = getService(currentService)
    if not root then
        notify("Service tidak ditemukan")
        return
    end

    local descendants = root:GetDescendants()
    local count = 0

    for _, item in ipairs(descendants) do
        count = count + 1

        local row = create("Frame", {
            Size = UDim2.new(1, -4, 0, 34),
            BackgroundColor3 = Color3.fromRGB(22, 32, 42),
            BorderSizePixel = 0,
            LayoutOrder = count
        }, objectList)

        corner(row, 5)

        local objectName = create("TextLabel", {
            Position = UDim2.new(0, 8, 0, 0),
            Size = UDim2.new(1, -85, 1, 0),
            BackgroundTransparency = 1,
            Text = item.Name .. "  ·  " .. item.ClassName,
            TextColor3 = Color3.fromRGB(220, 235, 240),
            TextSize = 10,
            Font = Enum.Font.Gotham,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd
        }, row)

        local deleteButton = create("TextButton", {
            Position = UDim2.new(1, -65, 0, 4),
            Size = UDim2.new(0, 59, 1, -8),
            BackgroundColor3 = Color3.fromRGB(125, 45, 50),
            Text = "HAPUS",
            TextColor3 = Color3.new(1, 1, 1),
            TextSize = 9,
            Font = Enum.Font.GothamBold,
            BorderSizePixel = 0
        }, row)

        corner(deleteButton, 4)

        deleteButton.MouseButton1Click:Connect(function()
            if item and item.Parent then
                local name = item.Name
                local ok = pcall(function()
                    item:Destroy()
                end)

                if ok then
                    notify("Dihapus: " .. name)
                else
                    notify("Objek gagal dihapus")
                end

                refreshObjects()
            end
        end)
    end

    notify(count .. " objek ditemukan di " .. currentService)
end

refreshButton.MouseButton1Click:Connect(refreshObjects)

closeExplorer.MouseButton1Click:Connect(function()
    explorer.Visible = false
end)

objectButton.MouseButton1Click:Connect(function()
    explorer.Visible = not explorer.Visible

    if explorer.Visible then
        refreshObjects()
    end
end)

-- Object creation helpers
local function makePart(parent, name, size, position, color)
    local part = Instance.new("Part")
    part.Name = name
    part.Size = size
    part.Position = position
    part.Anchored = true
    part.Color = color or Color3.fromRGB(0, 170, 210)
    part.TopSurface = Enum.SurfaceType.Smooth
    part.BottomSurface = Enum.SurfaceType.Smooth
    part.Parent = parent
    return part
end

local function createStudio()
    local old = Workspace:FindFirstChild("UGC_Creation_Studio")
    if old then
        old:Destroy()
    end

    local model = Instance.new("Model")
    model.Name = "UGC_Creation_Studio"
    model.Parent = Workspace

    makePart(
        model,
        "StudioFloor",
        Vector3.new(32, 1, 32),
        Vector3.new(0, 0, 0),
        Color3.fromRGB(35, 40, 55)
    )

    makePart(
        model,
        "DisplayPlatform",
        Vector3.new(8, 1, 8),
        Vector3.new(0, 1, 0),
        Color3.fromRGB(0, 150, 190)
    )

    makePart(
        model,
        "BackWall",
        Vector3.new(32, 12, 1),
        Vector3.new(0, 6, -16),
        Color3.fromRGB(20, 25, 38)
    )

    notify("Studio berhasil dibuat")
end

local function createDummy()
    local old = Workspace:FindFirstChild("UGC_Dummy")
    if old then
        old:Destroy()
    end

    local model = Instance.new("Model")
    model.Name = "UGC_Dummy"
    model.Parent = Workspace

    local root = makePart(
        model, "HumanoidRootPart",
        Vector3.new(2, 2, 1),
        Vector3.new(0, 4, 0),
        Color3.fromRGB(80, 80, 90)
    )

    local torso = makePart(
        model, "Torso",
        Vector3.new(2, 2, 1),
        Vector3.new(0, 4, 0),
        Color3.fromRGB(40, 150, 210)
    )

    local head = makePart(
        model, "Head",
        Vector3.new(2, 1, 1),
        Vector3.new(0, 5.5, 0),
        Color3.fromRGB(240, 195, 150)
    )

    local leftArm = makePart(
        model, "Left Arm",
        Vector3.new(1, 2, 1),
        Vector3.new(-1.5, 4, 0),
        Color3.fromRGB(40, 150, 210)
    )

    local rightArm = makePart(
        model, "Right Arm",
        Vector3.new(1, 2, 1),
        Vector3.new(1.5, 4, 0),
        Color3.fromRGB(40, 150, 210)
    )

    local leftLeg = makePart(
        model, "Left Leg",
        Vector3.new(1, 2, 1),
        Vector3.new(-0.5, 2, 0),
        Color3.fromRGB(35, 45, 70)
    )

    local rightLeg = makePart(
        model, "Right Leg",
        Vector3.new(1, 2, 1),
        Vector3.new(0.5, 2, 0),
        Color3.fromRGB(35, 45, 70)
    )

    local humanoid = Instance.new("Humanoid")
    humanoid.Name = "Humanoid"
    humanoid.Parent = model

    local function joint(name, part0, part1, c0, c1)
        local motor = Instance.new("Motor6D")
        motor.Name = name
        motor.Part0 = part0
        motor.Part1 = part1
        motor.C0 = c0
        motor.C1 = c1
        motor.Parent = part0
    end

    joint("RootJoint", root, torso, CFrame.new(), CFrame.new())
    joint("Neck", torso, head, CFrame.new(0, 1, 0), CFrame.new(0, -0.5, 0))
    joint("Left Shoulder", torso, leftArm, CFrame.new(-1, 0.5, 0), CFrame.new(0.5, 0.5, 0))
    joint("Right Shoulder", torso, rightArm, CFrame.new(1, 0.5, 0), CFrame.new(-0.5, 0.5, 0))
    joint("Left Hip", torso, leftLeg, CFrame.new(-0.5, -1, 0), CFrame.new(0, 1, 0))
    joint("Right Hip", torso, rightLeg, CFrame.new(0.5, -1, 0), CFrame.new(0, 1, 0))

    model.PrimaryPart = root
    notify("Dummy R6 berhasil dibuat")
end

local function createSimplePart()
    local count = 1

    for _, item in ipairs(Workspace:GetChildren()) do
        if item.Name:match("^UGC_Part_") then
            count = count + 1
        end
    end

    makePart(
        Workspace,
        "UGC_Part_" .. count,
        Vector3.new(4, 1, 4),
        Vector3.new(0, 2, count * 5),
        Color3.fromRGB(0, 170, 210)
    )

    notify("Part berhasil ditambahkan")
end

local function deleteStudio()
    local studio = Workspace:FindFirstChild("UGC_Creation_Studio")

    if studio then
        studio:Destroy()
        notify("Studio dihapus")
    else
        notify("Studio tidak ditemukan")
    end
end

-- Local command engine
local function runCommand(raw)
    local command = string.lower(raw or "")
    command = command:gsub("^%s+", ""):gsub("%s+$", "")

    if command == "" then
        notify("Tulis perintah terlebih dahulu")
        return
    end

    if command == "help" or command == "bantuan" then
        notify("Perintah: buat studio, buat dummy, buat part, hapus studio")
        return
    end

    if command == "buat studio" then
        createStudio()
        return
    end

    if command == "buat dummy" then
        createDummy()
        return
    end

    if command == "buat part" then
        createSimplePart()
        return
    end

    if command == "hapus studio" then
        deleteStudio()
        return
    end

    notify("Perintah belum dikenal. Ketik: help")
end

sendButton.MouseButton1Click:Connect(function()
    local command = input.Text
    input.Text = ""
    runCommand(command)
end)

-- Toolbar open / close
openButton.Click:Connect(function()
    gui.Enabled = not gui.Enabled
end)

notify("UGC Assistant V3 siap")
