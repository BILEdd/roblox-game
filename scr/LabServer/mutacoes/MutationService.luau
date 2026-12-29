-- Serviço de estado das salas: criação da cobaia, animação e mutações.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local configModule = ReplicatedStorage:WaitForChild("MutationConfig", 20)
assert(configModule, "[MutationService] MutationConfig não foi mapeado em ReplicatedStorage")
local Config = require(configModule)

local Combinacao = require(script.Parent.CombinationService)
local Efeitos = require(script.Parent.MutationEffects)
local Hibridos = require(script.Parent.Hibridos)
local Aranha = require(script.Parent.AranhaService)
local Animacoes = require(script.Parent.DummyAnimations)
local Balao = require(script.Parent.Parent.Balao)

local MutationService = {}

local CollectionService = game:GetService("CollectionService")

-- animações feitas nas juntas (desenhadas pelo DummyVivo no cliente)
local POSES = { Rugido = true, Zumbi = true, ["Robô"] = true, ["Vitória"] = true,
	Polichinelo = true, Luta = true, Desmaio = true, Flutuar = true }

local function posar(dummy, nome)
	CollectionService:AddTag(dummy, "Cobaia")
	dummy:SetAttribute("PoseInicio", workspace:GetServerTimeNow())
	dummy:SetAttribute("Pose", nome)
end

local function tocar(sala)
	local dummy = sala.dummy
	local humanoide = dummy and dummy.Parent and dummy:FindFirstChildOfClass("Humanoid")
	if not humanoide then
		warn("[MutationService] A cobaia não possui Humanoid.")
		return false
	end

	local animator = humanoide:FindFirstChildOfClass("Animator")
	if not animator then
		animator = Instance.new("Animator")
		animator.Parent = humanoide
	end

	for _, faixa in ipairs(animator:GetPlayingAnimationTracks()) do
		pcall(function() faixa:Stop(0.15) end)
	end

	posar(dummy, POSES[sala.animacao] and sala.animacao or "")
	if POSES[sala.animacao] then return true end

	for _, animacao in ipairs(Animacoes) do
		if animacao.nome == sala.animacao then
			local anim = Instance.new("Animation")
			anim.AnimationId = "rbxassetid://" .. tostring(animacao.id)

			local ok, faixa = pcall(function()
				return animator:LoadAnimation(anim)
			end)
			if not ok or not faixa then
				warn("[MutationService] Não foi possível carregar animação " .. animacao.nome .. ": " .. tostring(faixa))
				return false
			end

			faixa.Looped = animacao.loop
			faixa.Priority = Enum.AnimationPriority.Action
			faixa:Play(0.2)
			return true
		end
	end

	return false
end

function MutationService.Animar(sala, nome)
	sala.animacao = nome
	if not tocar(sala) then
		return false, "Não foi possível reproduzir essa animação"
	end

	local cabeca = sala.dummy and sala.dummy:FindFirstChild("Head")
	if cabeca then
		pcall(Balao.Aleatorio, cabeca, "dummy")
	end
	return true
end

local function procurarDummy(area)
	for _, modelo in ipairs(area:GetChildren()) do
		if modelo:IsA("Model")
			and modelo:FindFirstChildOfClass("Humanoid")
			and modelo:FindFirstChild("HumanoidRootPart") then
			return modelo
		end
	end
	return nil
end

local function criarDummy(area, nome, centro)
	local descricao = Instance.new("HumanoidDescription")
	local pele = Color3.fromRGB(224, 172, 135)
	local roupa = Color3.fromRGB(215, 228, 245)

	descricao.HeadColor = pele
	descricao.LeftArmColor = pele
	descricao.RightArmColor = pele
	descricao.TorsoColor = roupa
	descricao.LeftLegColor = Color3.fromRGB(70, 85, 120)
	descricao.RightLegColor = Color3.fromRGB(70, 85, 120)

	local ok, modelo = pcall(function()
		return Players:CreateHumanoidModelFromDescription(descricao, Enum.HumanoidRigType.R15)
	end)
	descricao:Destroy()

	if not ok or not modelo then
		error("CreateHumanoidModelFromDescription falhou: " .. tostring(modelo))
	end

	modelo.Name = "Dummy"
	modelo.Parent = area
	modelo.Archivable = true
	modelo:SetAttribute("Cobaia", true)
	modelo:SetAttribute("Identificacao", nome)

	local humanoide = modelo:FindFirstChildOfClass("Humanoid")
	local raiz = modelo:FindFirstChild("HumanoidRootPart")
	if not humanoide or not raiz then
		modelo:Destroy()
		error("O rig R15 criado não contém Humanoid e HumanoidRootPart.")
	end

	humanoide.DisplayName = nome
	humanoide.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	humanoide.BreakJointsOnDeath = false
	humanoide.AutoRotate = false
	humanoide.WalkSpeed = 0
	humanoide.JumpPower = 0

	for _, objeto in ipairs(modelo:GetDescendants()) do
		if objeto:IsA("BasePart") then
			objeto.CanCollide = false
			objeto.CanTouch = false
		end
	end

	raiz.Anchored = true
	raiz.Transparency = 1

	modelo:PivotTo(CFrame.lookAt(centro, centro + Vector3.xAxis))
	Efeitos.Apoiar(modelo, CFrame.lookAt(centro, centro + Vector3.xAxis))
	return modelo
