-- UGC AI ASSISTANT V4
-- Enrai AI + Mobile Command Bar + Object Explorer

local CoreGui = game:GetService("CoreGui")
local Workspace = game:GetService("Workspace")
local HttpService = game:GetService("HttpService")

local API_URL = "http://127.0.0.1:8765/ask"

-- CLEANUP
pcall(function()
    local old = CoreGui:FindFirstChild("UGCAssistantV4")
    if old then old:Destroy() end
end)

-- TOOLBAR
local toolbar = plugin:CreateToolbar("UGC Assistant")
local openButton = toolbar:CreateButton(
    "OpenUGCAssistant",
    "Buka UGC AI Assistant",
    ""
)

-- UI HELPERS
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
        CornerRadius = UDim.new(0, radius or 8)
    }, parent)
end

local function stroke(parent, color)
    create("UIStroke", {
        Color = color or Color3.fromRGB(0, 190, 220),
        Thickness = 1,
        Transparency = 0.25
    }, parent)
end

-- MAIN GUI
local gui = create("ScreenGui", {
    Name = "UGCAssistantV4",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    DisplayOrder = 999
}, CoreGui)

-- COMMAND BAR
local bar = create("Frame", {
    Name = "CommandBar",
    AnchorPoint = Vector2.new(0.5, 1),
    Position = UDim2.new(0.5, 0, 1, -25),
    Size = UDim2.new(0.94, 0, 0, 54),
    BackgroundColor3 = Color3.fromRGB(0, 120, 155),
    BorderSizePixel = 0
}, gui)
corner(bar, 7)

create("UIGradient", {
    Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 85, 120)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(0, 155, 185)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 85, 120))
    })
}, bar)

local input = create("TextBox", {
    Name = "CommandInput",
    Position = UDim2.new(0, 10, 0, 5),
    Size = UDim2.new(1, -116, 1, -10),
    BackgroundTransparency = 1,
    Text = "",
    PlaceholderText = "Tanya atau perintahkan AI...",
    PlaceholderColor3 = Color3.fromRGB(205, 230, 235),
    TextColor3 = Color3.new(1, 1, 1),
    TextSize = 15,
    Font = Enum.Font.Gotham,
    TextXAlignment = Enum.TextXAlignment.Left,
    ClearTextOnFocus = false
}, bar)

local objButton = create("TextButton", {
    Position = UDim2.new(1, -101, 0, 7),
    Size = UDim2.new(0, 44, 1, -14),
    BackgroundColor3 = Color3.fromRGB(0, 60, 85),
    Text = "OBJ",
    TextColor3 = Color3.new(1, 1, 1),
    TextSize = 12,
    Font = Enum.Font.GothamBold,
    BorderSizePixel = 0
}, bar)
corner(objButton, 6)

local sendButton = create("TextButton", {
    Position = UDim2.new(1, -52, 0, 7),
    Size = UDim2.new(0, 45, 1, -14),
    BackgroundColor3 = Color3.fromRGB(0, 60, 85),
    Text = "ENTER",
    TextColor3 = Color3.new(1, 1, 1),
    TextSize = 10,
    Font = Enum.Font.GothamBold,
    BorderSizePixel = 0
}, bar)
corner(sendButton, 6)

-- STATUS
local status = create("TextLabel", {
    AnchorPoint = Vector2.new(0.5, 1),
    Position = UDim2.new(0.5, 0, 1, -82),
    Size = UDim2.new(0.94, 0, 0, 20),
    BackgroundTransparency = 1,
    Text = "UGC AI V4 siap",
    TextColor3 = Color3.fromRGB(130, 220, 230),
    TextSize = 11,
    Font = Enum.Font.Gotham
}, gui)

local function notify(message)
    status.Text = tostring(message)
end

-- CHAT PANEL
local chat = create("Frame", {
    Name = "ChatPanel",
    AnchorPoint = Vector2.new(0.5, 1),
    Position = UDim2.new(0.5, 0, 1, -110),
    Size = UDim2.new(0.94, 0, 0.43, 0),
    BackgroundColor3 = Color3.fromRGB(12, 19, 28),
    BorderSizePixel = 0,
    Visible = true
}, gui)
corner(chat, 10)
stroke(chat)

local chatTitle = create("TextLabel", {
    Position = UDim2.new(0, 12, 0, 5),
    Size = UDim2.new(1, -50, 0, 28),
    BackgroundTransparency = 1,
    Text = "UGC AI  /  ENRAI",
    TextColor3 = Color3.fromRGB(100, 220, 240),
    TextSize = 13,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left
}, chat)

