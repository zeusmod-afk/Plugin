-- UGC AI ASSISTANT V6
-- MINI FLOATING COMMAND BAR
-- Enrai AI + 3D Builder + Object Explorer

local CoreGui = game:GetService("CoreGui")
local Workspace = game:GetService("Workspace")
local HttpService = game:GetService("HttpService")

local API_URL = "http://127.0.0.1:8765/ask"

-- CLEANUP
pcall(function()
    local old = CoreGui:FindFirstChild("UGCAssistantV6")
    if old then old:Destroy() end
end)

-- TOOLBAR
local toolbar = plugin:CreateToolbar("UGC Assistant")
local openButton = toolbar:CreateButton(
    "OpenUGCAssistant",
    "Tampilkan Command Bar",
    ""
)

-- HELPERS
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

-- GUI
local gui = create("ScreenGui", {
    Name = "UGCAssistantV6",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    DisplayOrder = 999
}, CoreGui)

-- COMMAND BAR
local bar = create("Frame", {
    Name = "CommandBar",
    AnchorPoint = Vector2.new(0.5, 1),
    Position = UDim2.new(0.5, 0, 1, -18),
    Size = UDim2.new(0.72, 0, 0, 48),
    BackgroundColor3 = Color3.fromRGB(0, 105, 145),
    BorderSizePixel = 0
}, gui)

corner(bar, 8)

create("UIStroke", {
    Color = Color3.fromRGB(75, 205, 230),
    Thickness = 1,
    Transparency = 0.25
}, bar)

create("UIGradient", {
    Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 90, 130)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(15, 145, 180)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 95, 135))
    }),
    Rotation = 0
}, bar)

-- INPUT
local input = create("TextBox", {
    Name = "CommandInput",
    Position = UDim2.new(0, 12, 0, 5),
    Size = UDim2.new(1, -112, 1, -10),
    BackgroundTransparency = 1,
    Text = "",
    PlaceholderText = "tulis perintah di sini...",
    PlaceholderColor3 = Color3.fromRGB(205, 230, 240),
    TextColor3 = Color3.fromRGB(255, 255, 255),
    TextSize = 14,
    Font = Enum.Font.Gotham,
    TextXAlignment = Enum.TextXAlignment.Left,
    ClearTextOnFocus = false
}, bar)

-- OBJ BUTTON
local objButton = create("TextButton", {
    Name = "ObjectButton",
    Position = UDim2.new(1, -94, 0, 7),
    Size = UDim2.new(0, 38, 1, -14),
    BackgroundColor3 = Color3.fromRGB(0, 65, 90),
    Text = "OBJ",
    TextColor3 = Color3.new(1, 1, 1),
    TextSize = 10,
    Font = Enum.Font.GothamBold,
    BorderSizePixel = 0
}, bar)

corner(objButton, 5)

-- SEND BUTTON
local sendButton = create("TextButton", {
    Name = "SendButton",
    AnchorPoint = Vector2.new(1, 1),
    Position = UDim2.new(1, -4, 0, -7),
    Size = UDim2.new(0, 64, 0, 25),
    BackgroundColor3 = Color3.fromRGB(0, 55, 80),
    Text = "SEND",
    TextColor3 = Color3.new(1, 1, 1),
    TextSize = 11,
    Font = Enum.Font.GothamBold,
    BorderSizePixel = 0
}, bar)

corner(sendButton, 5)

-- SMALL STATUS NOTIFICATION
local status = create("TextLabel", {
    Name = "Status",
    AnchorPoint = Vector2.new(0.5, 1),
    Position = UDim2.new(0.5, 0, 1, -77),
    Size = UDim2.new(0.72, 0, 0, 24),
    BackgroundColor3 = Color3.fromRGB(8, 25, 35),
    BackgroundTransparency = 0.12,
    Text = "ENRAI AI READY",
    TextColor3 = Color3.fromRGB(140, 235, 240),
    TextSize = 11,
    Font = Enum.Font.Gotham,
    TextWrapped = true,
    Visible = true
}, gui)

