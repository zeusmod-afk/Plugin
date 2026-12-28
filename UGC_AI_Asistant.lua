-- UGC AI ASSISTANT V5
-- FULLSCREEN AI BUILDER + REAL 3D OBJECT CREATION

local CoreGui = game:GetService("CoreGui")
local Workspace = game:GetService("Workspace")
local HttpService = game:GetService("HttpService")

local API_URL = "http://127.0.0.1:8765/ask"

pcall(function()
    local old = CoreGui:FindFirstChild("UGCAssistantV5")
    if old then old:Destroy() end
end)

local toolbar = plugin:CreateToolbar("UGC Assistant")
local openButton = toolbar:CreateButton(
    "OpenUGCAssistant",
    "Buka UGC AI Builder",
    ""
)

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

local function outline(parent)
    create("UIStroke", {
        Color = Color3.fromRGB(0, 190, 220),
        Thickness = 1,
        Transparency = 0.2
    }, parent)
end

-- ROOT
local gui = create("ScreenGui", {
    Name = "UGCAssistantV5",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    DisplayOrder = 999
}, CoreGui)

-- MAIN PANEL
local panel = create("Frame", {
    Name = "MainPanel",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.new(0.5, 0, 0.48, 0),
    Size = UDim2.new(0.96, 0, 0.88, 0),
    BackgroundColor3 = Color3.fromRGB(8, 14, 22),
    BorderSizePixel = 0
}, gui)

corner(panel, 12)
outline(panel)

-- HEADER
local header = create("Frame", {
    Position = UDim2.new(0, 0, 0, 0),
    Size = UDim2.new(1, 0, 0, 48),
    BackgroundColor3 = Color3.fromRGB(13, 30, 42),
    BorderSizePixel = 0
}, panel)
corner(header, 12)

create("TextLabel", {
    Position = UDim2.new(0, 14, 0, 0),
    Size = UDim2.new(0.7, 0, 1, 0),
    BackgroundTransparency = 1,
    Text = "UGC AI BUILDER  /  V5",
    TextColor3 = Color3.fromRGB(100, 225, 240),
    TextSize = 15,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left
}, header)

local status = create("TextLabel", {
    Position = UDim2.new(0, 14, 0, 48),
    Size = UDim2.new(1, -28, 0, 24),
    BackgroundTransparency = 1,
    Text = "ENRAI AI READY",
    TextColor3 = Color3.fromRGB(120, 210, 220),
    TextSize = 11,
    Font = Enum.Font.Gotham,
    TextXAlignment = Enum.TextXAlignment.Left
}, panel)

local closeButton = create("TextButton", {
    Position = UDim2.new(1, -40, 0, 7),
    Size = UDim2.new(0, 30, 0, 30),
    BackgroundColor3 = Color3.fromRGB(110, 42, 48),
    Text = "×",
    TextColor3 = Color3.new(1, 1, 1),
    TextSize = 20,
    Font = Enum.Font.GothamBold,
    BorderSizePixel = 0
}, header)
corner(closeButton, 6)

-- CHAT HISTORY
local chat = create("ScrollingFrame", {
    Name = "ChatHistory",
    Position = UDim2.new(0, 10, 0, 78),
    Size = UDim2.new(1, -20, 1, -160),
    BackgroundColor3 = Color3.fromRGB(5, 10, 16),
    BorderSizePixel = 0,
    ScrollBarThickness = 4,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y
}, panel)
corner(chat, 8)

local chatLayout = create("UIListLayout", {
    Padding = UDim.new(0, 8),
    SortOrder = Enum.SortOrder.LayoutOrder
}, chat)

create("UIPadding", {
    PaddingTop = UDim.new(0, 9),
    PaddingBottom = UDim.new(0, 9),
    PaddingLeft = UDim.new(0, 8),
    PaddingRight = UDim.new(0, 8)
}, chat)

local messageOrder = 0

