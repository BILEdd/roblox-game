-- Script de servidor: ratos quadrúpedes que nascem pelo laboratório.
-- A morte é feita pelo ArsenalServer (spray e estilingue), que reconhece a tag "Rato".
local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")

local INTERVALO = 300 -- segundos entre nascimentos (use 5 para testar)
local MAXIMO = 5 -- total de ratos vivos no mapa, contando o rato do Bichos
local VELOCIDADE = 5
local RAIO, ALTURA = 1, 1.3 -- sensor de obstáculos
local V, C = Vector3.new, Color3.fromRGB

local lab = workspace:WaitForChild("Laboratory")
local piso = lab:WaitForChild("Structure"):WaitForChild("Floor"):WaitForChild("Piso")
local CHAO = piso.Position.Y + piso.Size.Y / 2 + 0.1

local pasta = Instance.new("Folder")
pasta.Name, pasta.Parent = "RatosInvasores", lab

local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Include
params.FilterDescendantsInstances = { lab }
params.RespectCanCollide = true

local overlap = OverlapParams.new()
overlap.FilterType = Enum.RaycastFilterType.Include
overlap.FilterDescendantsInstances = { lab }
overlap.RespectCanCollide = true

local rng = Random.new()

local PELO, BARRIGA = C(140, 138, 135), C(205, 192, 165)
local ROSA, GARRA = C(196, 135, 135), C(55, 32, 25)
local OLHO, PRETO, DENTE = C(225, 165, 40), C(10, 8, 8), C(240, 235, 215)

-- monta o rato com o chão em y = 0 e o focinho para -Z
local function montar()
	local modelo = Instance.new("Model")
	modelo.Name = "Rato"
	local partes = {}

	local function peca(nome, tam, cf, cor, redonda, grupo, eixo)
		local p = Instance.new("Part")
		p.Name, p.Size, p.Color, p.CFrame = nome, tam, cor, cf
		p.Material = Enum.Material.SmoothPlastic
		-- CanQuery fica ligado: é o que permite a pedra do estilingue acertar
		p.Anchored, p.CanCollide, p.CanTouch = true, false, false
		if redonda then
			local m = Instance.new("SpecialMesh")
			m.MeshType, m.Parent = Enum.MeshType.Sphere, p
		end
		p.Parent = modelo
		table.insert(partes, { p = p, cf = cf, grupo = grupo or "corpo", eixo = eixo })
		return p
	end

	modelo.PrimaryPart = peca("Tronco", V(1.3, 1.15, 2.1), CFrame.new(0, 0.95, 0), PELO, true)
	peca("Barriga", V(1.05, 0.8, 1.7), CFrame.new(0, 0.73, -0.05), BARRIGA, true)

	local pescoco = V(0, 1.15, -0.8)
	local function cabeca(nome, tam, cf, cor, redonda)
		peca(nome, tam, cf, cor, redonda, "cabeca", pescoco)
	end
	cabeca("Cranio", V(0.9, 0.85, 1), CFrame.new(0, 1.3, -1.15), PELO, true)
	cabeca("Bochechas", V(0.85, 0.5, 0.6), CFrame.new(0, 1.12, -1.5), PELO, true)
	cabeca("Nariz", V(0.24, 0.18, 0.16), CFrame.new(0, 1.25, -1.82), ROSA, true)
	for _, x in { -0.06, 0.06 } do
		cabeca("Dente", V(0.09, 0.18, 0.06), CFrame.new(x, 0.9, -1.7), DENTE)
	end
	for _, l in { -1, 1 } do
		cabeca("Orelha", V(0.7, 0.75, 0.14), CFrame.new(0.48 * l, 1.85, -0.95), PELO, true)
		cabeca("OrelhaDentro", V(0.52, 0.56, 0.08), CFrame.new(0.48 * l, 1.85, -1.02), ROSA, true)
		cabeca("Olho", V(0.28, 0.28, 0.16), CFrame.new(0.26 * l, 1.5, -1.57), OLHO, true)
		cabeca("Pupila", V(0.14, 0.14, 0.08), CFrame.new(0.27 * l, 1.5, -1.66), PRETO, true)
		for i = -1, 1 do
			cabeca("Bigode", V(0.7, 0.02, 0.02),
				CFrame.new(0.65 * l, 1.14 + i * 0.09, -1.66) * CFrame.Angles(0, 0, math.rad(10 * i * l)), DENTE)
		end
	end

	-- 4 patas; as diagonais se movem juntas
	for _, l in { -1, 1 } do
		for _, z in { -0.6, 0.65 } do
			local grupo = if (l < 0) == (z < 0) then "pataA" else "pataB"
			local quadril = V(0.52 * l, 0.85, z)
			local function pata(nome, tam, pos, cor, redonda)
				peca(nome, tam, CFrame.new(pos), cor, redonda, grupo, quadril)
			end
			pata("Coxa", V(0.46, 0.7, 0.55), V(0.54 * l, 0.72, z), PELO, true)
			pata("Canela", V(0.22, 0.45, 0.24), V(0.57 * l, 0.34, z), PELO)
			pata("Pe", V(0.34, 0.16, 0.48), V(0.57 * l, 0.09, z - 0.13), ROSA, true)
			for d = -1, 1 do
				pata("Garra", V(0.07, 0.07, 0.16), V(0.57 * l + d * 0.1, 0.05, z - 0.4), GARRA, true)
			end
		end
	end

	for i = 1, 6 do
		local grossura = 0.28 - i * 0.03
		peca("Cauda", V(grossura, grossura, 0.45), CFrame.new(0, 0.75 - i * 0.09, 0.85 + i * 0.35),
			ROSA, false, "cauda", i)
	end

	return modelo, partes