corner(status, 6)

local busy = false
local statusToken = 0

local function notify(message)
    statusToken = statusToken + 1
    local thisToken = statusToken

    status.Text = tostring(message)
    status.Visible = true

    task.delay(5, function()
        if statusToken == thisToken and not busy then
            status.Text = "ENRAI AI READY"
        end
    end)
end

-- OBJECT EXPLORER
local explorer = create("Frame", {
    Name = "ObjectExplorer",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.new(0.5, 0, 0.46, 0),
    Size = UDim2.new(0.78, 0, 0.55, 0),
    BackgroundColor3 = Color3.fromRGB(9, 17, 26),
    BorderSizePixel = 0,
    Visible = false
}, gui)

corner(explorer, 9)

create("UIStroke", {
    Color = Color3.fromRGB(35, 175, 210),
    Thickness = 1
}, explorer)

local explorerTitle = create("TextLabel", {
    Position = UDim2.new(0, 10, 0, 5),
    Size = UDim2.new(1, -85, 0, 30),
    BackgroundTransparency = 1,
    Text = "PROJECT OBJECTS",
    TextColor3 = Color3.fromRGB(120, 225, 240),
    TextSize = 12,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left
}, explorer)

local refreshButton = create("TextButton", {
    Position = UDim2.new(1, -65, 0, 7),
    Size = UDim2.new(0, 25, 0, 25),
    BackgroundColor3 = Color3.fromRGB(25, 75, 95),
    Text = "↻",
    TextColor3 = Color3.new(1, 1, 1),
    TextSize = 16,
    BorderSizePixel = 0
}, explorer)

corner(refreshButton, 5)

local closeExplorer = create("TextButton", {
    Position = UDim2.new(1, -34, 0, 7),
    Size = UDim2.new(0, 25, 0, 25),
    BackgroundColor3 = Color3.fromRGB(110, 40, 45),
    Text = "×",
    TextColor3 = Color3.new(1, 1, 1),
    TextSize = 17,
    BorderSizePixel = 0
}, explorer)

corner(closeExplorer, 5)

local objectList = create("ScrollingFrame", {
    Position = UDim2.new(0, 8, 0, 40),
    Size = UDim2.new(1, -16, 1, -48),
    BackgroundColor3 = Color3.fromRGB(5, 11, 17),
    BorderSizePixel = 0,
    ScrollBarThickness = 3,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y
}, explorer)

corner(objectList, 6)

create("UIListLayout", {
    Padding = UDim.new(0, 4),
    SortOrder = Enum.SortOrder.LayoutOrder
}, objectList)

create("UIPadding", {
    PaddingTop = UDim.new(0, 5),
    PaddingBottom = UDim.new(0, 5),
    PaddingLeft = UDim.new(0, 5),
    PaddingRight = UDim.new(0, 5)
}, objectList)

local function clearObjectRows()
    for _, child in ipairs(objectList:GetChildren()) do
        if child:IsA("Frame") then
            child:Destroy()
        end
    end
end

local function refreshObjects()
    clearObjectRows()

    local descendants = Workspace:GetDescendants()
    local count = 0

    for _, item in ipairs(descendants) do
        count = count + 1

        if count > 250 then
            break
        end

        local row = create("Frame", {
            Size = UDim2.new(1, -4, 0, 32),
            BackgroundColor3 = Color3.fromRGB(24, 36, 48),
            BorderSizePixel = 0,
            LayoutOrder = count
        }, objectList)

        corner(row, 5)

        create("TextLabel", {
            Position = UDim2.new(0, 7, 0, 0),
            Size = UDim2.new(1, -70, 1, 0),
            BackgroundTransparency = 1,
            Text = item.Name .. " · " .. item.ClassName,
            TextColor3 = Color3.fromRGB(225, 240, 245),
            TextSize = 10,
            Font = Enum.Font.Gotham,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd
        }, row)

        local deleteButton = create("TextButton", {
            Position = UDim2.new(1, -60, 0, 4),
            Size = UDim2.new(0, 55, 1, -8),
            BackgroundColor3 = Color3.fromRGB(120, 45, 50),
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
                    notify("Gagal menghapus objek")
                end

                refreshObjects()
            end
        end)
    end

    notify(count .. " objek terdeteksi")
end

objButton.MouseButton1Click:Connect(function()
    explorer.Visible = not explorer.Visible

    if explorer.Visible then
        refreshObjects()
    end
end)

refreshButton.MouseButton1Click:Connect(refreshObjects)

closeExplorer.MouseButton1Click:Connect(function()
    explorer.Visible = false
end)

-- PROJECT CONTEXT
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
            path = table.concat(path, "/")
        })
    end

    return objects