end

-- area: Model da sala de contenção.
function MutationService.NovaSala(area, nome)
	local plataforma = area:FindFirstChild("Plataforma")
	local centro

	if plataforma and plataforma:IsA("BasePart") then
		centro = plataforma.Position + Vector3.new(3, plataforma.Size.Y / 2, 0)
	else
		local cf, tamanho = area:GetBoundingBox()
		centro = Vector3.new(cf.Position.X, cf.Position.Y - tamanho.Y / 2 + 0.5, cf.Position.Z)
		warn("[MutationService] " .. area.Name .. " não possui Plataforma; usando centro da sala.")
	end

	local dummy = procurarDummy(area)
	if not dummy then
		dummy = criarDummy(area, nome, centro)
	else
		dummy.Name = "Dummy"
		dummy:SetAttribute("Cobaia", true)
		dummy:SetAttribute("Identificacao", nome)
		Efeitos.Apoiar(dummy, CFrame.lookAt(centro, centro + Vector3.xAxis))
	end

	local raiz = dummy:FindFirstChild("HumanoidRootPart")
	local humanoide = dummy:FindFirstChildOfClass("Humanoid")
	assert(raiz and humanoide, "Cobaia sem HumanoidRootPart ou Humanoid")

	for _, objeto in ipairs(dummy:GetDescendants()) do
		if objeto:IsA("BasePart") then
			objeto.CanCollide = false
			objeto.CanTouch = false
		end
	end

	dummy.Archivable = true
	raiz.Anchored = true
	raiz.Transparency = 1
	humanoide.BreakJointsOnDeath = false
	humanoide.AutoRotate = false
	humanoide.WalkSpeed = 0
	humanoide.JumpPower = 0

	local cf, tamanho = dummy:GetBoundingBox()
	local pivo = dummy:GetPivot()
	local pe = Vector3.new(pivo.X, cf.Y - tamanho.Y / 2, pivo.Z)

	Hibridos.Dedos(dummy)

	local sala = {
		animacao = "Parado",
		nome = nome,
		area = area,
		dummy = dummy,
		molde = dummy:Clone(),
		pasta = dummy.Parent,
		chao = pivo.Rotation + pe,
		ocupada = false,
		estado = { texto = "Cobaia estável", detalhe = "Sistema de contenção ativo", ids = {} },
		seringas = {},
	}

	tocar(sala)
	return sala
end

local function restaurar(sala)
	Aranha.Remover(sala)

	if sala.dummy and sala.dummy.Parent then
		local p = (sala.dummy:GetAttribute("Base") or sala.dummy:GetPivot()).Position
		sala.chao = sala.chao.Rotation + Vector3.new(p.X, sala.chao.Position.Y, p.Z)
		sala.dummy:Destroy()
	end

	sala.dummy = sala.molde:Clone()
	sala.dummy.Name = "Dummy"
	sala.dummy.Parent = sala.pasta

	local raiz = sala.dummy:FindFirstChild("HumanoidRootPart")
	if raiz then raiz.Anchored = true end
	Efeitos.Apoiar(sala.dummy, sala.chao)
	tocar(sala)
end

function MutationService.Limpar(sala)
	restaurar(sala)
	sala.estado = { texto = "Cobaia restaurada", detalhe = "Estado original recuperado", ids = {} }
	return true
end

