-- Script de servidor: cria a tartaruga mascote e faz ela passear pelo laboratório
local RunService = game:GetService("RunService")

local lab = workspace:WaitForChild("Laboratory")
local piso = lab:WaitForChild("Structure"):WaitForChild("Floor"):WaitForChild("Piso")
-- mesma origem usada pelos outros scripts do laboratório (topo do piso)
local origem = piso.Position + Vector3.new(piso.Size.X / 2 - (piso.Size.X > 60 and 19 or 18), 0.2, -95)

-- AJUSTES
local VELOCIDADE = 2.5 -- studs por segundo
local GIRO = 2.5 -- radianos por segundo
local RAIO = 3 -- metade do espaço que ela ocupa no chão
local FALA = "BOMBOCLAT"
local ANGULO_EM_PE = math.rad(75)
local TEMPO_SUBIR, TEMPO_EM_PE, TEMPO_DESCER = 2.5, 3, 2.5 -- segundos
local NASCIMENTO = Vector3.new(9, 0, 20) -- corredor, perto da entrada
-- limites do laboratório (relativos à origem)
local MIN_X, MAX_X, MIN_Z, MAX_Z = -60, 18, 0, 190

local PELE = Color3.fromRGB(110, 190, 130)
local BARRIGA = Color3.fromRGB(225, 232, 220)
local CASCO = Color3.fromRGB(45, 75, 120)
local BORDA = Color3.fromRGB(225, 228, 234)
local CAPUZ = Color3.fromRGB(42, 44, 52)
local DREAD = Color3.fromRGB(58, 38, 26)
local BRANCO = Color3.fromRGB(255, 255, 255)
local PRETO = Color3.fromRGB(20, 22, 28)

local pasta = lab:FindFirstChild("Decorations")
if not pasta then
	pasta = Instance.new("Model")
	pasta.Name = "Decorations"
	pasta.Parent = lab
end
local antiga = pasta:FindFirstChild("Tartaruga")
if antiga then antiga:Destroy() end

local modelo = Instance.new("Model")
modelo.Name = "Tartaruga"

local pecas = {} -- { parte, deslocamento, fase da perna, grupo }
local dreads = {} -- { parte, raiz, gomo }

local function nova(nome, tam, pos, cor, material, tipo)
	local p = Instance.new("Part")
	p.Name = nome
	p.Size = tam
	p.Color = cor
	p.Material = material or Enum.Material.SmoothPlastic
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	local malha = Instance.new("SpecialMesh")
	malha.MeshType = Enum.MeshType.Brick -- permite formas ovais
	malha.Parent = p
	p.Parent = modelo
	local info = { parte = p, desloc = CFrame.new(pos), fase = nil, cabeca = tipo == "cabeca", traseira = false }
	table.insert(pecas, info)
	return info
end

local V = Vector3.new

-- corpo e casco
nova("Barriga", V(3.4, 1.2, 4), V(0, 1.2, 0), BARRIGA)
nova("BordaCasco", V(4.4, 0.6, 4.8), V(0, 1.45, 0.1), BORDA, Enum.Material.Metal)
nova("Casco", V(4, 2.4, 4.4), V(0, 1.9, 0.1), CASCO, Enum.Material.Metal)
nova("Cauda", V(0.5, 0.5, 1.2), V(0, 1.2, 2.4), PELE)

-- pernas (as diagonais se movem juntas)
for _, l in { { -1.6, -1.5, 0 }, { 1.6, -1.5, math.pi }, { -1.6, 1.5, math.pi }, { 1.6, 1.5, 0 } } do
	local perna = nova("Perna", V(1.1, 1.4, 1.3), V(l[1], 0.7, l[2]), PELE)
	perna.fase = l[3]
	perna.traseira = l[2] > 0 -- as traseiras ficam no chão quando ela levanta
end

-- cabeça (frente = -Z)
nova("Pescoco", V(1, 1, 1.4), V(0, 1.8, -1.9), PELE, nil, "cabeca")
nova("Cabeca", V(1.9, 1.6, 1.7), V(0, 2.35, -2.1), PELE, nil, "cabeca")
for _, x in { -0.45, 0.45 } do
	nova("Olho", V(0.55, 0.65, 0.3), V(x, 2.65, -2.75), BRANCO, nil, "cabeca")
	nova("Pupila", V(0.3, 0.38, 0.15), V(x, 2.63, -2.9), PRETO, nil, "cabeca")