end

-- SAFE 3D BUILDER
local function safeNumber(value, fallback, minimum, maximum)
    local number = tonumber(value) or fallback
    return math.max(minimum, math.min(maximum, number))
end

local function buildObjects(actions)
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

            local groupName = tostring(action.group or "UGC_Build"):sub(1, 48)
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

            part.Size = Vector3.new(
                safeNumber(size[1], 4, 0.5, 100),
                safeNumber(size[2], 1, 0.5, 100),
                safeNumber(size[3], 4, 0.5, 100)
            )

            part.Position = Vector3.new(
                safeNumber(position[1], 0, -500, 500),
                safeNumber(position[2], 2, -500, 500),
                safeNumber(position[3], 0, -500, 500)
            )

            part.Color = Color3.fromRGB(
                safeNumber(color[1], 0, 0, 255),
                safeNumber(color[2], 170, 0, 255),
                safeNumber(color[3], 210, 0, 255)
            )

            part.Anchored = true
            part.TopSurface = Enum.SurfaceType.Smooth
            part.BottomSurface = Enum.SurfaceType.Smooth

            local shape = action.shape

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

-- AI CONNECTION
local function sendMessage()
    if busy then
        notify("AI sedang memproses...")
        return
    end

    local prompt = input.Text
    prompt = prompt:gsub("^%s+", ""):gsub("%s+$", "")

    if prompt == "" then
        notify("Tulis perintah terlebih dahulu")
        return
    end

    busy = true
    sendButton.Text = "..."
    status.Text = "Menghubungi Enrai AI..."
    input.Text = ""

    task.spawn(function()
        local okEncode, body = pcall(function()
            return HttpService:JSONEncode({
                prompt = prompt,
                objects = getObjects()
            })
        end)

        if not okEncode then
            busy = false
            sendButton.Text = "SEND"
            notify("Gagal menyiapkan data")
            return
        end

        local success, response = pcall(function()
            return HttpService:RequestAsync({
                Url = API_URL,
                Method = "POST",
                Headers = {
                    ["Content-Type"] = "application/json"
                },
                Body = body
            })
        end)

        busy = false
        sendButton.Text = "SEND"

        if not success then
            notify("Koneksi gagal: " .. tostring(response))
            return
        end

        if not response.Success then
            notify("HTTP " .. tostring(response.StatusCode))
            return
        end

        local decoded, data = pcall(function()
            return HttpService:JSONDecode(response.Body)
        end)

        if not decoded or type(data) ~= "table" then
            notify("Respons AI tidak valid")
            return
        end

        if not data.ok then
            notify(tostring(data.error or "AI error"))
            return
        end

        local reply = tostring(data.reply or "AI selesai.")

        local actions = data.actions or {}
        local count = buildObjects(actions)

        if count > 0 then
            notify("AI: " .. count .. " objek berhasil dibuat")
        else
            notify("ENRAI: " .. reply)
        end
    end)
end

sendButton.MouseButton1Click:Connect(sendMessage)

-- ENTER KEY
input.FocusLost:Connect(function(enterPressed)
    if enterPressed then
        sendMessage()
    end
end)

-- TOOLBAR
openButton.Click:Connect(function()
    gui.Enabled = not gui.Enabled
end)

notify("ENRAI AI READY")
