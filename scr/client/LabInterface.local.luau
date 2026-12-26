
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local remote = ReplicatedStorage
	:WaitForChild("Remotes")
	:WaitForChild("LabRemote")

-- Criar interface
local gui = Instance.new("ScreenGui")
gui.Name = "LabPanel"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

-- Painel principal
local frame = Instance.new("Frame")
frame.Size = UDim2.fromOffset(260, 200)
frame.Position = UDim2.new(0, 20, 0.5, -100)
frame.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
frame.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 12)
corner.Parent = frame

-- Título
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 45)
title.BackgroundTransparency = 1
title.Text = "LABORATÓRIO"
title.TextColor3 = Color3.new(1, 1, 1)
title.TextSize = 20
title.Font = Enum.Font.GothamBold
title.Parent = frame

-- Função para criar botões
local function createButton(name, text, position, color, callback)

	local button = Instance.new("TextButton")

	button.Name = name
	button.Size = UDim2.new(1, -30, 0, 45)
	button.Position = position
	button.BackgroundColor3 = color
	button.Text = text
	button.TextColor3 = Color3.new(1, 1, 1)
	button.TextSize = 16
	button.Font = Enum.Font.GothamBold
	button.Parent = frame

	local buttonCorner = Instance.new("UICorner")
	buttonCorner.CornerRadius = UDim.new(0, 8)
	buttonCorner.Parent = button

	button.MouseButton1Click:Connect(callback)

	return button
end

-- Botão para gerar blocos
createButton(
	"SpawnButton",
	"GERAR BLOCO",
	UDim2.fromOffset(15, 60),
	Color3.fromRGB(0, 130, 220),
	function()
		remote:FireServer("Spawn", "Blue")
	end
)

-- Botão para limpar blocos
createButton(
	"ClearButton",
	"LIMPAR OBJETOS",
	UDim2.fromOffset(15, 115),
	Color3.fromRGB(190, 55, 55),
	function()
		remote:FireServer("Clear")
	end
)
