-- Script de servidor: faz os botões abrirem e fecharem as portas
local TweenService = game:GetService("TweenService")

local lab = workspace:WaitForChild("Laboratory")
local portas = lab:WaitForChild("Structure"):WaitForChild("Doors")

local VERDE = Color3.fromRGB(70, 220, 110)
local VERMELHO = Color3.fromRGB(230, 60, 60)

local function configurar(porta)
	local folha = porta:WaitForChild("Folha")
	local luz = porta:WaitForChild("Luz")
	local fechada = folha.CFrame
	local aberta = fechada * CFrame.new(0, -(folha.Size.Y + 0.05), 0) -- desce para dentro do chão
	local estaAberta = false
	local ocupada = false

	local som = Instance.new("Sound")
	som.SoundId, som.Volume, som.Parent = "rbxasset://sounds/electronicpingshort.wav", 0.4, folha

	local function alternar()
		if ocupada then return end
		som:Play()
		ocupada = true
		estaAberta = not estaAberta
		luz.Color = estaAberta and VERDE or VERMELHO

		local tween = TweenService:Create(folha,
			TweenInfo.new(0.8, Enum.EasingStyle.Quad),
			{ CFrame = estaAberta and aberta or fechada })
		tween:Play()
		tween.Completed:Wait()
		ocupada = false
	end

	for _, nome in { "BotaoFora", "BotaoDentro" } do
		porta:WaitForChild(nome):WaitForChild("ProximityPrompt").Triggered:Connect(alternar)
	end
end

for _, porta in portas:GetChildren() do
	task.spawn(configurar, porta)
end