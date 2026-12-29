-- LocalScript: animações nas juntas do Dummy e efeitos de transformação
local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")

local V, sin, abs, rad = Vector3.new, math.sin, math.abs, math.rad
local function A(x, y, z) return CFrame.Angles(rad(x), rad(y or 0), rad(z or 0)) end

--[[ POSES: cada função recebe o tempo (s) e o tamanho do Dummy e devolve as juntas.
     Ombro: X+ levanta o braço à frente; Z abre para o lado. Cintura/pescoço: X- inclina à frente. ]]
local POSES = {}

POSES.Transformando = function(t, s)
	local k = math.min(t / 2.2, 1)
	local j = function(f) return math.noise(t * 18, f) * 50 * k end
	return {
		Root = CFrame.new(0, k * 2.5 * s, 0) * A(j(1) * 0.2, k * k * 720, j(2) * 0.2),
		Waist = A(25 * k + j(3) * 0.3), Neck = A(35 * k + j(4)),
		LeftShoulder = A(j(5), 0, -110 * k), RightShoulder = A(j(6), 0, 110 * k),
		LeftElbow = A(30 + j(7)), RightElbow = A(30 + j(8)),
		LeftHip = A(j(9) * 0.6, 0, -15 * k), RightHip = A(j(10) * 0.6, 0, 15 * k),
		LeftKnee = A(-40 * k), RightKnee = A(-25 * k),
	}
end

POSES.Rugido = function(t)
	local abre = math.min(t * 4, 1)
	local treme = sin(t * 40) * 3
	return {
		Waist = A(18 * abre + treme * 0.5), Neck = A(30 * abre + treme),
		LeftShoulder = A(-20, 0, -80 * abre - treme), RightShoulder = A(-20, 0, 80 * abre + treme),
		LeftElbow = A(75 * abre), RightElbow = A(75 * abre),
		LeftHip = A(0, 0, -12 * abre), RightHip = A(0, 0, 12 * abre),
	}
end

POSES.Zumbi = function(t)
	local p = sin(t * 2.5)
	return {
		Root = CFrame.new(0, abs(p) * -0.1, 0) * A(0, 0, p * 5),
		Waist = A(-14, p * 8), Neck = A(8, 0, 22 + sin(t * 1.3) * 8),
		LeftShoulder = A(85 + p * 8), RightShoulder = A(95 - p * 8), LeftElbow = A(10), RightElbow = A(18),
		LeftHip = A(p * 28), RightHip = A(-p * 28),
		LeftKnee = A(-math.max(0, -p) * 45), RightKnee = A(-math.max(0, p) * 45),
	}
end

POSES["Robô"] = function(t)
	local passo = math.floor(t * 2.5) % 4
	return {
		Waist = A(0, ({ -35, 0, 35, 0 })[passo + 1]), Neck = A(0, ({ 0, 45, 0, -45 })[passo + 1]),
		LeftShoulder = A(passo < 2 and 90 or 0), RightShoulder = A(passo < 2 and 0 or 90),
		LeftElbow = A(90), RightElbow = A(90),
	}
end

POSES["Vitória"] = function(t, s)
	local pulo = abs(sin(t * 5))
	return {
		Root = CFrame.new(0, pulo * 1.2 * s, 0),
		Neck = A(20), LeftShoulder = A(0, 0, -155 - pulo * 15), RightShoulder = A(0, 0, 155 + pulo * 15),
		LeftElbow = A(20 * pulo), RightElbow = A(20 * pulo),
		LeftHip = A(30 * pulo), RightHip = A(30 * pulo), LeftKnee = A(-60 * pulo), RightKnee = A(-60 * pulo),
	}
end

POSES.Polichinelo = function(t, s)
	local k = (1 - math.cos(t * 7)) / 2
	return {
		Root = CFrame.new(0, abs(sin(t * 7)) * 0.6 * s, 0),
		LeftShoulder = A(0, 0, -165 * k), RightShoulder = A(0, 0, 165 * k),
		LeftHip = A(0, 0, -22 * k), RightHip = A(0, 0, 22 * k),
	}
end

POSES.Luta = function(t, s)
	local e = math.max(0, sin(t * 8)) ^ 3
	local d = math.max(0, -sin(t * 8)) ^ 3
	return {
		Root = CFrame.new(0, (abs(sin(t * 8)) * 0.15 - 0.2) * s, 0),
		Waist = A(-8, (d - e) * 30), Neck = A(-5),
		LeftShoulder = A(45 + 50 * e), RightShoulder = A(45 + 50 * d),
		LeftElbow = A(120 - 115 * e), RightElbow = A(120 - 115 * d),
		LeftHip = A(18, 0, -8), RightHip = A(-12, 0, 8), LeftKnee = A(-28), RightKnee = A(-18),
	}