local function addMessage(sender, message, isAI)
    messageOrder = messageOrder + 1

    local bubble = create("Frame", {
        Size = UDim2.new(1, -4, 0, 45),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = isAI
            and Color3.fromRGB(13, 55, 64)
            or Color3.fromRGB(27, 39, 53),
        BorderSizePixel = 0,
        LayoutOrder = messageOrder
    }, chat)

    corner(bubble, 8)

    create("UIPadding", {
        PaddingTop = UDim.new(0, 8),
        PaddingBottom = UDim.new(0, 8),
        PaddingLeft = UDim.new(0, 10),
        PaddingRight = UDim.new(0, 10)
    }, bubble)

    create("TextLabel", {
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        Text = sender .. "\n" .. tostring(message),
        TextColor3 = Color3.fromRGB(230, 240, 245),
        TextSize = 13,
        Font = Enum.Font.Gotham,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top
    }, bubble)

    task.defer(function()
        chat.CanvasPosition = Vector2.new(
            0,
            math.max(0, chat.AbsoluteCanvasSize.Y)
        )
    end)
end

-- INPUT AREA
local inputArea = create("Frame", {
    Position = UDim2.new(0, 10, 1, -72),
    Size = UDim2.new(1, -20, 0, 60),
    BackgroundColor3 = Color3.fromRGB(0, 105, 140),
    BorderSizePixel = 0
}, panel)

corner(inputArea, 8)

create("UIGradient", {
    Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 85, 120)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 155, 185))
    })
}, inputArea)

local input = create("TextBox", {
    Position = UDim2.new(0, 12, 0, 6),
    Size = UDim2.new(1, -130, 1, -12),
    BackgroundTransparency = 1,
    Text = "",
    PlaceholderText = "Perintahkan AI membangun sesuatu...",
    PlaceholderColor3 = Color3.fromRGB(200, 230, 235),
    TextColor3 = Color3.new(1, 1, 1),
    TextSize = 14,
    Font = Enum.Font.Gotham,
    TextXAlignment = Enum.TextXAlignment.Left,
    ClearTextOnFocus = false
}, inputArea)

local sendButton = create("TextButton", {
    Position = UDim2.new(1, -61, 0, 7),
    Size = UDim2.new(0, 54, 1, -14),
    BackgroundColor3 = Color3.fromRGB(0, 55, 75),
    Text = "ENTER",
    TextColor3 = Color3.new(1, 1, 1),
    TextSize = 11,
    Font = Enum.Font.GothamBold,
    BorderSizePixel = 0
}, inputArea)
corner(sendButton, 6)

local objButton = create("TextButton", {
    Position = UDim2.new(1, -105, 1, -31),
    Size = UDim2.new(0, 39, 0, 22),
    BackgroundColor3 = Color3.fromRGB(0, 65, 85),
    Text = "OBJ",
    TextColor3 = Color3.new(1, 1, 1),
    TextSize = 10,
    Font = Enum.Font.GothamBold,
    BorderSizePixel = 0
}, inputArea)
corner(objButton, 5)

-- OBJECT PANEL
local objectPanel = create("Frame", {
    Position = UDim2.new(0.03, 0, 0.13, 0),
    Size = UDim2.new(0.94, 0, 0.72, 0),
    BackgroundColor3 = Color3.fromRGB(10, 18, 27),
    BorderSizePixel = 0,
    Visible = false,
    ZIndex = 5
}, panel)

corner(objectPanel, 9)
outline(objectPanel)

create("TextLabel", {
    Position = UDim2.new(0, 10, 0, 5),
    Size = UDim2.new(1, -50, 0, 28),
    BackgroundTransparency = 1,
    Text = "PROJECT OBJECTS",
    TextColor3 = Color3.fromRGB(100, 220, 240),
    TextSize = 13,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 6
}, objectPanel)

local objectClose = create("TextButton", {
    Position = UDim2.new(1, -35, 0, 5),
    Size = UDim2.new(0, 27, 0, 25),
    BackgroundColor3 = Color3.fromRGB(100, 40, 45),
    Text = "×",
    TextColor3 = Color3.new(1, 1, 1),
    TextSize = 17,
    ZIndex = 6
}, objectPanel)
corner(objectClose, 5)

local objectList = create("ScrollingFrame", {
    Position = UDim2.new(0, 8, 0, 36),
    Size = UDim2.new(1, -16, 1, -44),
    BackgroundColor3 = Color3.fromRGB(5, 10, 16),
    BorderSizePixel = 0,
    ScrollBarThickness = 3,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    ZIndex = 6
}, objectPanel)
corner(objectList, 6)

