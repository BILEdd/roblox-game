-- Script de servidor: entrega as ferramentas, valida os tiros e mata os ratos
local CollectionService = game:GetService("CollectionService")
local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local NOMES_RATO = { rato = true, rat = true, guabiru = true }
local ALCANCE_SPRAY = 12
local VELOCIDADE_PEDRA = 110
local GRAVIDADE_PEDRA = 60
local RECARGA = { Spray = 0.6, Estilingue = 0.7 }
local NOME_TOOL = { Spray = "SprayAntiGuabiru", Estilingue = "Estilingue" }
local VERDE = Color3.fromRGB(80, 235, 70)

local remoto = Instance.new("RemoteEvent")
remoto.Name = "ArsenalRemote"
remoto.Parent = ReplicatedStorage

local ultimoUso = {}

---------------------------------------------------------------- ratos
local function ehRato(obj)
	if not (obj:IsA("Model") or obj:IsA("BasePart")) then return false end
	if obj:GetAttribute("Morto") or obj:FindFirstAncestor("Carcaca") then return false end
	return CollectionService:HasTag(obj, "Rato") or NOMES_RATO[string.lower(obj.Name)] == true
end

-- sobe na hierarquia e devolve o rato mais externo que contém a peça
local function ratoDe(parte)
	local achado = nil
	local atual = parte
	while atual and atual ~= workspace do
		if ehRato(atual) then achado = atual end
		atual = atual.Parent
	end
	return achado
end

local function todosOsRatos()
	local lista, vistos = {}, {}
	for _, d in workspace:GetDescendants() do
		if ehRato(d) then
			local r = ratoDe(d)
			if not vistos[r] then
				vistos[r] = true
				table.insert(lista, r)
			end
		end
	end
	return lista
end

local function partesDe(obj)
	local partes = {}
	if obj:IsA("BasePart") then table.insert(partes, obj) end
	for _, d in obj:GetDescendants() do
		if d:IsA("BasePart") then table.insert(partes, d) end
	end
	return partes
end

-- troca o rato por uma carcaça parada, para o script de movimento não mexer mais nele
local function congelar(rato)
	rato:SetAttribute("Morto", true)
	CollectionService:RemoveTag(rato, "Rato")
	rato.Archivable = true
	local corpo = rato:Clone()
	rato:Destroy()

	corpo.Name = "Carcaca"
	for _, d in corpo:GetDescendants() do
		if d:IsA("LuaSourceContainer") or d:IsA("Sound") then d:Destroy() end
	end
	for _, p in partesDe(corpo) do
		p.Anchored = true
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
	end
	corpo.Parent = workspace
	Debris:AddItem(corpo, 5)
	return corpo
end

local function particulas(posicao, cor, quantidade, velocidade)
	local base = Instance.new("Part")
	base.Name = "EfeitoArsenal"
	base.Size = Vector3.new(0.2, 0.2, 0.2)
	base.Position = posicao
	base.Transparency = 1
	base.Anchored = true
	base.CanCollide = false
	base.CanQuery = false
	base.Parent = workspace

	local e = Instance.new("ParticleEmitter")
	e.Color = ColorSequence.new(cor)
	e.Size = NumberSequence.new(0.6, 0)
	e.Lifetime = NumberRange.new(0.3, 0.7)
	e.Speed = NumberRange.new(velocidade * 0.5, velocidade)
	e.SpreadAngle = Vector2.new(180, 180)
	e.Rate = quantidade * 6
	e.Parent = base

	task.delay(0.18, function() e.Enabled = false end)
	Debris:AddItem(base, 1.5)
end