end

-- sorteia um ponto livre em cima do piso
local function pontoLivre()
	for _ = 1, 60 do
		local x = rng:NextNumber(-0.5, 0.5) * (piso.Size.X - 4)
		local z = rng:NextNumber(-0.5, 0.5) * (piso.Size.Z - 4)
		local p = V(piso.Position.X + x, CHAO, piso.Position.Z + z)
		if #workspace:GetPartBoundsInRadius(p + V(0, ALTURA, 0), RAIO + 0.1, overlap) == 0 then
			return p
		end
	end
	return nil
end

local function dentro(p)
	local r = p - piso.Position
	return math.abs(r.X) < piso.Size.X / 2 - 1 and math.abs(r.Z) < piso.Size.Z / 2 - 1
end

local function nascer()
	local vivos = 0
	for _, r in CollectionService:GetTagged("Rato") do
		if r:IsDescendantOf(workspace) then vivos += 1 end
	end
	if vivos >= MAXIMO then return end

	local pos = pontoLivre()
	if not pos then return end

	local modelo, partes = montar()
	local angulo = rng:NextNumber(0, math.pi * 2)
	local giro, fase, t = angulo, 0, rng:NextNumber(0, 10)
	local trocar, pausa = 2, 0
	local lista = {}
	for _, info in partes do table.insert(lista, info.p) end

	local function animar(andando)
		local base = CFrame.new(pos) * CFrame.Angles(0, giro, 0)
		local passo = andando and math.sin(fase) or 0
		local sobe = andando and math.abs(math.cos(fase)) * 0.06 or math.sin(t * 3) * 0.015
		local cframes = {}
		for i, info in partes do
			local cf = info.cf
			if info.grupo == "pataA" or info.grupo == "pataB" then
				local s = info.grupo == "pataA" and passo or -passo
				cf = CFrame.new(info.eixo) * CFrame.Angles(s * 0.55, 0, 0) * CFrame.new(-info.eixo) * cf
			elseif info.grupo == "cauda" then
				cf = CFrame.new(math.sin(t * 5 - info.eixo * 0.7) * 0.05 * info.eixo, sobe, 0) * cf
			elseif info.grupo == "cabeca" then
				-- parado, o rato fareja olhando para os lados
				local lado = andando and 0 or math.sin(t * 2.5) * 0.4
				cf = CFrame.new(0, sobe, 0) * CFrame.new(info.eixo) * CFrame.Angles(0, lado, 0)
					* CFrame.new(-info.eixo) * cf
			else
				cf = CFrame.new(0, sobe, 0) * cf
			end
			cframes[i] = base * cf
		end
		workspace:BulkMoveTo(lista, cframes, Enum.BulkMoveMode.FireCFrameChanged)
	end

	animar(false)
	CollectionService:AddTag(modelo, "Rato")
	modelo.Parent = pasta

	local conexao
	conexao = RunService.Heartbeat:Connect(function(dt)
		-- o arsenal marca como "Morto" e destrói o modelo
		if modelo.Parent ~= pasta or modelo:GetAttribute("Morto") then
			conexao:Disconnect()
			return
		end
		dt = math.min(dt, 0.1)
		t += dt
		trocar -= dt
		if trocar <= 0 then
			trocar = rng:NextNumber(1.5, 4)
			angulo += rng:NextNumber(-1.6, 1.6)
			if rng:NextNumber() < 0.25 then pausa = rng:NextNumber(1, 2.5) end
		end
		pausa -= dt

		local andando = false
		if pausa <= 0 then
			local dir = CFrame.Angles(0, angulo, 0).LookVector
			local destino = pos + dir * VELOCIDADE * dt
			local bateu = workspace:Spherecast(pos + V(0, ALTURA, 0), RAIO, dir * (VELOCIDADE * dt + 1), params)
			if bateu or not dentro(destino) then
				angulo = rng:NextNumber(0, math.pi * 2)
			else
				pos, andando = destino, true
				fase += dt * 13
			end
		end
		giro += ((angulo - giro + math.pi) % (math.pi * 2) - math.pi) * math.min(1, dt * 10)
		animar(andando)
	end)
end

task.wait(3) -- espera o laboratório e o rato do Bichos carregarem
while true do
	nascer()
	task.wait(INTERVALO)
end