local closeChat = create("TextButton", {
    Position = UDim2.new(1, -35, 0, 5),
    Size = UDim2.new(0, 27, 0, 25),
    BackgroundColor3 = Color3.fromRGB(100, 40, 45),
    Text = "×",
    TextColor3 = Color3.new(1, 1, 1),
    TextSize = 18,
    Font = Enum.Font.GothamBold,
    BorderSizePixel = 0
}, chat)
corner(closeChat, 5)

local messages = create("ScrollingFrame", {
    Position = UDim2.new(0, 8, 0, 36),
    Size = UDim2.new(1, -16, 1, -44),
    BackgroundColor3 = Color3.fromRGB(7, 12, 19),
    BorderSizePixel = 0,
    ScrollBarThickness = 3,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y
}, chat)
corner(messages, 6)

local messageLayout = create("UIListLayout", {
    Padding = UDim.new(0, 6),
    SortOrder = Enum.SortOrder.LayoutOrder
}, messages)

create("UIPadding", {
    PaddingTop = UDim.new(0, 7),
    PaddingBottom = UDim.new(0, 7),
    PaddingLeft = UDim.new(0, 7),
    PaddingRight = UDim.new(0, 7)
}, messages)

local messageCount = 0

local function addMessage(sender, text, isAI)
    messageCount = messageCount + 1

    local color = isAI
        and Color3.fromRGB(15, 55, 65)
        or Color3.fromRGB(30, 40, 55)

    local bubble = create("Frame", {
        Size = UDim2.new(1, -4, 0, 50),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = color,
        BorderSizePixel = 0,
        LayoutOrder = messageCount
    }, messages)
    corner(bubble, 7)

    local label = create("TextLabel", {
        Position = UDim2.new(0, 9, 0, 5),
        Size = UDim2.new(1, -18, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        Text = sender .. "\n" .. tostring(text),
        TextColor3 = Color3.fromRGB(225, 240, 245),
        TextSize = 12,
        Font = Enum.Font.Gotham,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top
    }, bubble)

    create("UIPadding", {
        PaddingBottom = UDim.new(0, 7)
    }, bubble)

    task.defer(function()
        messages.CanvasPosition = Vector2.new(
            0,
            math.max(0, messageLayout.AbsoluteContentSize.Y)
        )
    end)
end

closeChat.MouseButton1Click:Connect(function()
    chat.Visible = false
end)

-- OBJECT EXPLORER
local explorer = create("Frame", {
    Name = "ObjectExplorer",
    AnchorPoint = Vector2.new(0.5, 1),
    Position = UDim2.new(0.5, 0, 1, -110),
    Size = UDim2.new(0.94, 0, 0.55, 0),
    BackgroundColor3 = Color3.fromRGB(12, 18, 25),
    BorderSizePixel = 0,
    Visible = false
}, gui)
corner(explorer, 10)
stroke(explorer)

create("TextLabel", {
    Position = UDim2.new(0, 12, 0, 5),
    Size = UDim2.new(1, -80, 0, 28),
    BackgroundTransparency = 1,
    Text = "PROJECT OBJECTS",
    TextColor3 = Color3.fromRGB(100, 220, 240),
    TextSize = 13,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left
}, explorer)

local refreshButton = create("TextButton", {
    Position = UDim2.new(1, -65, 0, 6),
    Size = UDim2.new(0, 27, 0, 25),
    BackgroundColor3 = Color3.fromRGB(25, 65, 80),
    Text = "↻",
    TextColor3 = Color3.new(1, 1, 1),
    TextSize = 17,
    BorderSizePixel = 0
}, explorer)
corner(refreshButton, 5)

local closeExplorer = create("TextButton", {
    Position = UDim2.new(1, -33, 0, 6),
    Size = UDim2.new(0, 27, 0, 25),
    BackgroundColor3 = Color3.fromRGB(100, 40, 45),
    Text = "×",
    TextColor3 = Color3.new(1, 1, 1),
    TextSize = 17,
    BorderSizePixel = 0
}, explorer)
corner(closeExplorer, 5)

local serviceBar = create("ScrollingFrame", {
    Position = UDim2.new(0, 8, 0, 36),
    Size = UDim2.new(1, -16, 0, 30),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 2,
    ScrollingDirection = Enum.ScrollingDirection.X,
    CanvasSize = UDim2.new(0, 0, 0, 0)
}, explorer)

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

local objectList = create("ScrollingFrame", {
    Position = UDim2.new(0, 8, 0, 72),
    Size = UDim2.new(1, -16, 1, -80),
    BackgroundColor3 = Color3.fromRGB(7, 12, 18),
    BorderSizePixel = 0,
    ScrollBarThickness = 3,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y
}, explorer)
corner(objectList, 6)

local objectLayout = create("UIListLayout", {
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
    return ok and result or nil
end

local function clearObjectRows()
    for _, child in ipairs(objectList:GetChildren()) do
        if child:IsA("Frame") then
            child:Destroy()
        end
    end
end

local function refreshObjects()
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

        create("TextLabel", {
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

                notify(ok and ("Dihapus: " .. name) or "Gagal menghapus objek")
                refreshObjects()
            end
        end)
    end

    notify(count .. " objek ditemukan")
end

for i, serviceName in ipairs(services) do
    local btn = create("TextButton", {
        Position = UDim2.new(0, (i - 1) * 112, 0, 0),
        Size = UDim2.new(0, 106, 0, 27),
        BackgroundColor3 = Color3.fromRGB(30, 40, 50),
        Text = serviceName,
        TextColor3 = Color3.fromRGB(230, 240, 245),
        TextSize = 10,
        Font = Enum.Font.Gotham,
        BorderSizePixel = 0
    }, serviceBar)
    corner(btn, 5)

    serviceButtons[serviceName] = btn

    btn.MouseButton1Click:Connect(function()
        currentService = serviceName

        for name, button in pairs(serviceButtons) do
            button.BackgroundColor3 = name == currentService
                and Color3.fromRGB(0, 130, 160)
                or Color3.fromRGB(30, 40, 50)
        end

        refreshObjects()
    end)
end

serviceScroll = serviceBar
serviceBar.CanvasSize = UDim2.new(0, #services * 112, 0, 0)

refreshButton.MouseButton1Click:Connect(refreshObjects)

closeExplorer.MouseButton1Click:Connect(function()
    explorer.Visible = false
end)

objButton.MouseButton1Click:Connect(function()
    explorer.Visible = not explorer.Visible
    chat.Visible = false

    if explorer.Visible then
        refreshObjects()
    end
end)

-- PROJECT CONTEXT FOR AI
local function getProjectObjects()
    local result = {}
    local maxObjects = 160

    for _, serviceName in ipairs(services) do
        local root = getService(serviceName)

        if root then
            for _, item in ipairs(root:GetDescendants()) do
                if #result >= maxObjects then
                    table.insert(result, {
                        name = "Object list truncated",
                        service = serviceName,
                        class = "Info"
                    })
                    return result
                end

                local pathParts = {}
                local current = item

                while current and current ~= root do
                    table.insert(pathParts, 1, current.Name)
                    current = current.Parent
                end

                table.insert(result, {
                    name = item.Name,
                    class = item.ClassName,
                    service = serviceName,
                    path = table.concat(pathParts, "/")
                })
            end
        end
    end

    return result
end

-- LOCAL OBJECT HELPERS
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
    if old then old:Destroy() end

    local model = Instance.new("Model")
    model.Name = "UGC_Creation_Studio"
    model.Parent = Workspace

    makePart(model, "StudioFloor",
        Vector3.new(32, 1, 32),
        Vector3.new(0, 0, 0),
        Color3.fromRGB(35, 40, 55))

    makePart(model, "DisplayPlatform",
        Vector3.new(8, 1, 8),
        Vector3.new(0, 1, 0),
        Color3.fromRGB(0, 150, 190))

    makePart(model, "BackWall",
        Vector3.new(32, 12, 1),
        Vector3.new(0, 6, -16),
        Color3.fromRGB(20, 25, 38))

    notify("Studio berhasil dibuat")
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

    notify("Part berhasil dibuat")
end

local function createDummy()
    local old = Workspace:FindFirstChild("UGC_Dummy")
    if old then old:Destroy() end

    local model = Instance.new("Model")
    model.Name = "UGC_Dummy"
    model.Parent = Workspace

    local root = makePart(model, "HumanoidRootPart",
        Vector3.new(2, 2, 1), Vector3.new(0, 4, 0),
        Color3.fromRGB(80, 80, 90))

    local torso = makePart(model, "Torso",
        Vector3.new(2, 2, 1), Vector3.new(0, 4, 0),
        Color3.fromRGB(40, 150, 210))

    local head = makePart(model, "Head",
        Vector3.new(2, 1, 1), Vector3.new(0, 5.5, 0),
        Color3.fromRGB(240, 195, 150))

    local leftArm = makePart(model, "Left Arm",
        Vector3.new(1, 2, 1), Vector3.new(-1.5, 4, 0),
        Color3.fromRGB(40, 150, 210))

    local rightArm = makePart(model, "Right Arm",
        Vector3.new(1, 2, 1), Vector3.new(1.5, 4, 0),
        Color3.fromRGB(40, 150, 210))

    local leftLeg = makePart(model, "Left Leg",
        Vector3.new(1, 2, 1), Vector3.new(-0.5, 2, 0),
        Color3.fromRGB(35, 45, 70))

    local rightLeg = makePart(model, "Right Leg",
        Vector3.new(1, 2, 1), Vector3.new(0.5, 2, 0),
        Color3.fromRGB(35, 45, 70))

    local humanoid = Instance.new("Humanoid")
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
    joint("Neck", torso, head,
        CFrame.new(0, 1, 0), CFrame.new(0, -0.5, 0))
    joint("Left Shoulder", torso, leftArm,
        CFrame.new(-1, 0.5, 0), CFrame.new(0.5, 0.5, 0))
    joint("Right Shoulder", torso, rightArm,
        CFrame.new(1, 0.5, 0), CFrame.new(-0.5, 0.5, 0))
    joint("Left Hip", torso, leftLeg,
        CFrame.new(-0.5, -1, 0), CFrame.new(0, 1, 0))
    joint("Right Hip", torso, rightLeg,
        CFrame.new(0.5, -1, 0), CFrame.new(0, 1, 0))

    model.PrimaryPart = root
    notify("Dummy R6 berhasil dibuat")
end

local function runLocalCommand(raw)
    local command = string.lower(raw or "")
    command = command:gsub("^%s+", ""):gsub("%s+$", "")

    if command == "buat studio" then
        createStudio()
        return true
    elseif command == "buat dummy" then
        createDummy()
        return true
    elseif command == "buat part" then
        createSimplePart()
        return true
    elseif command == "hapus studio" then
        local studio = Workspace:FindFirstChild("UGC_Creation_Studio")

        if studio then
            studio:Destroy()
            notify("Studio dihapus")
        else
            notify("Studio tidak ditemukan")
        end

        return true
    end

    return false
end

-- ENRAI CONNECTION
local busy = false

local function askAI(prompt)
    if busy then
        notify("AI masih memproses...")
        return
    end

    busy = true
    sendButton.Text = "..."
    notify("Menghubungkan ke Enrai...")

    addMessage("KAMU", prompt, false)

    task.spawn(function()
        local objects = getProjectObjects()

        local requestData = {
            prompt = prompt,
            objects = objects
        }

        local encoded
        local encodeOK, encodeResult = pcall(function()
            return HttpService:JSONEncode(requestData)
        end)

        if not encodeOK then
            busy = false
            sendButton.Text = "ENTER"
            notify("Gagal membuat data project")
            addMessage("SYSTEM", tostring(encodeResult), true)
            return
        end

        encoded = encodeResult

        local success, response = pcall(function()
            return HttpService:RequestAsync({
                Url = API_URL,
                Method = "POST",
                Headers = {
                    ["Content-Type"] = "application/json"
                },
                Body = encoded
            })
        end)

        busy = false
        sendButton.Text = "ENTER"

        if not success then
            notify("Koneksi gagal")
            addMessage(
                "SYSTEM",
                "Tidak bisa menghubungi server Termux.\n\n" ..
                tostring(response) ..
                "\n\nPastikan server.py masih berjalan dan Rustudio mengizinkan HTTP.",
                true
            )
            return
        end

        if not response.Success then
            notify("Server mengembalikan error")
            addMessage(
                "SYSTEM",
                "HTTP " .. tostring(response.StatusCode) ..
                "\n" .. tostring(response.Body),
                true
            )
            return
        end

        local decodeOK, data = pcall(function()
            return HttpService:JSONDecode(response.Body)
        end)

        if not decodeOK or type(data) ~= "table" then
            notify("Balasan AI tidak valid")
            addMessage("SYSTEM", "Format balasan server tidak valid.", true)
            return
        end

        if data.ok and data.reply then
            notify("Enrai berhasil merespons")
            addMessage("ENRAI AI", data.reply, true)
        else
            notify("AI mengembalikan error")
            addMessage(
                "SYSTEM",
                tostring(data.error or data.message or "Unknown error"),
                true
            )
        end
    end)
end

-- SEND MESSAGE
local function sendMessage()
    local prompt = input.Text
    prompt = prompt:gsub("^%s+", ""):gsub("%s+$", "")

    if prompt == "" then
        notify("Tulis pesan terlebih dahulu")
        return
    end

    input.Text = ""

    -- Keep existing quick commands working
    if runLocalCommand(prompt) then
        addMessage("KAMU", prompt, false)
        addMessage("SYSTEM", "Perintah lokal berhasil dijalankan.", true)
        return
    end

    chat.Visible = true
    explorer.Visible = false

    askAI(prompt)
end

sendButton.MouseButton1Click:Connect(sendMessage)

-- TOOLBAR
openButton.Click:Connect(function()
    gui.Enabled = not gui.Enabled
end)

-- STARTUP
addMessage(
    "ENRAI AI",
    "Halo! Aku sudah terhubung ke panel UGC Assistant. " ..
    "Kamu bisa bertanya tentang project dan objek yang terdeteksi.",
    true
)

notify("UGC AI V4 siap")