local function explodirVerde(rato)
	local corpo = congelar(rato)
	for _, p in partesDe(corpo) do
		p.Color = VERDE
		p.Material = Enum.Material.Neon
		if p:IsA("MeshPart") then p.TextureID = "" end
		for _, d in p:GetChildren() do
			if d:IsA("SurfaceAppearance") or d:IsA("Decal") then
				d:Destroy()
			elseif d:IsA("SpecialMesh") then
				d.TextureId = ""
			end
		end
	end

	-- incha e explode
	task.spawn(function()
		for _ = 1, 4 do
			task.wait(0.12)
			if corpo:IsA("Model") then
				corpo:ScaleTo(corpo:GetScale() * 1.12)
			else
				corpo.Size *= 1.12
			end
		end
		local centro = corpo:GetPivot().Position
		corpo:Destroy()
		particulas(centro, VERDE, 40, 16)
		for _ = 1, 10 do
			local gosma = Instance.new("Part")
			gosma.Name = "Gosma"
			gosma.Shape = Enum.PartType.Ball
			gosma.Size = Vector3.one * (0.25 + math.random() * 0.25)
			gosma.Position = centro
			gosma.Color = VERDE
			gosma.Material = Enum.Material.Neon
			gosma.CanCollide = true
			gosma.CanQuery = false
			gosma.Parent = workspace
			gosma.AssemblyLinearVelocity = Vector3.new(math.random(-18, 18), math.random(10, 28), math.random(-18, 18))
			Debris:AddItem(gosma, 2)
		end
	end)
end

local function derrubar(rato)
	local corpo = congelar(rato)
	local pivo = corpo:GetPivot()
	corpo:PivotTo(pivo * CFrame.Angles(0, 0, math.pi)) -- de barriga para cima
	particulas(pivo.Position, Color3.fromRGB(190, 190, 190), 15, 6)
	Debris:AddItem(corpo, 2)
end

---------------------------------------------------------------- ferramentas
local function parte(tool, nome, tam, cor, material)
	local p = Instance.new("Part")
	p.Name = nome
	p.Size = tam
	p.Color = cor
	p.Material = material or Enum.Material.SmoothPlastic
	p.CanCollide = false
	p.CanQuery = false
	p.Massless = true
	p.Parent = tool
	return p
end

local function soldar(handle, p, deslocamento)
	p.CFrame = handle.CFrame * deslocamento
	local w = Instance.new("WeldConstraint")
	w.Part0, w.Part1 = handle, p
	w.Parent = p
end

local function criarTool(item)
	local tool = Instance.new("Tool")
	tool.Name = NOME_TOOL[item]
	tool.CanBeDropped = false

	if item == "Spray" then
		tool.ToolTip = "Spray Anti-Guabiru"
		local h = parte(tool, "Handle", Vector3.new(0.7, 1.2, 0.7), Color3.fromRGB(70, 220, 110), Enum.Material.Metal)
		Instance.new("CylinderMesh").Parent = h
		soldar(h, parte(tool, "Bico", Vector3.new(0.25, 0.25, 0.35), Color3.fromRGB(22, 24, 28)),
			CFrame.new(0, 0.72, -0.05))
	else
		tool.ToolTip = "Estilingue"
		local madeira = Color3.fromRGB(122, 84, 50)
		local h = parte(tool, "Handle", Vector3.new(0.3, 1.1, 0.3), madeira, Enum.Material.Wood)
		soldar(h, parte(tool, "Forquilha", Vector3.new(1.1, 0.25, 0.3), madeira, Enum.Material.Wood),
			CFrame.new(0, 0.65, 0))
		for _, x in { -0.45, 0.45 } do
			soldar(h, parte(tool, "Ponta", Vector3.new(0.2, 0.6, 0.3), madeira, Enum.Material.Wood),
				CFrame.new(x, 1.05, 0))
		end
		soldar(h, parte(tool, "Elastico", Vector3.new(0.9, 0.08, 0.08), Color3.fromRGB(22, 24, 28)),
			CFrame.new(0, 1.3, 0))
	end
	return tool
end

local function entregar(player, item)
	local mochila = player:FindFirstChildOfClass("Backpack")
	local personagem = player.Character
	if not mochila or not personagem then return end
	local nome = NOME_TOOL[item]
	if mochila:FindFirstChild(nome) or personagem:FindFirstChild(nome) then return end
	criarTool(item).Parent = mochila
end

---------------------------------------------------------------- ataques
local function borrifar(personagem, tool, alvo)
	local raiz = personagem.HumanoidRootPart
	local handle = tool:FindFirstChild("Handle")
	if not handle then return end

	local plano = Vector3.new(1, 0, 1)
	local mira = (alvo - raiz.Position) * plano
	mira = if mira.Magnitude > 0.1 then mira.Unit else raiz.CFrame.LookVector

	particulas(handle.Position + mira * 2, VERDE, 20, 8)

	local ratos = todosOsRatos()
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local ignorar = { personagem }
	for _, r in ratos do table.insert(ignorar, r) end
	params.FilterDescendantsInstances = ignorar

	for _, rato in ratos do
		local pos = rato:GetPivot().Position
		local ate = pos - raiz.Position
		local horizontal = ate * plano
		local noCone = horizontal.Magnitude <= 4
			or horizontal.Unit:Dot(mira) > 0.6
		if ate.Magnitude <= ALCANCE_SPRAY and noCone
			and not workspace:Raycast(raiz.Position, ate, params) then
			explodirVerde(rato)
		end
	end
