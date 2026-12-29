-- Script de servidor: telas de estado, sinais vitais e alertas ambientais
local lab = workspace:WaitForChild("Laboratory")
local detalhes = lab:WaitForChild("Detalhes", 15)
if not detalhes then return end -- só existe no laboratório revisão 5

local VERMELHO, AMARELO = Color3.fromRGB(255, 60, 60), Color3.fromRGB(255, 190, 40)

local function rotulo(nome)
	local p = detalhes:FindFirstChild(nome)
	return p and p:FindFirstChildWhichIsA("TextLabel", true)
end

-- usa a tela que já existe em cada painel
local function painel(n, mensagem, cor)
	local salas = lab:FindFirstChild("TestRooms")
	local sala = salas and salas:FindFirstChild("TestRoom" .. n)
	local console = sala and sala:FindFirstChild("PainelExterno")
	local tela = console and console:FindFirstChild("Tela")
	local gui = tela and tela:FindFirstChild("Display")
	local quadro = gui and gui:FindFirstChildWhichIsA("Frame")
	if not quadro then return end
	local borda = quadro:FindFirstChildWhichIsA("UIStroke")
	if borda then borda.Color, borda.Thickness = cor, 6 end
	for _, t in quadro:GetChildren() do
		if t:IsA("TextLabel") and t.Position.Y.Scale > 0.5 then t.Text, t.TextColor3 = mensagem, cor end
	end
end

local VERDE, VIOLETA = Color3.fromRGB(70, 225, 140), Color3.fromRGB(190, 120, 255)

-- luzes vermelhas do corredor, acesas só durante alertas
local emergencias = {}
local piso = lab.Structure.Floor.Piso
for z = 20, 180, 40 do
	local p = Instance.new("Part")
	p.Name, p.Size, p.Anchored, p.CanCollide = "Emergencia", Vector3.new(0.3, 0.6, 2), true, false
	p.Color = Color3.fromRGB(120, 30, 30)
	p.Position = piso.Position + Vector3.new(piso.Size.X / 2 - 2.3, 14.5, -95 + z)
	local luz = Instance.new("PointLight")
	luz.Color, luz.Range, luz.Brightness, luz.Enabled, luz.Parent = VERMELHO, 22, 2, false, p
	p.Parent = detalhes
	table.insert(emergencias, p)
end

local function emergencia(segundos)
	for i = 1, segundos * 2 + 1 do
		local aceso = i % 2 == 1 and i <= segundos * 2
		for _, p in emergencias do
			p.PointLight.Enabled = aceso
			p.Material = aceso and Enum.Material.Neon or Enum.Material.SmoothPlastic
		end
		task.wait(0.5)
	end
end

local function alertar(n, cor, segundos)
	local lampada = detalhes:FindFirstChild("Alerta" .. n)
	if not lampada or lampada:GetAttribute("Ativo") then return end
	lampada:SetAttribute("Ativo", true)
	local luz, original = lampada:FindFirstChildOfClass("PointLight"), lampada.Color
	local som = Instance.new("Sound")
	som.SoundId, som.Volume, som.Parent = "rbxasset://sounds/electronicpingshort.wav", 0.6, lampada
	for i = 1, segundos * 2 do
		local aceso = i % 2 == 1
		lampada.Color = aceso and cor or original
		luz.Color, luz.Brightness = lampada.Color, aceso and 2.5 or 0.3
		if aceso then som:Play() end
		task.wait(0.5)
	end
	lampada.Color, luz.Color, luz.Brightness = original, original, 0.5
	som:Destroy()
	lampada:SetAttribute("Ativo", nil)
end

for n = 1, 3 do
	painel(n, "COBAIA ESTÁVEL", VERDE)
	lab:GetAttributeChangedSignal("Fase" .. n):Connect(function()
		painel(n, "INJETANDO...", AMARELO)
	end)
	lab:GetAttributeChangedSignal("Estado" .. n):Connect(function()
		local tela = rotulo("Estado" .. n)
		if tela then tela.Text = "SALA 0" .. n .. "\n" .. tostring(lab:GetAttribute("Estado" .. n)) end
		task.spawn(alertar, n, AMARELO, 4)
		local estavel = tostring(lab:GetAttribute("Estado" .. n)):find("^Cobaia") ~= nil
		painel(n, estavel and "COBAIA ESTÁVEL" or "MUTAÇÃO ATIVA", estavel and VERDE or VIOLETA)
	end)
end

task.spawn(function()
	while task.wait(2) do
		for n = 1, 3 do
			local tela = rotulo("Sinais" .. n)
			if tela then tela.Text = "SINAIS VITAIS\nBPM " .. math.random(68, 96) end
		end
	end
end)

while task.wait(math.random(150, 240)) do
	local n = math.random(1, 3)
	local tela = rotulo("Estado" .. n)
	local antes = tela and tela.Text
	if tela then tela.Text = "SALA 0" .. n .. "\nALERTA: ANOMALIA" end
	painel(n, "ALERTA: ANOMALIA", VERMELHO)
	task.spawn(emergencia, 8)
	alertar(n, VERMELHO, 8)
	painel(n, "SISTEMA NORMALIZADO", VERDE)
	if tela and tela.Text:find("ANOMALIA") then tela.Text = antes end
end
