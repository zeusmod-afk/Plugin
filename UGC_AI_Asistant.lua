
--[[
    UGC EDITOR V2
    LocalScript
    StarterPlayer > StarterPlayerScripts

    R15 Dummy + Object Editor
]]

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local CAS = game:GetService("ContextActionService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local camera = workspace.CurrentCamera

local active = true
local selected = nil
local currentTool = "Select"
local objects = Instance.new("Folder")
objects.Name = "UGC_Editor_Workspace"
objects.Parent = workspace

local oldCameraType = camera.CameraType
local oldCameraSubject = camera.CameraSubject
local oldCameraFov = camera.FieldOfView

local oldMovement = {}
local transparencyBackup = {}

-- CLEAN OLD GUI
local previous = playerGui:FindFirstChild("UGCEditorInterface")
if previous then previous:Destroy() end

-- LOCK PLAYER
local controls

pcall(function()
    local module = require(
        player.PlayerScripts:WaitForChild("PlayerModule")
    )
    controls = module:GetControls()
    controls:Disable()
end)

local function lockPlayer(character)
    local humanoid = character:WaitForChild("Humanoid")
    local root = character:WaitForChild("HumanoidRootPart")

    oldMovement = {
        humanoid = humanoid,
        root = root,
        WalkSpeed = humanoid.WalkSpeed,
        JumpPower = humanoid.JumpPower,
        JumpHeight = humanoid.JumpHeight,
        AutoRotate = humanoid.AutoRotate,
        Anchored = root.Anchored
    }

    humanoid.WalkSpeed = 0
    humanoid.JumpPower = 0
    humanoid.JumpHeight = 0
    humanoid.AutoRotate = false

    humanoid:SetStateEnabled(
        Enum.HumanoidStateType.Jumping, false
    )

    root.Anchored = true

    for _, part in ipairs(character:GetDescendants()) do
        if part:IsA("BasePart") then
            transparencyBackup[part] = part.LocalTransparencyModifier
            part.LocalTransparencyModifier = 1
        end
    end
end

if player.Character then
    lockPlayer(player.Character)
end

player.CharacterAdded:Connect(function(character)
    if active then
        task.wait(0.2)
        lockPlayer(character)
    end
end)

-- BLOCK MOVEMENT
CAS:BindActionAtPriority(
    "UGC_BlockMovement",
    function()
        return Enum.ContextActionResult.Sink
    end,
    false,
    9999,
    Enum.PlayerActions.CharacterForward,
    Enum.PlayerActions.CharacterBackward,
    Enum.PlayerActions.CharacterLeft,
    Enum.PlayerActions.CharacterRight,
    Enum.PlayerActions.CharacterJump
)

-- CREATE DEFAULT R15 DUMMY
local dummy
local dummyHumanoid

local function createDummy()
    local description = Instance.new("HumanoidDescription")

    local success, result = pcall(function()
        return Players:CreateHumanoidModelFromDescriptionAsync(
            description,
            Enum.HumanoidRigType.R15
        )
    end)

    description:Destroy()

    if not success then
        warn("[UGC] Dummy generation failed:", result)
        return false
    end

    dummy = result
    dummy.Name = "UGC_Dummy"
    dummy.Parent = objects

    dummyHumanoid = dummy:FindFirstChildOfClass("Humanoid")

    for _, item in ipairs(dummy:GetDescendants()) do
        if item:IsA("BasePart") then
            item.Anchored = true
            item.CanCollide = false
            item.CanTouch = false
        end
    end

    dummy:PivotTo(CFrame.new(0, 3, -8))

    if dummyHumanoid then
        dummyHumanoid.DisplayDistanceType =
            Enum.HumanoidDisplayDistanceType.None
    end

    return true
end

local generated, generationError = pcall(createDummy)

if not generated then
    warn("[UGC] Error:", generationError)
end

-- CAMERA
if dummyHumanoid then
    camera.CameraType = Enum.CameraType.Custom
    camera.CameraSubject = dummyHumanoid
end

-- GUI
local gui = Instance.new("ScreenGui")
gui.Name = "UGCEditorInterface"
gui.IgnoreGuiInset = true
gui.ResetOnSpawn = false
gui.DisplayOrder = 100
gui.Parent = playerGui

local function create(class, parent, properties)
    local instance = Instance.new(class)

    for key, value in pairs(properties) do
        instance[key] = value
    end

    instance.Parent = parent
    return instance
end

local function round(object, radius)
    create("UICorner", object, {
        CornerRadius = UDim.new(0, radius)
    })
end

local function outline(object, color)
    create("UIStroke", object, {
        Color = color,
        Thickness = 1,
        Transparency = 0.2
    })
end

local purple = Color3.fromRGB(133, 99, 255)
local background = Color3.fromRGB(17, 19, 30)
local buttonColor = Color3.fromRGB(37, 40, 57)
local white = Color3.fromRGB(245, 245, 255)

-- TOP BAR
local top = create("Frame", gui, {
    Size = UDim2.new(1, -20, 0, 54),
    Position = UDim2.new(0, 10, 0, 10),
    BackgroundColor3 = background,
    BorderSizePixel = 0
})
round(top, 12)
outline(top, purple)

create("TextLabel", top, {
    Size = UDim2.new(0.55, 0, 1, 0),
    Position = UDim2.new(0, 14, 0, 0),
    BackgroundTransparency = 1,
    Text = "UGC EDITOR  /  V2",
    TextColor3 = white,
    Font = Enum.Font.GothamBold,
    TextSize = 15,
    TextXAlignment = Enum.TextXAlignment.Left
})

local exit = create("TextButton", top, {
    Size = UDim2.new(0, 65, 0, 34),
    Position = UDim2.new(1, -76, 0.5, -17),
    BackgroundColor3 = Color3.fromRGB(190, 53, 68),
    Text = "EXIT",
    TextColor3 = white,
    Font = Enum.Font.GothamBold,
    TextSize = 13
})
round(exit, 8)

-- EDITOR PANEL
local panel = create("Frame", gui, {
    Size = UDim2.new(0, 155, 0.66, 0),
    Position = UDim2.new(0, 10, 0.18, 0),
    BackgroundColor3 = background,
    BorderSizePixel = 0
})
round(panel, 12)
outline(panel, Color3.fromRGB(70, 75, 105))

create("TextLabel", panel, {
    Size = UDim2.new(1, -16, 0, 35),
    Position = UDim2.new(0, 10, 0, 3),
    BackgroundTransparency = 1,
    Text = "EDITOR TOOLS",
    TextColor3 = purple,
    Font = Enum.Font.GothamBold,
    TextSize = 12,
    TextXAlignment = Enum.TextXAlignment.Left
})

local scroll = create("ScrollingFrame", panel, {
    Size = UDim2.new(1, -12, 1, -45),
    Position = UDim2.new(0, 6, 0, 40),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 3,
    CanvasSize = UDim2.new(0, 0, 0, 520)
})

create("UIListLayout", scroll, {
    Padding = UDim.new(0, 6),
    SortOrder = Enum.SortOrder.LayoutOrder
})

local function makeButton(name, callback)
    local button = create("TextButton", scroll, {
        Size = UDim2.new(1, -6, 0, 36),
        BackgroundColor3 = buttonColor,
        Text = name,
        TextColor3 = white,
        Font = Enum.Font.GothamMedium,
        TextSize = 12,
        AutoButtonColor = true
    })

    round(button, 7)

    button.MouseButton1Click:Connect(callback)

    return button
end

local function updateSelection()
    if selected and not selected:IsDescendantOf(objects) then
        selected = nil
    end

    local old = gui:FindFirstChild("SelectionHighlight")
    if old then old:Destroy() end

    if selected then
        local highlight = create("Highlight", gui, {
            Name = "SelectionHighlight",
            Adornee = selected,
            FillColor = purple,
            OutlineColor = Color3.new(1, 1, 1),
            FillTransparency = 0.72,
            OutlineTransparency = 0
        })
    end
end

local function selectTool(tool)
    currentTool = tool
    print("[UGC] Tool:", tool)
end

-- SELECTION
local function selectObject(part)
    if not part or not part:IsA("BasePart") then
        return
    end

    if not part:IsDescendantOf(objects) then
        return
    end

    selected = part
    updateSelection()

    print("[UGC] Selected:", part:GetFullName())
end

local function raycastSelection(position)
    local ray = camera:ViewportPointToRay(
        position.X,
        position.Y
    )

    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Include
    params.FilterDescendantsInstances = {objects}

    local result = workspace:Raycast(
        ray.Origin,
        ray.Direction * 1000,
        params
    )

    if result then
        selectObject(result.Instance)
    else
        selected = nil
        updateSelection()
    end
end

UIS.InputBegan:Connect(function(input, processed)
    if not active or processed then return end

    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then

        raycastSelection(input.Position)
    end
end)

-- CREATE OBJECT
local function createPart()
    local part = Instance.new("Part")
    part.Name = "UGC_Part"
    part.Size = Vector3.new(2, 2, 2)
    part.Material = Enum.Material.SmoothPlastic
    part.Color = purple
    part.Anchored = true
    part.CanCollide = false
    part.Parent = objects

    local pivot = dummy and dummy:GetPivot()
        or CFrame.new(0, 3, -8)

    part.CFrame = pivot * CFrame.new(0, 5, -3)

    selectObject(part)
end

-- TRANSFORM
local function move(x, y, z)
    if not selected then return end

    selected.CFrame = selected.CFrame *
        CFrame.new(x, y, z)
end

local function rotate(x, y, z)
    if not selected then return end

    selected.CFrame = selected.CFrame *
        CFrame.Angles(
            math.rad(x),
            math.rad(y),
            math.rad(z)
        )
end

local function scale(amount)
    if not selected then return end

    local size = selected.Size

    selected.Size = Vector3.new(
        math.max(0.2, size.X + amount),
        math.max(0.2, size.Y + amount),
        math.max(0.2, size.Z + amount)
    )
end

-- TOOL BUTTONS
makeButton("SELECT OBJECT", function()
    selectTool("Select")
end)

makeButton("CREATE +", function()
    selectTool("Create")
    createPart()
end)

makeButton("MOVE LEFT", function()
    move(-0.25, 0, 0)
end)

makeButton("MOVE RIGHT", function()
    move(0.25, 0, 0)
end)

makeButton("MOVE UP", function()
    move(0, 0.25, 0)
end)

makeButton("MOVE DOWN", function()
    move(0, -0.25, 0)
end)

makeButton("MOVE FORWARD", function()
    move(0, 0, -0.25)
end)

makeButton("MOVE BACK", function()
    move(0, 0, 0.25)
end)

makeButton("ROTATE X +", function()
    rotate(15, 0, 0)
end)

makeButton("ROTATE Y +", function()
    rotate(0, 15, 0)
end)

makeButton("ROTATE Z +", function()
    rotate(0, 0, 15)
end)

makeButton("SCALE +", function()
    scale(0.1)
end)

makeButton("SCALE -", function()
    scale(-0.1)
end)

makeButton("DELETE OBJECT", function()
    if selected and selected ~= dummy then
        selected:Destroy()
        selected = nil
        updateSelection()
    end
end)

makeButton("DESELECT", function()
    selected = nil
    updateSelection()
end)

-- SELECTED OBJECT LABEL
local info = create("TextLabel", gui, {
    Size = UDim2.new(0, 220, 0, 34),
    Position = UDim2.new(0.5, -110, 1, -48),
    BackgroundColor3 = background,
    Text = "NO OBJECT SELECTED",
    TextColor3 = white,
    Font = Enum.Font.GothamMedium,
    TextSize = 11
})
round(info, 8)

-- UPDATE OBJECT INFO
RunService.RenderStepped:Connect(function()
    if not active then return end

    if selected and selected.Parent then
        info.Text = "OBJECT: " .. selected.Name
    else
        info.Text = "NO OBJECT SELECTED"
    end
end)

-- EXIT
local function exitEditor()
    if not active then return end
    active = false

    CAS:UnbindAction("UGC_BlockMovement")

    if controls then
        controls:Enable()
    end

    local humanoid = oldMovement.humanoid
    local root = oldMovement.root

    if humanoid and humanoid.Parent then
        humanoid.WalkSpeed = oldMovement.WalkSpeed
        humanoid.JumpPower = oldMovement.JumpPower
        humanoid.JumpHeight = oldMovement.JumpHeight
        humanoid.AutoRotate = oldMovement.AutoRotate

        humanoid:SetStateEnabled(
            Enum.HumanoidStateType.Jumping, true
        )
    end

    if root and root.Parent then
        root.Anchored = oldMovement.Anchored
    end

    for part, transparency in pairs(transparencyBackup) do
        if part and part.Parent then
            part.LocalTransparencyModifier = transparency
        end
    end

    camera.CameraType = oldCameraType
    camera.CameraSubject = oldCameraSubject
    camera.FieldOfView = oldCameraFov

    objects:Destroy()
    gui:Destroy()

    print("[UGC] Editor closed")
end

exit.MouseButton1Click:Connect(exitEditor)

print("[UGC] UGC EDITOR V2 READY")