end

local function atirar(personagem, alvo)
	local cabeca = personagem:FindFirstChild("Head")
	if not cabeca then return end
	local origem = cabeca.Position
	local ate = alvo - origem
	if ate.Magnitude < 1 then return end
	origem += ate.Unit * 1.5

	-- velocidade calculada para a pedra cair exatamente no ponto da mira
	local tempo = math.max((alvo - origem).Magnitude / VELOCIDADE_PEDRA, 0.05)
	local velocidade = (alvo - origem) / tempo + Vector3.new(0, GRAVIDADE_PEDRA * tempo / 2, 0)

	-- não deixa atirar através de uma parede encostada no jogador
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { personagem }
	local parede = workspace:Raycast(cabeca.Position, origem - cabeca.Position, params)
	if parede then
		local r = ratoDe(parede.Instance)
		if r then derrubar(r) end
		return
	end

	local pedra = Instance.new("Part")
	pedra.Name = "PedraAtirada"
	pedra.Shape = Enum.PartType.Ball
	pedra.Size = Vector3.one * 0.6
	pedra.Color = Color3.fromRGB(130, 130, 135)
	pedra.Material = Enum.Material.Slate
	pedra.Position = origem
	pedra.Anchored = true
	pedra.CanCollide = false
	pedra.CanQuery = false
	pedra.Parent = workspace
	params.FilterDescendantsInstances = { personagem, pedra }

	local posicao, idade, conexao = origem, 0, nil
	conexao = RunService.Heartbeat:Connect(function(dt)
		dt = math.min(dt, 0.05)
		idade += dt
		local gravidade = Vector3.new(0, -GRAVIDADE_PEDRA, 0)
		local passo = velocidade * dt + gravidade * (dt * dt / 2)
		local batida = workspace:Spherecast(posicao, 0.45, passo, params)
		velocidade += gravidade * dt

		if batida then
			local rato = ratoDe(batida.Instance)
			if rato then derrubar(rato) end
			conexao:Disconnect()
			pedra.Position = posicao + passo.Unit * batida.Distance
			Debris:AddItem(pedra, 0.3)
			return
		end

		posicao += passo
		pedra.Position = posicao
		if idade > 3 then
			conexao:Disconnect()
			pedra:Destroy()
		end
	end)
end

remoto.OnServerEvent:Connect(function(player, item, alvo)
	if item ~= "Spray" and item ~= "Estilingue" then return end
	if typeof(alvo) ~= "Vector3" or alvo ~= alvo then return end

	local personagem = player.Character
	local humanoide = personagem and personagem:FindFirstChildOfClass("Humanoid")
	local raiz = personagem and personagem:FindFirstChild("HumanoidRootPart")
	if not humanoide or humanoide.Health <= 0 or not raiz then return end

	local tool = personagem:FindFirstChild(NOME_TOOL[item])
	if not tool or not tool:IsA("Tool") then return end
	if not ((alvo - raiz.Position).Magnitude <= 200) then return end

	ultimoUso[player] = ultimoUso[player] or {}
	if os.clock() - (ultimoUso[player][item] or 0) < RECARGA[item] then return end
	ultimoUso[player][item] = os.clock()

	if item == "Spray" then
		borrifar(personagem, tool, alvo)
	else
		atirar(personagem, alvo)
	end
end)

Players.PlayerRemoving:Connect(function(p) ultimoUso[p] = nil end)

---------------------------------------------------------------- prompts das estantes
local lab = workspace:WaitForChild("Laboratory")

local function ligar(obj)
	if obj:IsA("ProximityPrompt") and obj.Name == "PromptArsenal" then
		obj.Triggered:Connect(function(player)
			local item = obj:GetAttribute("Item")
			if NOME_TOOL[item] then entregar(player, item) end
		end)
	end
end

lab.DescendantAdded:Connect(ligar)
for _, d in lab:GetDescendants() do
	ligar(d)
end