end
nova("Boca", V(0.7, 0.1, 0.15), V(0, 2.05, -2.89), PRETO, nil, "cabeca")

-- capuz (o rosto fica para fora)
nova("Capuz", V(2.3, 2.05, 1.9), V(0, 2.55, -1.75), CAPUZ, Enum.Material.Fabric, "cabeca")
nova("Gola", V(1.9, 0.7, 1.7), V(0, 1.75, -1.75), CAPUZ, Enum.Material.Fabric, "cabeca")

-- dreads: saem das laterais do capuz e sempre caem para baixo
for _, x in { -1.08, 1.08 } do
	for n, z in { -2.25, -1.75, -1.25 } do
		for gomo = 0, 3 + n % 2 do
			local d = nova("Dread", V(0.32, 0.55, 0.32), V(x, 2.6, z), DREAD, Enum.Material.Fabric)
			table.remove(pecas) -- os dreads são animados separadamente
			table.insert(dreads, { parte = d.parte, raiz = V(x, 2.6, z), gomo = gomo })
		end
	end
end

-- caixa invisível: é com ela que os jogadores colidem
local corpo = Instance.new("Part")
corpo.Name = "Colisao"
corpo.Size = V(4.4, 3, 5.4)
corpo.Transparency = 1
corpo.Anchored = true
corpo.Parent = modelo
modelo.PrimaryPart = corpo
modelo.Parent = pasta

local Balao = require(script.Parent.Balao)

-- se existir ServerStorage.LabAssets.Tartaruga, usa esse modelo 3D
local assets = game:GetService("ServerStorage"):FindFirstChild("LabAssets")
local modelo3d = assets and assets:FindFirstChild("Tartaruga")
local visual, ajuste
if modelo3d and modelo3d:IsA("Model") then
	for _, p in modelo:GetDescendants() do
		if p:IsA("BasePart") then p.Transparency = 1 end
	end
	visual = modelo3d:Clone()
	for _, d in visual:GetDescendants() do
		if d:IsA("LuaSourceContainer") then
			d:Destroy()
		elseif d:IsA("BasePart") then
			d.Anchored, d.CanCollide, d.CanTouch = true, false, false
		end
	end
	local cf, tam = visual:GetBoundingBox()
	local base = CFrame.new(cf.Position - V(0, tam.Y / 2, 0))
		* CFrame.Angles(0, math.rad(visual:GetAttribute("GiroY") or 0), 0)
	ajuste = base:ToObjectSpace(visual:GetPivot())
	visual.Parent = modelo
end
local mexerPatas

local filtro = OverlapParams.new()
filtro.FilterType = Enum.RaycastFilterType.Exclude
filtro.FilterDescendantsInstances = { modelo }
filtro.RespectCanCollide = true -- ignora objetos atravessáveis

-- o que estaria encostando na tartaruga se ela estivesse em "pos"
local function obstaculos(pos)
	return workspace:GetPartBoundsInBox(
		CFrame.new(pos + V(0, 3.55, 0)), V(RAIO * 2, 6.5, RAIO * 2), filtro)
end

local function podeIr(atual, destino)
	local r = destino - origem
	if r.X < MIN_X + RAIO or r.X > MAX_X - RAIO
		or r.Z < MIN_Z + RAIO or r.Z > MAX_Z - RAIO then
		return false
	end
	-- recusa qualquer obstáculo NOVO (se uma porta fechar nela, ainda consegue sair)
	local jaTocando = {}
	for _, p in obstaculos(atual) do
		jaTocando[p] = true
	end
	for _, p in obstaculos(destino) do
		if not jaTocando[p] then return false end
	end
	return true
end

local sorte = Random.new()
local posicao = origem + NASCIMENTO
local angulo = math.pi -- começa olhando para o fundo do corredor
local alvo = angulo
local proximaCurva = sorte:NextNumber(4, 9)
local passo = 0

local partes, cframes = {}, {}
local relogio = 0
local proximaFala = 4
local proximoLevante = sorte:NextNumber(10, 18)
local tempoLevante = nil -- nil = andando de quatro

local PIVO = CFrame.new(0, 1, 1.5) -- quadril
local NUCA = CFrame.new(0, 1.9, -1.9)