local objectLayout = create("UIListLayout", {
    Padding = UDim.new(0, 4),
    SortOrder = Enum.SortOrder.LayoutOrder
}, objectList)

create("UIPadding", {
    PaddingTop = UDim.new(0, 5),
    PaddingLeft = UDim.new(0, 5),
    PaddingRight = UDim.new(0, 5),
    PaddingBottom = UDim.new(0, 5)
}, objectList)

local function refreshObjects()
    for _, child in ipairs(objectList:GetChildren()) do
        if child:IsA("Frame") then
            child:Destroy()
        end
    end

    local count = 0

    for _, item in ipairs(Workspace:GetDescendants()) do
        count = count + 1

        if count > 250 then
            break
        end

        local row = create("Frame", {
            Size = UDim2.new(1, -4, 0, 34),
            BackgroundColor3 = Color3.fromRGB(23, 34, 45),
            BorderSizePixel = 0,
            LayoutOrder = count,
            ZIndex = 7
        }, objectList)
        corner(row, 5)

        create("TextLabel", {
            Position = UDim2.new(0, 7, 0, 0),
            Size = UDim2.new(1, -76, 1, 0),
            BackgroundTransparency = 1,
            Text = item.Name .. " · " .. item.ClassName,
            TextColor3 = Color3.fromRGB(225, 240, 245),
            TextSize = 10,
            Font = Enum.Font.Gotham,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 8
        }, row)

        local delete = create("TextButton", {
            Position = UDim2.new(1, -63, 0, 4),
            Size = UDim2.new(0, 58, 1, -8),
            BackgroundColor3 = Color3.fromRGB(120, 45, 50),
            Text = "HAPUS",
            TextColor3 = Color3.new(1, 1, 1),
            TextSize = 9,
            Font = Enum.Font.GothamBold,
            BorderSizePixel = 0,
            ZIndex = 8
        }, row)
        corner(delete, 4)

        delete.MouseButton1Click:Connect(function()
            if item and item.Parent then
                local name = item.Name
                pcall(function()
                    item:Destroy()
                end)

                status.Text = "Dihapus: " .. name
                refreshObjects()
            end
        end)
    end

    status.Text = count .. " objek ditampilkan"
end

objButton.MouseButton1Click:Connect(function()
    objectPanel.Visible = not objectPanel.Visible
    if objectPanel.Visible then
        refreshObjects()
    end
end)

objectClose.MouseButton1Click:Connect(function()
    objectPanel.Visible = false
end)

-- SEND PROJECT CONTEXT
local function getObjects()
    local objects = {}

    for _, item in ipairs(Workspace:GetDescendants()) do
        if #objects >= 160 then
            break
        end

        local path = {}
        local current = item

        while current and current ~= Workspace do
            table.insert(path, 1, current.Name)
            current = current.Parent
        end

        table.insert(objects, {
            name = item.Name,
            class = item.ClassName,
            service = "Workspace",
            path = table.concat(path, "/")
        })
    end

    return objects
end

-- BUILD ENGINE
local function createBuild(actions)
    if type(actions) ~= "table" then
        return 0
    end

    local groups = {}
    local created = 0

    for _, action in ipairs(actions) do
        if created >= 80 then
            break
        end

        if type(action) == "table"
            and action.type == "create_part" then

            local size = action.size or {4, 1, 4}
            local position = action.position or {0, 2, 0}
            local color = action.color or {0, 170, 210}

            local function safeNumber(value, fallback, low, high)
                local number = tonumber(value) or fallback
                return math.max(low, math.min(high, number))
            end

            local sx = safeNumber(size[1], 4, 0.5, 100)
            local sy = safeNumber(size[2], 1, 0.5, 100)
            local sz = safeNumber(size[3], 4, 0.5, 100)

            local px = safeNumber(position[1], 0, -500, 500)
            local py = safeNumber(position[2], 2, -500, 500)
            local pz = safeNumber(position[3], 0, -500, 500)

            local r = safeNumber(color[1], 0, 0, 255)
            local g = safeNumber(color[2], 170, 0, 255)
            local b = safeNumber(color[3], 210, 0, 255)

            local groupName = tostring(action.group or "UGC_Build")
            local model = groups[groupName]

            if not model then
                model = Workspace:FindFirstChild(groupName)

                if not model or not model:IsA("Model") then
                    model = Instance.new("Model")
                    model.Name = groupName
                    model.Parent = Workspace
                end

                groups[groupName] = model
            end

            local part = Instance.new("Part")
            part.Name = tostring(action.name or "UGC_Object"):sub(1, 48)
            part.Size = Vector3.new(sx, sy, sz)
            part.Position = Vector3.new(px, py, pz)
            part.Anchored = true
            part.Color = Color3.fromRGB(r, g, b)
            part.TopSurface = Enum.SurfaceType.Smooth
            part.BottomSurface = Enum.SurfaceType.Smooth

            local shape = action.shape or "Block"

            if shape == "Ball" then
                part.Shape = Enum.PartType.Ball
            elseif shape == "Cylinder" then
                part.Shape = Enum.PartType.Cylinder
            else
                part.Shape = Enum.PartType.Block
            end

            part.Parent = model
            created = created + 1
        end
    end

    return created