end

POSES.Desmaio = function(t, s)
	local k = math.clamp(t / 1.2, 0, 1) ^ 2
	return {
		Root = CFrame.new(0, -2.1 * s * k, 0) * A(88 * k),
		Neck = A(10 * k, 30 * k), LeftShoulder = A(0, 0, -65 * k), RightShoulder = A(0, 0, 40 * k),
		LeftKnee = A(-35 * sin(k * math.pi)), RightKnee = A(-50 * sin(k * math.pi)),
	}
end

POSES.Flutuar = function(t, s)
	local p = sin(t * 1.8)
	return {
		Root = CFrame.new(0, (1.8 + p * 0.5) * s, 0) * A(0, t * 25),
		Waist = A(6), Neck = A(15 + p * 4),
		LeftShoulder = A(10, 0, -45 - p * 8), RightShoulder = A(10, 0, 45 + p * 8),
		LeftHip = A(12 + p * 6), RightHip = A(-5 - p * 6), LeftKnee = A(-35), RightKnee = A(-12),
	}
end

local function passos(t, ritmo, forca)
	local p = sin(t * ritmo)
	return {
		Root = CFrame.new(0, abs(p) * 0.15 * forca, 0),
		Waist = A(-8 * forca, p * 6), Neck = A(3, -p * 4),
		LeftShoulder = A(-p * 35 * forca), RightShoulder = A(p * 35 * forca),
		LeftElbow = A(15 + 35 * (forca - 0.5)), RightElbow = A(15 + 35 * (forca - 0.5)),
		LeftHip = A(p * 32 * forca), RightHip = A(-p * 32 * forca),
		LeftKnee = A(-math.max(0, math.cos(t * ritmo)) * 55 * forca),
		RightKnee = A(-math.max(0, -math.cos(t * ritmo)) * 55 * forca),
	}
end

POSES.Andando = function(t) return passos(t, 7, 0.8) end

POSES.Correndo = function(t)
	local j = passos(t, 12, 1.3)
	j.Neck = A(5, sin(t * 3) * 55) -- olha para trás assustado
	return j
end

POSES.Respirando = function(t)
	local r = sin(t * 2)
	return {
		Waist = A(r * 2), Neck = A(-r * 1.5, sin(t * 0.6) * 12),
		LeftShoulder = A(2, 0, -4 - r * 2), RightShoulder = A(2, 0, 4 + r * 2),
		LeftElbow = A(8), RightElbow = A(8),
	}
end

POSES.Olhando = function(t)
	local o = sin(t * 1.6)
	return {
		Waist = A(0, o * 18), Neck = A(sin(t * 0.9) * 10, o * 50),
		LeftElbow = A(10), RightElbow = A(70), RightShoulder = A(35),
	}
end

POSES.Medo = function(t, s)
	local tr = math.noise(t * 22, 0) * 8
	local k = math.min(t * 3, 1)
	return {
		Root = CFrame.new(0, -0.7 * s * k, 0),
		Waist = A(-28 * k + tr * 0.4), Neck = A(-10 * k + tr, sin(t * 2) * 15),
		LeftShoulder = A(120 * k + tr, 0, 15), RightShoulder = A(120 * k - tr, 0, -15),
		LeftElbow = A(95 * k), RightElbow = A(95 * k),
		LeftHip = A(48 * k), RightHip = A(40 * k), LeftKnee = A(-78 * k + tr), RightKnee = A(-70 * k - tr),
	}
end

POSES.Assustado = function(t, s)
	local pulo = math.max(0, sin(math.min(t * 5, math.pi)))
	local k = math.min(t * 6, 1)
	local tr = math.noise(t * 25, 3) * 6
	return {
		Root = CFrame.new(0, pulo * 0.9 * s, 0.4 * k * s),
		Waist = A(14 * k + tr), Neck = A(12 * k, tr),
		LeftShoulder = A(65 * k, 0, -40 * k + tr), RightShoulder = A(65 * k, 0, 40 * k - tr),
		LeftElbow = A(60 * k), RightElbow = A(60 * k),
		LeftHip = A(-10 * k), RightHip = A(20 * k), RightKnee = A(-30 * k),
	}
end