-- cria a seringa com a mistura escolhida; a aplicação acontece na cobaia
function MutationService.Encher(sala, ids, player)
	if type(ids) ~= "table" or #ids < 1 or #ids > Config.MaxSelecao then
		return false, "Selecione de 1 a " .. Config.MaxSelecao .. " modificações"
	end
	local limpos = {}
	for i = 1, #ids do
		local id = ids[i]
		if type(id) ~= "string" or not Config.PorId[id] or table.find(limpos, id) then
			return false, "Seleção inválida"
		end
		table.insert(limpos, id)
	end
	if table.find(limpos, "soro_golias") and #limpos > 1 then
		return false, "O Soro Golias deve ser aplicado sozinho"
	end

	local mochila = player:FindFirstChildOfClass("Backpack")
	local personagem = player.Character
	local humanoide = personagem and personagem:FindFirstChildOfClass("Humanoid")
	if not mochila or not humanoide then return false, "Personagem indisponível" end
	for _, onde in { mochila, personagem } do
		local antiga = onde:FindFirstChild("Seringa")
		if antiga then antiga:Destroy() end
	end

	local tool = Instance.new("Tool")
	tool.Name, tool.CanBeDropped, tool.ToolTip = "Seringa", false, "Chegue na cobaia e injete"
	tool:SetAttribute("Sala", sala.nome)
	local function peca(nome, tam, z, cor, material, transparencia)
		local p = Instance.new("Part")
		p.Name, p.Size, p.Color, p.Material, p.Transparency = nome, tam, cor, material, transparencia or 0
		p.CanCollide, p.Massless = false, true
		return p
	end
	local cabo = peca("Handle", Vector3.new(0.45, 0.45, 1.6), 0, Color3.fromRGB(210, 235, 255), Enum.Material.Glass, 0.6)
	cabo.Parent = tool
	local mistura = Combinacao.Resolver(Config, limpos).cores[1] or Color3.fromRGB(120, 255, 90)
	for _, d in {
		{ "Liquido", Vector3.new(0.34, 0.34, 1.3), 0, mistura, Enum.Material.Neon },
		{ "Agulha", Vector3.new(0.06, 0.06, 1.1), -1.35, Color3.fromRGB(200, 205, 215), Enum.Material.Metal },
		{ "Bico", Vector3.new(0.55, 0.55, 0.15), -0.85, Color3.fromRGB(60, 66, 76), Enum.Material.Metal },
		{ "Haste", Vector3.new(0.14, 0.14, 0.7), 1.1, Color3.fromRGB(150, 156, 168), Enum.Material.Metal },
		{ "Embolo", Vector3.new(0.7, 0.7, 0.15), 1.5, Color3.fromRGB(40, 140, 255), Enum.Material.SmoothPlastic },
	} do
		local p = peca(d[1], d[2], d[3], d[4], d[5])
		p.CFrame = cabo.CFrame * CFrame.new(0, 0, d[3])
		local w = Instance.new("WeldConstraint")
		w.Part0, w.Part1, w.Parent = cabo, p, p
		p.Parent = tool
	end

	sala.seringas = sala.seringas or {}
	sala.seringas[tool] = limpos
	tool.Destroying:Connect(function() task.defer(function() sala.seringas[tool] = nil end) end)
	tool.Parent = mochila
	humanoide:EquipTool(tool)
	return true
end

function MutationService.Aplicar(sala, ids)
	if type(ids) ~= "table" or #ids < 1 or #ids > Config.MaxSelecao then
		return false, "Selecione de 1 a " .. Config.MaxSelecao .. " modificações"
	end

	local limpos = {}
	for i = 1, #ids do
		local id = ids[i]
		if type(id) ~= "string" or not Config.PorId[id] or table.find(limpos, id) then
			return false, "Seleção inválida"
		end
		table.insert(limpos, id)
	end

	if table.find(limpos, "soro_golias") then
		if #limpos > 1 then
			return false, "O Soro Golias deve ser aplicado sozinho"
		end

		restaurar(sala)
		if sala.dummy and sala.dummy.Parent then
			sala.dummy:Destroy()
		end
		Aranha.Iniciar(sala)
		sala.estado = {
			texto = "Soro injetado: Theraphosa mutante",
			detalhe = "A criatura está ativa na câmara de contenção.",
			ids = limpos,
		}
		return true
	end

	local resultado = Combinacao.Resolver(Config, limpos)
	resultado.ids = limpos
	restaurar(sala)

	local function colorir(dummy)
		local cor1 = resultado.cores[1] or Color3.fromRGB(80, 200, 255)
		dummy:SetAttribute("Cor1", cor1)
		dummy:SetAttribute("Cor2", resultado.cores[2] or cor1:Lerp(Color3.new(1, 1, 1), 0.5))
	end

	-- 1. carga: a cobaia levita, gira e se contorce
	colorir(sala.dummy)
	posar(sala.dummy, "Transformando")
	sala.dummy:SetAttribute("FxCarga", workspace:GetServerTimeNow())
	task.wait(2.2)

	-- 2. explosão de luz e nova forma
	colorir(sala.dummy)
	sala.dummy:SetAttribute("FxRevelar", workspace:GetServerTimeNow())
	posar(sala.dummy, "Rugido")
	local transformado = sala.dummy
	Efeitos.Aplicar(transformado, resultado, sala.chao)

	-- 3. depois do rugido volta para a animação escolhida
	task.delay(2, function()
		if sala.dummy == transformado and transformado.Parent and transformado:GetAttribute("Pose") == "Rugido" then
			tocar(sala)
		end
	end)
	sala.estado = {
		texto = resultado.tipo .. ": " .. resultado.nome,
		detalhe = resultado.descricao,
		ids = limpos,
	}
	return true
end

return MutationService
