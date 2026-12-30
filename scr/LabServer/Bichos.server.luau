-- Script: rato, tartaruga e arsenal (modelos e animações do Blender)
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")
local ServerStorage = game:GetService("ServerStorage")
local Dados = require(script.Parent.BichoDados)
local Balao = require(script.Parent.Balao)
local V, C, M = Vector3.new, Color3.fromRGB, Enum.Material

local lab = workspace:WaitForChild("Laboratory")
local piso = lab:WaitForChild("Structure"):WaitForChild("Floor"):WaitForChild("Piso")
local O = piso.Position - V(3, -0.5, 54)
local assets = ServerStorage:FindFirstChild("LabAssets")
local kit = assets and assets:FindFirstChild("BichoKit")

local CORES = {
	Rato = { C(132, 126, 122), C(226, 150, 148), C(40, 24, 18), C(204, 190, 162), C(240, 176, 30), C(238, 234, 222) },
	Tartaruga = { C(118, 178, 100), C(52, 92, 76), C(222, 208, 150) },
	Arsenal = { C(80, 90, 100), C(90, 235, 110), C(30, 32, 36) },
}

-- usa a malha do Blender; sem o BichoKit, um bloco do mesmo tamanho
local function peca(nome, cor, mat, pai)
	local tam = Dados.pecas[nome][1]
	local malha = kit and kit:FindFirstChild(nome, true)
	local p = malha and malha:Clone() or Instance.new("Part")
	p:ClearAllChildren()
	if malha then p.TextureID = "" end
	p.Name, p.Size, p.Color, p.Material = nome, tam, cor, mat
	p.Anchored, p.CanCollide, p.CanTouch = true, false, false
	p.Parent = pai
	return p
end

local pasta = Instance.new("Folder")
pasta.Name, pasta.Parent = "Bichos", lab

local FALAS = {
	Rato = { "Sniff... isso aqui cheira a experimento.", "Ninguém viu nada.", "Aquele queijo estava brilhando.", "Eu moro aqui há mais tempo que vocês." },
	Tartaruga = { "Calma... pressa estraga a ciência.", "Já vi três cientistas desistirem.", "Minha casa é melhor que este laboratório.", "Deixe o Elias em paz." },
}
local ESPECIAL = { Rato = { "farejar", "cocar" }, Tartaruga = { "esconder", "levantar" } }

local function criar(especie, inicio, velocidade)
	local modelo = Instance.new("Model")
	modelo.Name = especie
	local partes = {}
	for _, j in Dados.esqueleto[especie] do
		for nome, medida in Dados.pecas do
			local bicho, junta, tom = table.unpack(string.split(nome, "-"))
			if bicho == especie and junta == j[1] then
				local p = peca(nome, CORES[especie][tonumber(tom)], M.SmoothPlastic, modelo)
				table.insert(partes, { p = p, junta = junta, centro = medida[2] })
				if junta == "Cabeca" and tom == "1" then
					modelo.PrimaryPart = p
					p:SetAttribute("Fala", true)
				end
			end
		end
	end
	modelo.Parent = pasta
	if especie == "Rato" then CollectionService:AddTag(modelo, "Rato") end

	local pos, giro, alvo = inicio, 0, nil
	local anim, desde, proxima = "andar", os.clock(), os.clock() + math.random(4, 8)
	local fala = os.clock() + math.random(3, 9)
	local conexao
	conexao = RunService.Heartbeat:Connect(function(dt)
		-- morto ou levado pelo arsenal: nasce outro depois
		if modelo.Parent ~= pasta or modelo:GetAttribute("Morto") then
			conexao:Disconnect()
			task.delay(12, criar, especie, inicio, velocidade)
			return
		end
		local agora = os.clock()
		local clip = Dados.anim[especie][anim]
		if anim ~= "andar" and agora - desde > clip.dur then
			anim, desde, proxima = "andar", agora, agora + math.random(5, 10)
		elseif anim == "andar" and agora > proxima then
			anim, desde = ESPECIAL[especie][math.random(2)], agora
		end
		if agora > fala then
			fala = agora + math.random(9, 18)
			Balao.Falar(modelo.PrimaryPart, FALAS[especie][math.random(#FALAS[especie])])
		end

		if anim == "andar" then
			if not alvo or (alvo - pos).Magnitude < 1 then
				alvo = V(O.X + math.random(7, 25), inicio.Y, O.Z + math.random(8, 100))
			end
			local d = alvo - pos
			local erro = (math.atan2(-d.X, -d.Z) - giro + math.pi) % (2 * math.pi) - math.pi
			giro += math.clamp(erro, -3 * dt, 3 * dt)
			if math.abs(erro) < 0.6 then
				pos += CFrame.Angles(0, giro, 0).LookVector * velocidade * dt
			end
		end

		clip = Dados.anim[especie][anim]
		local t = agora - desde
		if anim == "andar" then t %= clip.dur end
		local f = math.min(t, clip.dur) * 20
		local i = math.floor(f)
		local juntas = { [""] = CFrame.new(pos) * CFrame.Angles(0, giro, 0) }
		for _, j in Dados.esqueleto[especie] do
			local q = clip.juntas[j[1]]
			local function cf(k) return CFrame.new(k[4], k[5], k[6]) * CFrame.Angles(math.rad(k[1]), math.rad(k[2]), math.rad(k[3])) end
			local quadro = cf(q[math.min(i + 1, #q)]):Lerp(cf(q[math.min(i + 2, #q)]), f - i)
			juntas[j[1]] = juntas[j[2]] * CFrame.new(j[3]) * quadro
		end
		local lista, cframes = {}, {}
		for _, info in partes do
			table.insert(lista, info.p)
			table.insert(cframes, juntas[info.junta] * CFrame.new(info.centro))
		end
		workspace:BulkMoveTo(lista, cframes, Enum.BulkMoveMode.FireCFrameChanged)
	end)
end

-- arsenal na parede da entrada
local function arsenal()
	local modelo = Instance.new("Model")
	modelo.Name = "ArsenalAntiPragas"
	local base = O + V(9, 0.2, 1.4)
	local function montar(junta, pos)
		local primeira
		for nome, medida in Dados.pecas do
			local bicho, j, tom = table.unpack(string.split(nome, "-"))
			if bicho == "Arsenal" and j == junta then
				local p = peca(nome, CORES.Arsenal[tonumber(tom)], tom == "2" and M.Neon or M.Metal, modelo)
				p.Position = base + pos + medida[2]
				primeira = primeira or p
			end
		end
		return primeira
	end
	montar("Rack", V(0, 0, 0))
	for item, info in { Spray = { "Spray", V(-2, 4.8, 0.4), "Spray Anti-Guabiru" }, Estilingue = { "Estilingue", V(2, 4.9, 0.4), "Estilingue" } } do
		local alvo = montar(info[1], info[2])
		local prompt = Instance.new("ProximityPrompt")
		prompt.Name, prompt.ActionText, prompt.ObjectText = "PromptArsenal", "Pegar", info[3]
		prompt.MaxActivationDistance, prompt.RequiresLineOfSight = 9, false
		prompt:SetAttribute("Item", item)
		prompt.Parent = alvo
		local luz = Instance.new("PointLight")
		luz.Color, luz.Range, luz.Brightness, luz.Parent = C(120, 255, 160), 7, 1, alvo
	end
	modelo.Parent = lab
end

arsenal()
criar("Rato", V(O.X + 18, O.Y, O.Z + 20), 3.5)
criar("Tartaruga", V(O.X + 12, O.Y, O.Z + 40), 1.6)