POSES.Examinar = function(t)
	local v = sin(t * 2.2)
	local tr = math.noise(t * 14, 6) * 6
	return {
		Waist = A(-6), Neck = A(-32, v * 25),
		LeftShoulder = A(55 + v * 12 + tr, 0, 8), RightShoulder = A(55 - v * 12 - tr, 0, -8),
		LeftElbow = A(80), RightElbow = A(80),
	}
end

-- variações de espera
POSES.Alongar = function(t)
	local k = sin(math.clamp(t / 3, 0, 1) * math.pi)
	return {
		Waist = A(10 * k), Neck = A(18 * k),
		LeftShoulder = A(0, 0, -150 * k), RightShoulder = A(0, 0, 150 * k),
		LeftElbow = A(25 * k), RightElbow = A(25 * k),
	}
end

POSES.Pensando = function(t)
	return {
		Waist = A(-4, sin(t * 0.5) * 6), Neck = A(-14, sin(t * 0.7) * 12, 6),
		RightShoulder = A(55, 0, -18), RightElbow = A(115 + sin(t * 3) * 4),
		LeftShoulder = A(30, 0, 22), LeftElbow = A(95),
	}
end

-- reação enquanto a seringa esvazia
POSES.Injetado = function(t)
	local tr = math.noise(t * 20, 9) * 7
	local k = math.min(t * 3, 1)
	return {
		Waist = A(-12 * k + tr * 0.5, -15 * k), Neck = A(-18 * k, 35 * k + tr),
		LeftShoulder = A(20, 0, -75 * k + tr), LeftElbow = A(20),
		RightShoulder = A(75 * k + tr, 0, -30 * k), RightElbow = A(105 * k),
		LeftKnee = A(-18 * k + tr), RightKnee = A(-26 * k - tr),
		LeftHip = A(10 * k), RightHip = A(14 * k),
	}
end

-- recuperação depois da transformação
POSES.Ofegante = function(t)
	local f = sin(t * 6)
	return {
		Waist = A(-32 + f * 5), Neck = A(-6 - f * 4, sin(t * 0.8) * 10),
		LeftShoulder = A(38 + f * 3, 0, -10), RightShoulder = A(38 + f * 3, 0, 10),
		LeftElbow = A(25), RightElbow = A(25),
		LeftHip = A(30), RightHip = A(30), LeftKnee = A(-42 - f * 3), RightKnee = A(-42 - f * 3),
	}
end

-- infecção por parasita
POSES.Cambalear = function(t)
	local b = sin(t * 5)
	local k = math.min(t * 3, 1)
	return {
		Root = CFrame.new(b * 0.35, -0.2 * k, sin(t * 3) * 0.3) * A(0, 0, b * 9),
		Waist = A(-20 * k + sin(t * 9) * 6, b * 15), Neck = A(-25 * k, sin(t * 7) * 30),
		LeftShoulder = A(55 * k, 0, 25), LeftElbow = A(115 * k),
		RightShoulder = A(60 * k, 0, -25), RightElbow = A(110 * k),
		LeftHip = A(b * 22), RightHip = A(-b * 22),
		LeftKnee = A(-20 - math.max(0, b) * 35), RightKnee = A(-20 - math.max(0, -b) * 35),
	}
end

POSES.Ajoelhar = function(t, s)
	local k = math.clamp(t / 0.9, 0, 1)
	k = k * k
	local f = sin(t * 7)
	return {
		Root = CFrame.new(0, -1.15 * s * k, 0),
		Waist = A((-30 + f * 6) * k), Neck = A((-25 - f * 4) * k),
		LeftShoulder = A(50 * k, 0, 15), RightShoulder = A(50 * k, 0, -15),
		LeftElbow = A(90 * k), RightElbow = A(90 * k),
		LeftHip = A(8 * k), RightHip = A(8 * k), LeftKnee = A(-100 * k), RightKnee = A(-100 * k),
	}
end

POSES.Convulsao = function(t, s)
	local forca = math.min(0.4 + t / 2, 1.3)
	local j = function(f) return math.noise(t * 11, f) * 70 * forca end
	return {
		Root = CFrame.new(j(1) / 200, -1.15 * s + abs(j(2)) / 150, 0) * A(j(3) * 0.2, j(4) * 0.2, j(5) * 0.3),
		Waist = A(25 * sin(t * 6) + j(6) * 0.5, j(7)), Neck = A(j(8), j(9)),
		LeftShoulder = A(j(10), 0, -60 + j(11)), RightShoulder = A(j(12), 0, 60 + j(13)),
		LeftElbow = A(60 + j(14)), RightElbow = A(60 + j(15)),
		LeftHip = A(8), RightHip = A(8), LeftKnee = A(-100), RightKnee = A(-100),
	}
