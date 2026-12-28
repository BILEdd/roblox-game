-- ModuleScript (servidor): injeção, mutação e IA da aranha-golias
-- O servidor move só uma raiz invisível; o corpo é desenhado por AranhaVisual no cliente.
local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")

local AranhaService = {}

local T_INJECAO, T_MUTACAO = 3.5, 5
local MARGEM = 6 -- distância mínima das paredes
local VEL_RONDA, VEL_CACA, VEL_BOTE = 4, 13, 32
local ativas = {} -- [sala] = model

local function agora() return workspace:GetServerTimeNow() end
local function plano(v) return Vector3.new(v.X, 0, v.Z) end

function AranhaService.Remover(sala)
	if ativas[sala] then
		ativas[sala]:Destroy()
		ativas[sala] = nil
	end
end

local function cerebro(model, raiz, area)
	local rng = Random.new()
	local cf, tam = area:GetBoundingBox()
	local piso = area:FindFirstChild("PisoSala")
	local y = piso and (piso.Position.Y + piso.Size.Y / 2) or raiz.Position.Y
	local toca = Vector3.new(cf.X, y, cf.Z)
	local mx, mz = math.max(tam.X / 2 - MARGEM, 1), math.max(tam.Z / 2 - MARGEM, 1)

	local function limitar(p)
		local l = cf:PointToObjectSpace(p)
		local w = cf:PointToWorldSpace(Vector3.new(math.clamp(l.X, -mx, mx), l.Y, math.clamp(l.Z, -mz, mz)))
		return Vector3.new(w.X, y, w.Z)
	end
	local function dentro(p)
		local l = cf:PointToObjectSpace(p)
		return math.abs(l.X) < tam.X / 2 and math.abs(l.Y) < tam.Y / 2 + 2 and math.abs(l.Z) < tam.Z / 2
	end

	local pos, olhar = limitar(raiz.Position), raiz.CFrame.LookVector
	local function acao(nome)
		if model:GetAttribute("Acao") ~= nome then
			model:SetAttribute("AcaoInicio", agora())
			model:SetAttribute("Acao", nome)
		end
	end
	local function virar(ponto, dt, rapidez)
		local d = plano(ponto - pos)
		if d.Magnitude < 0.1 then return end
		local novo = olhar:Lerp(d.Unit, math.min(1, dt * (rapidez or 8)))
		olhar = novo.Magnitude > 0.05 and novo.Unit or d.Unit
	end
	local function mover(destino, vel, dt)
		local d = plano(limitar(destino) - pos)
		if d.Magnitude > 0.05 then
			pos = limitar(pos + d.Unit * math.min(vel * dt, d.Magnitude))
		end
		return d.Magnitude
	end

	-- jogadores e outras criaturas com Humanoid
	local function procurar()
		local alvo, menor, vistos = nil, math.huge, {}
		local lista = {}
		for _, p in Players:GetPlayers() do
			if p.Character then table.insert(lista, p.Character) end
		end
		for _, parte in workspace:GetPartBoundsInBox(cf, tam) do
			local m = parte:FindFirstAncestorOfClass("Model")
			if m and m:FindFirstChildOfClass("Humanoid") then table.insert(lista, m) end
		end
		for _, m in lista do
			local h, r = m:FindFirstChildOfClass("Humanoid"), m:FindFirstChild("HumanoidRootPart")
			if vistos[m] or not h or not r or h.Health <= 0 then continue end
			vistos[m] = true
			local intruso = dentro(r.Position)
			local dist = (r.Position - pos).Magnitude
			if not intruso and dist > 28 then continue end
			local nota = dist + (intruso and 0 or 100) -- invasores têm prioridade
			if nota < menor then
				alvo, menor = { h = h, r = r, intruso = intruso }, nota
			end
		end
		return alvo
	end

	local function ferir(h, dano)
		if h.Parent and h.Health > 0 then h:TakeDamage(dano) end
	end
	local function picada(h)
		ferir(h, 22)
		task.spawn(function() -- veneno
			for _ = 1, 4 do
				task.wait(1)
				if not model.Parent then return end
				ferir(h, 3)
			end
		end)
	end

	local destino, espera = toca, 0
	local recargaBote, recargaPelos, recargaMordida = 0, 0, 0
	local golpe -- ataque em andamento
	local alvo, proximaBusca = nil, 0

	while model.Parent do
		local dt = task.wait()
		local t = os.clock()
		if t >= proximaBusca then
			alvo, proximaBusca = procurar(), t + 0.25
		end

		if golpe then
			local passou = t - golpe.inicio
			if golpe.tipo == "Bote" then
				if passou > 0.6 then -- prepara e depois salta
					acao("Bote")
					local falta = mover(golpe.ponto, VEL_BOTE, dt)
					if golpe.h.Parent and not golpe.acertou and (golpe.r.Position - pos).Magnitude < 6 then
						golpe.acertou = true
						picada(golpe.h)
					end
					if falta < 1 or passou > 1.2 then golpe, espera = nil, t + 0.5 end
				end
			elseif passou > golpe.duracao then
				golpe = nil
			end
		elseif alvo and alvo.intruso and alvo.h.Health > 0 then
			local p = alvo.r.Position
			local dist = plano(p - pos).Magnitude
			virar(p, dt)
			if dist < 5.5 then
				acao("Morder")
				if t >= recargaMordida then
					recargaMordida = t + 1.3
					picada(alvo.h)
				end
			elseif dist < 14 and t >= recargaBote then
				recargaBote = t + rng:NextNumber(3, 6)
				golpe = { tipo = "Bote", inicio = t, ponto = limitar(p), h = alvo.h, r = alvo.r }
				acao("Ameaca")
			elseif dist < 11 and t >= recargaPelos then
				recargaPelos = t + 9
				golpe = { tipo = "Pelos", inicio = t, duracao = 1.6 }
				acao("Pelos") -- nuvem de pelos urticantes, como a espécie real
				for _ = 1, 3 do
					task.delay(rng:NextNumber(0.3, 1.2), function()
						if model.Parent and (alvo.r.Position - pos).Magnitude < 12 then ferir(alvo.h, 3) end
					end)
				end
			elseif t < espera then
				acao("Parado") -- congela de repente antes de avançar
			else
				acao("Andar")
				local lado = Vector3.new(-olhar.Z, 0, olhar.X) * math.sin(t * 2.3) * 4
				mover(p + lado, VEL_CACA, dt)
				if rng:NextNumber() < dt * 0.6 then espera = t + rng:NextNumber(0.2, 0.7) end
			end
		elseif alvo then -- alguém fora do território: ameaça pelo vidro
			virar(alvo.r.Position, dt, 5)
			local frente = pos + plano(alvo.r.Position - pos).Unit * 30
			if mover(frente, VEL_CACA, dt) < 1 then acao("Ameaca") else acao("Andar") end
		elseif t < espera then
			acao("Parado")
		else -- ronda em volta da toca
			acao("Andar")
			virar(destino, dt, 4)
			if mover(destino, VEL_RONDA, dt) < 0.5 then
				destino = limitar(toca + Vector3.new(rng:NextNumber(-mx, mx), 0, rng:NextNumber(-mz, mz)))
				espera = t + rng:NextNumber(0.5, 3)
			end
		end

		raiz.CFrame = CFrame.lookAt(pos, pos + olhar)
	end
