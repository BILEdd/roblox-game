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

local function bola(pos, tam, cor, forma)
	local p = Instance.new("Part")
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	p.Material, p.Color, p.Size, p.Position = Enum.Material.Neon, cor, tam, pos
	p.Shape = forma or Enum.PartType.Ball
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
			local anel = bola(centro - V(0, 2.5, 0), V(0.12, 8, 8), cor2, Enum.PartType.Cylinder)
			anel.CFrame = CFrame.new(anel.Position) * CFrame.Angles(0, 0, rad(90))
			anel.Transparency = 0.7
			animar(anel, 0.9, { Position = centro + V(0, 4, 0), Size = V(0.12, 2, 2), Transparency = 1 })
		end)
	end
end

local function revelar(centro, cor1, cor2)
	local clarao = bola(centro, Vector3.one, Color3.new(1, 1, 1))
	animar(clarao, 0.5, { Size = Vector3.one * 14, Transparency = 1 })
	local onda = bola(centro - V(0, 2.5, 0), V(0.3, 2, 2), cor1, Enum.PartType.Cylinder)
	onda.CFrame = CFrame.new(onda.Position) * CFrame.Angles(0, 0, rad(90))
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

local vistos = setmetatable({}, { __mode = "k" })

RunService.Stepped:Connect(function()
	local agora = workspace:GetServerTimeNow()
	for _, dummy in CollectionService:GetTagged("Cobaia") do
		local raiz = dummy:FindFirstChild("HumanoidRootPart")
		if not raiz or not dummy:IsDescendantOf(workspace) then continue end
		local estado = vistos[dummy] or {}
		vistos[dummy] = estado

		for nome, efeito in { FxCarga = carga, FxRevelar = revelar } do
			local quando = dummy:GetAttribute(nome)
			if quando and estado[nome] ~= quando then
				estado[nome] = quando
				if agora - quando < 2 then
					efeito(raiz.Position, dummy:GetAttribute("Cor1") or Color3.fromRGB(80, 200, 255),
						dummy:GetAttribute("Cor2") or Color3.fromRGB(190, 90, 255))
				end
			end
		end

		local pose = POSES[dummy:GetAttribute("Pose") or ""]
		if not pose then continue end
		local juntas = pose(math.max(0, agora - (dummy:GetAttribute("PoseInicio") or agora)), dummy:GetScale())
		for _, m in dummy:GetDescendants() do
			if m:IsA("Motor6D") or m:IsA("AnimationConstraint") then
				m.Transform = juntas[m.Name] or CFrame.identity
			end
		end
	end
end)

RunService:BindToRenderStep("TremorTransformacao", Enum.RenderPriority.Camera.Value + 2, function(dt)
	if tremor <= 0 then return end
	tremor -= dt
	local f = math.max(tremor, 0) * 0.8
	local camera = workspace.CurrentCamera
	camera.CFrame *= CFrame.new((math.random() - 0.5) * f, (math.random() - 0.5) * f, 0)
end)