end

POSES.Infectado = function(t)
	local p = sin(t * 2)
	local espasmo = math.max(0, math.noise(t * 2, 5) - 0.25) * 90
	return {
		Root = CFrame.new(0, -0.35 + p * 0.08, 0),
		Waist = A(-25 + p * 4, p * 8), Neck = A(10, espasmo, 25 + espasmo * 0.5),
		LeftShoulder = A(15 + p * 6, 0, -20), RightShoulder = A(25 - p * 6, 0, 18 + espasmo),
		LeftElbow = A(30), RightElbow = A(45 + espasmo),
		LeftHip = A(22, 0, -10), RightHip = A(14, 0, 10), LeftKnee = A(-38), RightKnee = A(-28),
	}
end

-- a tela perde a cor durante a transformação (só para quem está perto)
local function choque(centro)
	if (workspace.CurrentCamera.CFrame.Position - centro).Magnitude > 60 then return end
	local cor = Instance.new("ColorCorrectionEffect")
	cor.Parent = game:GetService("Lighting")
	TweenService:Create(cor, TweenInfo.new(1.8), { Saturation = -1, Contrast = 0.25 }):Play()
	task.delay(4, function()
		TweenService:Create(cor, TweenInfo.new(1), { Saturation = 0, Contrast = 0 }):Play()
		Debris:AddItem(cor, 1.1)
	end)
end

