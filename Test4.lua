-- Ждем полной загрузки самой игры, чтобы скрипт не упал на старте
if not game:IsLoaded() then
	game.Loaded:Wait()
end

local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
-- Используем безопасный поиск PlayerGui без зависания скрипта
local playerGui = player:FindFirstChildOfClass("PlayerGui") or player:WaitForChild("PlayerGui", 10)

if not playerGui then
	warn("КРИТИЧЕСКАЯ ОШИБКА: Не удалось найти PlayerGui!")
	return
end

local camera = workspace.CurrentCamera

-- ==========================================
-- СОЗДАНИЕ ИНТЕРФЕЙСА (GUI)
-- ==========================================

local menuGui = Instance.new("ScreenGui")
menuGui.Name = "TrueStretchMenuSystem"
menuGui.ResetOnSpawn = false
menuGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

-- Главное окно
local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 250, 0, 290)
mainFrame.Position = UDim2.new(0.1, 0, 0.3, 0) -- Сместили чуть правее от края
mainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Draggable = true
mainFrame.Parent = menuGui

local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 10)
mainCorner.Parent = mainFrame

-- Заголовок
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -40, 0, 40)
title.Position = UDim2.new(0, 15, 0, 0)
title.Text = "РАСТЯГ 4:3 & СКАЙБОКС"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.TextSize = 14
title.Font = Enum.Font.SourceSansBold
title.TextXAlignment = Enum.TextXAlignment.Left
title.BackgroundTransparency = 1
title.Parent = mainFrame

-- Кнопка СВЕРНУТЬ "—"
local minimizeBtn = Instance.new("TextButton")
minimizeBtn.Size = UDim2.new(0, 30, 0, 30)
minimizeBtn.Position = UDim2.new(1, -35, 0, 5)
minimizeBtn.BackgroundColor3 = Color3.fromRGB(35, 35, 40)
minimizeBtn.Text = "—"
minimizeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
minimizeBtn.TextSize = 14
minimizeBtn.Font = Enum.Font.SourceSansBold
minimizeBtn.Parent = mainFrame

local minCorner = Instance.new("UICorner")
minCorner.CornerRadius = UDim.new(0, 6)
minCorner.Parent = minimizeBtn

-- Маленькая плашка "Развернуть"
local openMenuBtn = Instance.new("TextButton")
openMenuBtn.Size = UDim2.new(0, 110, 0, 35)
openMenuBtn.Position = UDim2.new(0.1, 0, 0.3, 0)
openMenuBtn.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
openMenuBtn.Text = "⚙ Настройки"
openMenuBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
openMenuBtn.TextSize = 14
openMenuBtn.Font = Enum.Font.SourceSansBold
openMenuBtn.Visible = false
openMenuBtn.Active = true
openMenuBtn.Draggable = true
openMenuBtn.Parent = menuGui

local openCorner = Instance.new("UICorner")
openCorner.CornerRadius = UDim.new(0, 8)
openCorner.Parent = openMenuBtn

-- Конструктор кнопок
local function createBtn(text, yPos, color)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(0.88, 0, 0, 35)
	btn.Position = UDim2.new(0.06, 0, 0, yPos)
	btn.BackgroundColor3 = color or Color3.fromRGB(40, 40, 45)
	btn.Text = text
	btn.TextColor3 = Color3.fromRGB(255, 255, 255)
	btn.TextSize = 13
	btn.Font = Enum.Font.SourceSansBold
	btn.BorderSizePixel = 0
	btn.Parent = mainFrame
	
	local btnCorner = Instance.new("UICorner")
	btnCorner.CornerRadius = UDim.new(0, 6)
	btnCorner.Parent = btn
	return btn
end

local btnOn    = createBtn("ВКЛЮЧИТЬ ЧЕСТНЫЙ РАСТЯГ", 55, Color3.fromRGB(46, 139, 87))
local btnOff   = createBtn("ВЫКЛЮЧИТЬ РАСТЯГ (16:9)", 100, Color3.fromRGB(178, 34, 34))
local btnBlack = createBtn("Черный Скайбокс", 155)
local btnGrey  = createBtn("Серый Скайбокс", 195)
local btnPurp  = createBtn("Фиолетовый Скайбокс", 235)

-- Принудительно монтируем GUI в плеер
menuGui.Parent = playerGui

-- ==========================================
-- ЛОГИКА РАБОТЫ И ФУНКЦИЙ
-- ==========================================

local isStretched = false
local resizeConnection = nil

local function applyStretch()
	if not isStretched then return end
	if not camera then camera = workspace.CurrentCamera end
	
	local screenWidth = camera.ViewportSize.X
	local screenHeight = camera.ViewportSize.Y
	local currentRatio = screenWidth / screenHeight
	local targetRatio = 4 / 3
	
	if currentRatio > targetRatio then
		local factor = currentRatio / targetRatio
		camera.FieldOfView = 70 / factor
	end
end

-- Свернуть / Развернуть
minimizeBtn.MouseButton1Click:Connect(function()
	openMenuBtn.Position = mainFrame.Position
	mainFrame.Visible = false
	openMenuBtn.Visible = true
end)

openMenuBtn.MouseButton1Click:Connect(function()
	mainFrame.Position = openMenuBtn.Position
	openMenuBtn.Visible = false
	mainFrame.Visible = true
end)

-- Кнопки растяга
btnOn.MouseButton1Click:Connect(function()
	isStretched = true
	applyStretch()
	if not resizeConnection then
		resizeConnection = RunService.RenderStepped:Connect(applyStretch)
	end
end)

btnOff.MouseButton1Click:Connect(function()
	isStretched = false
	if resizeConnection then
		resizeConnection:Disconnect()
		resizeConnection = nil
	end
	camera.FieldOfView = 70
end)

-- Кнопки неба
local function setSky(color)
	for _, child in pairs(Lighting:GetChildren()) do
		if child:IsA("Sky") then child:Destroy() end
	end
	
	Lighting.Ambient = color
	Lighting.OutdoorAmbient = color
	Lighting.FogColor = color
	Lighting.FogEnd = 999999
	
	local sky = Instance.new("Sky")
	sky.SkyboxBk = "rbxassetid://0"
	sky.SkyboxDn = "rbxassetid://0"
	sky.SkyboxFt = "rbxassetid://0"
	sky.SkyboxLf = "rbxassetid://0"
	sky.SkyboxRt = "rbxassetid://0"
	sky.SkyboxUp = "rbxassetid://0"
	sky.SunTextureId = "rbxassetid://0"
	sky.MoonTextureId = "rbxassetid://0"
	sky.Parent = Lighting
end

btnBlack.MouseButton1Click:Connect(function() setSky(Color3.fromRGB(0,0,0)) end)
btnGrey.MouseButton1Click:Connect(function() setSky(Color3.fromRGB(30,30,30)) end)
btnPurp.MouseButton1Click:Connect(function() setSky(Color3.fromRGB(70,30,120)) end)