end

-- AI REQUEST
local busy = false

local function sendMessage()
    if busy then
        status.Text = "AI masih memproses..."
        return
    end

    local prompt = input.Text:gsub("^%s+", ""):gsub("%s+$", "")

    if prompt == "" then
        status.Text = "Tulis perintah terlebih dahulu"
        return
    end

    input.Text = ""
    objectPanel.Visible = false

    addMessage("KAMU", prompt, false)

    busy = true
    sendButton.Text = "..."

    status.Text = "Mengirim ke Enrai AI..."

    task.spawn(function()
        local requestBody

        local encodeOK, encoded = pcall(function()
            return HttpService:JSONEncode({
                prompt = prompt,
                objects = getObjects()
            })
        end)

        if not encodeOK then
            busy = false
            sendButton.Text = "ENTER"
            status.Text = "Gagal menyiapkan data"
            addMessage("SYSTEM", tostring(encoded), true)
            return
        end

        requestBody = encoded

        local success, response = pcall(function()
            return HttpService:RequestAsync({
                Url = API_URL,
                Method = "POST",
                Headers = {
                    ["Content-Type"] = "application/json"
                },
                Body = requestBody
            })
        end)

        busy = false
        sendButton.Text = "ENTER"

        if not success then
            status.Text = "Koneksi gagal"
            addMessage(
                "SYSTEM",
                "Request gagal:\n" .. tostring(response) ..
                "\n\nPastikan server Termux berjalan dan Rustudio mengizinkan HTTP.",
                true
            )
            return
        end

        if not response.Success then
            status.Text = "HTTP " .. tostring(response.StatusCode)
            addMessage("SYSTEM", tostring(response.Body), true)
            return
        end

        local decodeOK, data = pcall(function()
            return HttpService:JSONDecode(response.Body)
        end)

        if not decodeOK or type(data) ~= "table" then
            status.Text = "Balasan server tidak valid"
            addMessage("SYSTEM", tostring(response.Body), true)
            return
        end

        if not data.ok then
            status.Text = "AI error"
            addMessage(
                "SYSTEM",
                tostring(data.error or "Kesalahan AI") ..
                "\n" .. tostring(data.detail or ""),
                true
            )
            return
        end

        addMessage(
            "ENRAI AI",
            tostring(data.reply or "AI tidak memberikan jawaban."),
            true
        )

        local actionCount = createBuild(data.actions or {})

        if actionCount > 0 then
            status.Text = actionCount .. " objek berhasil dibuat!"
            addMessage(
                "BUILDER",
                "Berhasil membuat " .. actionCount ..
                " objek 3D di Workspace.",
                true
            )
        else
            status.Text = "AI selesai menjawab"
        end
    end)
end

-- BUTTON + KEYBOARD ENTER
sendButton.MouseButton1Click:Connect(sendMessage)

input.FocusLost:Connect(function(enterPressed)
    if enterPressed then
        sendMessage()
    end
end)

closeButton.MouseButton1Click:Connect(function()
    panel.Visible = false
end)

openButton.Click:Connect(function()
    panel.Visible = not panel.Visible
end)

-- WELCOME
addMessage(
    "ENRAI AI BUILDER",
    "V5 siap. Aku bisa merancang dan membuat objek 3D di Workspace. " ..
    "Coba perintahkan aku membuat studio editor untuk 11 pemain.",
    true
)

status.Text = "ENRAI AI BUILDER V5 READY"