-- animações feitas no Blender substituem as antigas de mesmo nome
for nome, clip in require(script.Parent:WaitForChild("Clips")) do
	POSES[nome] = function(t, s)
		local f = (clip.loop and t % clip.dur or math.min(t, clip.dur)) * 20
		local i = math.floor(f)
		local saida = {}
		for junta, q in clip.juntas do
			local a = q[math.min(i + 1, #q)]
			local b = q[math.min(i + 2, #q)]
			local function cf(k) return CFrame.new(k[4] * s, k[5] * s, k[6] * s) * A(k[1], k[2], k[3]) end
			saida[junta] = cf(a):Lerp(cf(b), f - i)
		end
		return saida
	end
end

local function bola(pos, tam, cor, forma)
	local p = Instance.new("Part")
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	p.Material, p.Color, p.Size, p.Position = Enum.Material.Neon, cor, tam, pos
	p.Shape, p.Material = forma or Enum.PartType.Block, Enum.Material.Neon
	p.Parent = workspace
	Debris:AddItem(p, 4)
	return p
end

local function animar(p, tempo, alvo)
	TweenService:Create(p, TweenInfo.new(tempo, Enum.EasingStyle.Quad), alvo):Play()
end

local tremor = 0
local function carga(centro, cor1, cor2)
	local luz = bola(centro, V(0.2, 0.2, 0.2), cor1)
	luz.Transparency = 1
	local l = Instance.new("PointLight")
	l.Color, l.Range, l.Brightness, l.Parent = cor1, 8, 0, luz
	animar(l, 2.2, { Range = 30, Brightness = 5 })
	for i = 1, 16 do -- orbes em espiral que se fecham sobre a cobaia
		local orbe = bola(centro, Vector3.one * 0.35, i % 2 == 0 and cor1 or cor2)
		task.spawn(function()
			local inicio = os.clock()
			while orbe.Parent do
				local k = (os.clock() - inicio) / 2.2
				if k >= 1 then break end
				local ang = i / 16 * math.pi * 2 + k * k * 18
				local r = 5 * (1 - k) + 0.6
				orbe.Position = centro + V(math.cos(ang) * r, -2.5 + ((i / 16 + k * 2) % 1) * 7, sin(ang) * r)
				RunService.RenderStepped:Wait()
			end
			orbe:Destroy()
		end)
	end
	for i = 0, 3 do -- anéis que sobem
		task.delay(i * 0.45, function()
			local anel = bola(centro - V(0, 2.5, 0), V(0.12, 8, 8), cor2, Enum.PartType.Block)
			anel.CFrame = CFrame.new(anel.Position) * CFrame.Angles(0, rad(45), rad(90))
			anel.Transparency = 0.7
			animar(anel, 0.9, { Position = centro + V(0, 4, 0), Size = V(0.12, 2, 2), Transparency = 1 })
		end)
	end
end

local function revelar(centro, cor1, cor2)
	local clarao = bola(centro, Vector3.one, Color3.new(1, 1, 1))
	animar(clarao, 0.5, { Size = Vector3.one * 14, Transparency = 1 })
	local onda = bola(centro - V(0, 2.5, 0), V(0.3, 2, 2), cor1, Enum.PartType.Block)
	onda.CFrame = CFrame.new(onda.Position) * CFrame.Angles(0, rad(45), rad(90))
	animar(onda, 0.8, { Size = V(0.1, 22, 22), Transparency = 1 })
	for i = 1, 30 do
		local estilhaco = bola(centro, V(0.2, 0.2, 0.9), i % 2 == 0 and cor1 or cor2, Enum.PartType.Block)
		local direcao = Random.new():NextUnitVector()
		estilhaco.CFrame = CFrame.lookAt(centro, centro + direcao)
		animar(estilhaco, 0.8, { Position = centro + direcao * 9, Transparency = 1, Size = V(0.05, 0.05, 0.2) })
	end
	local camera = workspace.CurrentCamera
	if (camera.CFrame.Position - centro).Magnitude < 60 then tremor = 0.5 end
end

-- poses bruscas entram mais depressa
local RAPIDAS = { Assustado = 0.12, Transformando = 0.2, Rugido = 0.15, Desmaio = 0.1 }

local vistos = setmetatable({}, { __mode = "k" })

RunService.Stepped:Connect(function()
	local agora = workspace:GetServerTimeNow()
	for _, dummy in CollectionService:GetTagged("Cobaia") do
		local raiz = dummy:FindFirstChild("HumanoidRootPart")
		if not raiz or not dummy:IsDescendantOf(workspace) then continue end
		local estado = vistos[dummy] or {}
		vistos[dummy] = estado

		for nome, efeito in { FxCarga = carga, FxRevelar = revelar, FxParasita = choque,
			FxTremor = function(centro) if (workspace.CurrentCamera.CFrame.Position - centro).Magnitude < 45 then tremor = 0.6 end end } do
			local quando = dummy:GetAttribute(nome)
			if quando and estado[nome] ~= quando then
				estado[nome] = quando
				if agora - quando < 2 then
					efeito(raiz.Position, dummy:GetAttribute("Cor1") or Color3.fromRGB(80, 200, 255),
						dummy:GetAttribute("Cor2") or Color3.fromRGB(190, 90, 255))
				end
			end
		end

		-- longe da câmera não vale a pena calcular
		if (workspace.CurrentCamera.CFrame.Position - raiz.Position).Magnitude > 160 then continue end

		local nome = dummy:GetAttribute("Pose") or ""
		local pose = POSES[nome]
		if estado.nome ~= nome then -- troca de pose: parte de onde o corpo está
			estado.nome, estado.desde, estado.origem = nome, os.clock(), table.clone(estado.ultimo or {})
		end
		local mistura = math.clamp((os.clock() - estado.desde) / (RAPIDAS[nome] or 0.35), 0, 1)
		mistura = mistura * mistura * (3 - 2 * mistura)
		if not pose and (mistura >= 1 or not next(estado.origem)) then
			estado.ultimo = nil -- o Animator do Roblox assume sozinho
			continue
		end

		estado.fase = estado.fase or math.random() * 6
		-- animação contínua, a cada quadro
		local tempo = math.max(0, agora - (dummy:GetAttribute("PoseInicio") or agora))
		local juntas = pose and pose(tempo, dummy:GetScale())
		local folego = math.sin((os.clock() + estado.fase) * 2.1)
		local ultimo = {}
		for _, m in dummy:GetDescendants() do
			if m:IsA("Motor6D") or m:IsA("AnimationConstraint") then
				local alvo = m.Transform
				if juntas then
					alvo = juntas[m.Name] or CFrame.identity
					if nome ~= "Desmaio" and nome ~= "Dormir" then -- respiração discreta por cima de qualquer pose
						if m.Name == "Waist" then alvo *= A(folego * 1.2) end
						if m.Name == "Neck" then alvo *= A(-folego * 0.8) end
					end
				end
				local de = estado.origem[m.Name]
				if de and mistura < 1 then alvo = de:Lerp(alvo, mistura) end
				m.Transform = alvo
				ultimo[m.Name] = alvo
			end
		end
		estado.ultimo = ultimo
	end
end)

RunService:BindToRenderStep("TremorTransformacao", Enum.RenderPriority.Camera.Value + 2, function(dt)
	if tremor <= 0 then return end
	tremor -= dt
	local f = math.max(tremor, 0) * 0.8
	local camera = workspace.CurrentCamera
	camera.CFrame *= CFrame.new((math.random() - 0.5) * f, (math.random() - 0.5) * f, 0)
end)
