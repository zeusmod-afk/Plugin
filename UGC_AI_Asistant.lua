-- script_runner.luau
-- Kotak teks "tulis script di sini..." + tombol "run".
-- Script hanya jalan saat mode uji coba (Play) aktif.
-- Toggle panel lewat tombol di toolbar.

local RunService = game:GetService("RunService")

local toolbar = plugin:CreateToolbar("Script Runner")
local toggleButton = toolbar:CreateButton(
	"Script Runner",
	"Buka/tutup panel script",
	""
)

-- ScreenGui utama
local gui = Instance.new("ScreenGui")
gui.Name = "ScriptRunnerGui"
gui.ResetOnSpawn = false
gui.Enabled = false
gui.Parent = game:GetService("CoreGui")

-- Panel di bawah tengah layar
local panel = Instance.new("Frame")
panel.Name = "Panel"
panel.AnchorPoint = Vector2.new(0.5, 1)
panel.Position = UDim2.new(0.5, 0, 1, -20)
panel.Size = UDim2.new(0, 520, 0, 200)
panel.BackgroundTransparency = 1
panel.Parent = gui

-- Kotak teks biru
local box = Instance.new("TextBox")
box.Name = "ScriptBox"
box.Size = UDim2.new(1, 0, 1, -44)
box.BackgroundColor3 = Color3.fromRGB(50, 150, 190)
box.BorderSizePixel = 0
box.MultiLine = true
box.ClearTextOnFocus = false
box.Text = ""
box.PlaceholderText = "tulis script di sini..."
box.PlaceholderColor3 = Color3.fromRGB(215, 235, 245)
box.TextColor3 = Color3.new(1, 1, 1)
box.Font = Enum.Font.Gotham
box.TextSize = 18
box.TextXAlignment = Enum.TextXAlignment.Left
box.TextYAlignment = Enum.TextYAlignment.Top
box.Parent = panel

local boxCorner = Instance.new("UICorner")
boxCorner.CornerRadius = UDim.new(0, 16)
boxCorner.Parent = box

local boxPadding = Instance.new("UIPadding")
boxPadding.PaddingLeft = UDim.new(0, 12)
boxPadding.PaddingTop = UDim.new(0, 10)
boxPadding.Parent = box

-- Tombol "run" dengan background abu-abu
local runButton = Instance.new("TextButton")
runButton.Name = "RunButton"
runButton.Size = UDim2.new(0, 120, 0, 36)
runButton.AnchorPoint = Vector2.new(0.5, 0)
runButton.Position = UDim2.new(0.5, 0, 1, -36)
runButton.BackgroundColor3 = Color3.fromRGB(74, 74, 74)
runButton.BorderSizePixel = 0
runButton.Text = "run"
runButton.TextColor3 = Color3.new(1, 1, 1)
runButton.Font = Enum.Font.Gotham
runButton.TextSize = 18
runButton.AutoButtonColor = true
runButton.Parent = panel

-- Jalankan script dari kotak teks
local function runScript()
	local source = box.Text
	if source == "" then
		print("[Script Runner] Kotak script masih kosong.")
		return
	end

	if not RunService:IsRunning() then
		warn("[Script Runner] Tekan Play dulu. Script hanya jalan saat mode uji coba.")
		return
	end

	local fn, compileError = loadstring(source)
	if not fn then
		warn("[Script Runner] Error compile: " .. tostring(compileError))
		return
	end

	local ok, runError = pcall(fn)
	if ok then
		print("[Script Runner] Script selesai dijalankan.")
	else
		warn("[Script Runner] Error runtime: " .. tostring(runError))
	end
end

runButton.Activated:Connect(runScript)

toggleButton.Click:Connect(function()
	gui.Enabled = not gui.Enabled
	toggleButton:SetActive(gui.Enabled)
end)

print("[Script Runner] dimuat")