end

function AranhaService.Iniciar(sala)
	AranhaService.Remover(sala)
	local model = Instance.new("Model")
	model.Name = "AranhaGolias"

	local raiz = Instance.new("Part")
	raiz.Name, raiz.Size = "Raiz", Vector3.one
	raiz.Anchored, raiz.Transparency = true, 1
	raiz.CanCollide, raiz.CanQuery, raiz.CanTouch = false, false, false
	raiz.CFrame = CFrame.lookAt(sala.chao.Position, sala.chao.Position + Vector3.xAxis)
	raiz.Parent = model
	model.PrimaryPart = raiz

	local area = Instance.new("ObjectValue")
	area.Name, area.Value, area.Parent = "Area", sala.area, model

	model:SetAttribute("Fase", "Injetando")
	model:SetAttribute("Inicio", agora())
	model:SetAttribute("Acao", "Parado")
	model:SetAttribute("AcaoInicio", agora())
	model.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	model.Parent = sala.pasta
	CollectionService:AddTag(model, "AranhaGolias")
	ativas[sala] = model

	task.spawn(function()
		task.wait(T_INJECAO)
		if not model.Parent then return end
		model:SetAttribute("Inicio", agora())
		model:SetAttribute("Fase", "Mutando")
		task.wait(T_MUTACAO)
		if not model.Parent then return end
		model:SetAttribute("Fase", "Mutante")
		cerebro(model, raiz, sala.area)
	end)
end

return AranhaService
