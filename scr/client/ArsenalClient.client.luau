-- LocalScript: mira (crosshair) e disparo das ferramentas anti-pragas
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local remoto = ReplicatedStorage:WaitForChild("ArsenalRemote")
local ITENS = { SprayAntiGuabiru = "Spray", Estilingue = "Estilingue" }
local toque = UserInputService.TouchEnabled and not UserInputService.MouseEnabled

local gui = Instance.new("ScreenGui")
gui.Name = "ArsenalMira"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.Enabled = false
gui.Parent = player:WaitForChild("PlayerGui")

local mira = Instance.new("Frame")
mira.AnchorPoint = Vector2.new(0.5, 0.5)
mira.Size = UDim2.fromOffset(22, 22)
mira.BackgroundTransparency = 1
mira.Visible = not toque
mira.Parent = gui
Instance.new("UICorner", mira).CornerRadius = UDim.new(1, 0)
local contorno = Instance.new("UIStroke", mira)
contorno.Thickness = 2
contorno.Color = Color3.new(1, 1, 1)

local ponto = Instance.new("Frame")
ponto.AnchorPoint = Vector2.new(0.5, 0.5)
ponto.Position = UDim2.fromScale(0.5, 0.5)
ponto.Size = UDim2.fromOffset(4, 4)
ponto.BackgroundColor3 = Color3.fromRGB(255, 60, 60)
ponto.BorderSizePixel = 0
ponto.Parent = mira

local dica = Instance.new("TextLabel")
dica.AnchorPoint = Vector2.new(0.5, 0)
dica.Position = UDim2.new(0.5, 0, 0, 70)
dica.Size = UDim2.fromOffset(300, 30)
dica.BackgroundTransparency = 0.4
dica.BackgroundColor3 = Color3.new(0, 0, 0)
dica.TextColor3 = Color3.new(1, 1, 1)
dica.Font = Enum.Font.GothamBold
dica.TextSize = 14
dica.Text = toque and "Toque onde quer atirar" or "Mire com o mouse e clique"
dica.Parent = gui

local equipada = nil

local function disparar(posTela)
	local personagem = player.Character
	if not equipada or not personagem then return end
	local camera = workspace.CurrentCamera
	local raio = camera:ViewportPointToRay(posTela.X, posTela.Y)

	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { personagem }
	local batida = workspace:Raycast(raio.Origin, raio.Direction * 150, params)
	local alvo = batida and batida.Position or raio.Origin + raio.Direction * 150

	remoto:FireServer(ITENS[equipada.Name], alvo)
end

local function equipar(tool)
	equipada = tool
	gui.Enabled = true
	if not toque then UserInputService.MouseIconEnabled = false end
end

local function desequipar(tool)
	if equipada ~= tool then return end
	equipada = nil
	gui.Enabled = false
	UserInputService.MouseIconEnabled = true
end

local function observar(personagem)
	if equipada then desequipar(equipada) end

	local function novo(filho)
		if not (filho:IsA("Tool") and ITENS[filho.Name]) then return end
		equipar(filho)
		if not filho:GetAttribute("Ligada") then
			filho:SetAttribute("Ligada", true)
			filho.Activated:Connect(function()
				-- no celular quem dispara é o TouchTapInWorld
				if UserInputService:GetLastInputType() == Enum.UserInputType.Touch then return end
				disparar(UserInputService:GetMouseLocation())
			end)
		end
	end

	personagem.ChildAdded:Connect(novo)
	personagem.ChildRemoved:Connect(desequipar)
	for _, filho in personagem:GetChildren() do
		novo(filho)
	end
end

UserInputService.TouchTapInWorld:Connect(function(posicao, naInterface)
	if not naInterface then disparar(posicao) end
end)

RunService.RenderStepped:Connect(function()
	if equipada and not toque then
		local m = UserInputService:GetMouseLocation()
		mira.Position = UDim2.fromOffset(m.X, m.Y)
	end
end)

player.CharacterAdded:Connect(observar)
if player.Character then observar(player.Character) end