local function suave(x)
	return x * x * (3 - 2 * x)
end

local function falar()
	Balao.Falar(corpo, FALA)
	proximaFala = relogio + sorte:NextNumber(8, 15)
end

RunService.Heartbeat:Connect(function(dt)
	dt = math.min(dt, 0.1) -- evita saltos quando o servidor engasga
	relogio += dt

	if relogio >= proximaFala then falar() end

	-- levantar devagar, ficar em pé e voltar
	local emPe = 0 -- 0 = quatro patas, 1 = duas
	if tempoLevante then
		tempoLevante += dt
		local t = tempoLevante
		if t < TEMPO_SUBIR then
			emPe = suave(t / TEMPO_SUBIR)
		elseif t < TEMPO_SUBIR + TEMPO_EM_PE then
			emPe = 1
		elseif t < TEMPO_SUBIR + TEMPO_EM_PE + TEMPO_DESCER then
			emPe = 1 - suave((t - TEMPO_SUBIR - TEMPO_EM_PE) / TEMPO_DESCER)
		else
			tempoLevante = nil
			proximoLevante = sorte:NextNumber(12, 22)
		end
	else
		proximoLevante -= dt
		if proximoLevante <= 0 then
			tempoLevante = 0
			falar()
		end
	end

	local andando = false
	if not tempoLevante then
		proximaCurva -= dt
		if proximaCurva <= 0 then
			alvo = angulo + sorte:NextNumber(-math.pi / 2, math.pi / 2)
			proximaCurva = sorte:NextNumber(4, 9)
		end

		local diferenca = math.atan2(math.sin(alvo - angulo), math.cos(alvo - angulo))
		angulo += math.clamp(diferenca, -GIRO * dt, GIRO * dt)

		if math.abs(diferenca) < 0.3 then
			local frente = V(-math.sin(angulo), 0, -math.cos(angulo))
			local destino = posicao + frente * VELOCIDADE * dt
			if podeIr(posicao, destino) then
				posicao = destino
				andando = true
				passo += dt * 6
			else
				-- bateu: vira para outro lado
				alvo = angulo + sorte:NextNumber(math.pi / 2, math.pi * 1.5)
			end
		end
	end

	local teta = ANGULO_EM_PE * emPe
	local raiz = CFrame.new(posicao) * CFrame.Angles(0, angulo, 0)
	local base = raiz * CFrame.new(0, 0, -0.6 * emPe) -- compensa o casco inclinado
	local tronco = base * PIVO * CFrame.Angles(teta, 0, 0) * PIVO:Inverse()
	local cabeca = tronco * NUCA * CFrame.Angles(-teta * 0.9, 0, 0) * NUCA:Inverse()

	table.clear(partes)
	table.clear(cframes)
	for _, info in pecas do
		local anim = CFrame.identity
		if andando and info.fase then
			local s = math.sin(passo + info.fase)
			anim = CFrame.new(0, math.max(0, s) * 0.25, math.cos(passo + info.fase) * 0.35)
		elseif andando and info.cabeca then
			anim = CFrame.new(0, math.sin(passo * 2) * 0.05, 0)
		end
		local pai = tronco
		if info.traseira then
			pai = base
		elseif info.cabeca then
			pai = cabeca
		end
		table.insert(partes, info.parte)
		table.insert(cframes, pai * anim * info.desloc)
	end
	for _, d in dreads do
		local topo = cabeca:PointToWorldSpace(d.raiz)
		local balanco = math.sin(relogio * 3 + d.raiz.Z * 3) * 0.03 * d.gomo
		table.insert(partes, d.parte)
		table.insert(cframes, CFrame.new(topo) * raiz.Rotation * CFrame.new(balanco, -0.38 * d.gomo, 0))
	end
	corpo.Size = V(4.4, 3 + 3 * emPe, 5.4)
	table.insert(partes, corpo)
	table.insert(cframes, raiz * CFrame.new(0, 1.7 + 1.5 * emPe, 0))
	workspace:BulkMoveTo(partes, cframes, Enum.BulkMoveMode.FireCFrameChanged)
	if visual then
		visual:PivotTo(tronco * ajuste)
		mexerPatas = mexerPatas or require(script.Parent.Patas)(visual)
		if andando then mexerPatas(relogio) end
	end
end)
