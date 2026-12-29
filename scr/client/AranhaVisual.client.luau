-- LocalScript: desenha e anima a aranha-golias (só visual; dano e IA ficam no servidor)
local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")

local C, V, M = Color3.fromRGB, Vector3.new, Enum.Material
local PELO, PELO2, PELE = C(62, 40, 28), C(110, 76, 52), C(34, 22, 18)
local CARNE, VEIA, PRESA, OLHO = C(112, 38, 36), C(170, 20, 24), C(18, 10, 8), C(255, 60, 30)
local aranhas = {}

local function peca(pasta, cor, material, forma)
	local p = Instance.new("Part")
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
	p.Color, p.Material = cor, material
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	if forma then
		local m = Instance.new("SpecialMesh")
		m.MeshType, m.Parent = Enum.MeshType.Brick, p
	end
	p.Parent = pasta
	return p
end

local function emissor(pai, cor, tamanho, vida, vel, acel)
	local e = Instance.new("ParticleEmitter")
	e.Texture = "rbxasset://textures/particles/smoke_main.dds"
	e.Color, e.Size = ColorSequence.new(cor), NumberSequence.new(tamanho, 0)
	e.Lifetime, e.Speed = NumberRange.new(vida), NumberRange.new(vel)
	e.SpreadAngle, e.Acceleration = Vector2.new(60, 60), V(0, acel, 0)
	e.Enabled, e.Parent = false, pai
	return e
end

local function criar(model)
	local raiz = model:WaitForChild("Raiz")
	local area = model:WaitForChild("Area").Value
	local pasta = Instance.new("Folder")
	pasta.Name, pasta.Parent = "VisualAranha", workspace
	local rng = Random.new(7)
	local a = { model = model, raiz = raiz, pasta = pasta, cf = raiz.CFrame, corpo = {}, pernas = {} }

	a.params = RaycastParams.new()
	a.params.FilterType = Enum.RaycastFilterType.Include
	a.params.FilterDescendantsInstances = { area }

	-- pos/tam em unidades de escala 1; -Z é a frente
	local function corpo(pos, tam, cor, material, opc)
		opc = opc or {}
		opc.p = peca(pasta, cor, material, opc.forma or Enum.MeshType.Sphere)
		opc.pos, opc.tam, opc.cor = pos, tam, cor
		table.insert(a.corpo, opc)
		return opc.p
	end

	corpo(V(0, 0, -0.45), V(1.25, 0.65, 1.45), PELO, M.Fabric, { alvo = PELE }) -- cefalotórax
	corpo(V(0, 0.05, 0.3), V(0.45, 0.4, 0.5), PELE, M.Fabric) -- pedicelo
	local abdomen = corpo(V(0, 0.25, 1.15), V(1.45, 1.15, 1.75), PELO, M.Fabric, { pulsa = true })
	corpo(V(0, 0.75, 1.3), V(0.75, 0.3, 0.9), CARNE, M.Slate, { mut = true, pulsa = true }) -- falha sem pelos
	for _ = 1, 70 do -- cerdas
		local u = rng:NextUnitVector()
		if u.Y < -0.2 then u = V(u.X, -u.Y, u.Z) end
		local base = V(u.X * 0.7, 0.25 + u.Y * 0.55, 1.15 + u.Z * 0.85)
		corpo(base + u * 0.14, V(0.025, 0.025, 0.38), PELO2, M.Fabric,
			{ forma = Enum.MeshType.Brick, rot = CFrame.lookAt(Vector3.zero, u).Rotation })
	end
	for _, l in { -1, 1 } do
		corpo(V(l * 0.24, -0.08, -1.25), V(0.42, 0.5, 0.7), PELO, M.Fabric) -- quelíceras
		corpo(V(l * 0.24, -0.5, -1.55), V(0.13, 0.62, 0.17), PRESA, M.SmoothPlastic,
			{ presa = true, forma = Enum.MeshType.Sphere })
		for i = 0, 3 do -- 8 olhos agrupados
			corpo(V(l * (0.05 + (i % 2) * 0.12), 0.36 - (i // 2) * 0.05, -0.98 - (i // 2) * 0.1),
				Vector3.one * (i == 0 and 0.11 or 0.075), PRESA, M.Glass, { olho = true })
		end
	end
	for _ = 1, 9 do -- olhos mutantes, assimétricos
		corpo(V(rng:NextNumber(-0.45, 0.45), rng:NextNumber(0.2, 0.42), rng:NextNumber(-1, -0.3)),
			Vector3.one * rng:NextNumber(0.07, 0.19), OLHO, M.Neon, { mut = true })
	end
	for i = 1, 7 do -- esporões rompendo o abdômen
		local x = rng:NextNumber(-0.4, 0.4)
		corpo(V(x, 0.95, 0.5 + i * 0.18), V(0.12, rng:NextNumber(0.5, 1.1), 0.14), C(178, 160, 130), M.Slate,
			{ mut = true, rot = CFrame.Angles(math.rad(35), 0, -x) })
	end
	for _ = 1, 16 do -- veias inchadas
		local u = rng:NextUnitVector()
		corpo(V(u.X * 0.7, 0.25 + math.abs(u.Y) * 0.56, 1.15 + u.Z * 0.84), V(0.07, 0.05, 0.45), VEIA, M.Neon,
			{ mut = true, pulsa = true, rot = CFrame.lookAt(Vector3.zero, u).Rotation })
	end

	local function seg(larg, cor, material)
		return { p = peca(pasta, cor, material or M.Fabric), larg = larg, cor = cor }
	end
	local function perna(lado, z, ang, alcance, grupo, tipo)
		table.insert(a.pernas, {
			quadril = V(lado * 0.45, -0.05, z), grupo = grupo, tipo = tipo,
			descanso = V(lado * math.cos(ang) * alcance, 0, z - math.sin(ang) * alcance),
			segs = { seg(0.34, PELE), seg(0.3, PELO), seg(0.25, PELO), seg(0.18, PELO2), seg(0.15, PELE) },
		})
	end
	for _, l in { -1, 1 } do
		for i, d in { { -0.9, 50, 2.9 }, { -0.55, 16, 2.7 }, { -0.2, -18, 2.7 }, { 0.1, -52, 3.1 } } do
			perna(l, d[1], math.rad(d[2]), d[3], (i + (l > 0 and 1 or 0)) % 2)
		end
		perna(l, -1.05, math.rad(72), 1.9, l > 0 and 0 or 1, "palpo")
	end
	perna(1, 0.2, math.rad(5), 1.8, 0, "extra") -- membro deformado

	a.luz = Instance.new("PointLight")
	a.luz.Color, a.luz.Range, a.luz.Parent = VEIA, 10, abdomen
	a.pelos = emissor(abdomen, PELO2, 0.35, 1.6, 7, -3)
	a.baba = emissor(a.corpo[1].p, C(170, 190, 90), 0.18, 0.8, 1, -20)

	a.seringa = {
		agulha = peca(pasta, C(200, 205, 215), M.Metal),
		tubo = peca(pasta, C(200, 235, 255), M.Glass),
		soro = peca(pasta, C(120, 255, 60), M.Neon),
		embolo = peca(pasta, C(60, 66, 76), M.Metal),
	}
	a.seringa.tubo.Transparency = 0.55
	aranhas[model] = a
end

local function osso(s, p0, p1, larg, cor)
	local d = p1 - p0
	s.Size = V(larg, larg, d.Magnitude + larg * 0.4)
	s.CFrame = CFrame.lookAt(p0:Lerp(p1, 0.5), p1)
	s.Color = cor
end

local function seringa(a, fase, t, s)
	local ativa = fase == "Injetando"
	for _, p in a.seringa do p.Transparency = ativa and (p == a.seringa.tubo and 0.55 or 0) or 1 end
	if not ativa then return end
	local desce = math.clamp(t / 1.2, 0, 1)
	local aperta = math.clamp((t - 1.5) / 1.6, 0, 1)
	local ponta = a.cf:PointToWorldSpace(V(0, 0.6, 1.15) * s) + V(0, (1 - desce) * 8, 0)
	local function v(p, altura, tam)
		p.Size, p.CFrame = tam, CFrame.new(ponta + V(0, altura, 0))
	end
	v(a.seringa.agulha, 0.6, V(0.07, 1.2, 0.07))
	v(a.seringa.tubo, 2.2, V(0.6, 2, 0.6))
	v(a.seringa.soro, 1.2 + (1 - aperta), V(0.45, math.max(0.05, 2 * (1 - aperta)), 0.45))
	v(a.seringa.embolo, 3.4 - aperta * 1.6, V(0.8, 0.25, 0.8))
end

local function atualizar(a, dt)
	local model = a.model
	local fase, acao = model:GetAttribute("Fase"), model:GetAttribute("Acao")
	local agora = workspace:GetServerTimeNow()
	local t = agora - model:GetAttribute("Inicio")
	local ta = agora - model:GetAttribute("AcaoInicio")
	local clock = os.clock()
	local m = fase == "Mutante" and 1 or fase == "Mutando" and math.clamp(t / 5, 0, 1) or 0
	local s = 0.55 + 1.15 * m
	local convulsao = fase == "Mutando" and 1 or 0

	a.cf = a.cf:Lerp(a.raiz.CFrame, math.min(1, dt * 14))

	-- postura
	local altura, inclina = 0.85 + math.sin(clock * 2) * 0.04, 0
	if acao == "Ameaca" then
		altura, inclina = 1.15, math.rad(32) + math.sin(clock * 30) * 0.02 -- ergue o corpo e vibra
	elseif acao == "Bote" then
		altura = 0.8 + math.sin(math.clamp((ta - 0.6) / 0.6, 0, 1) * math.pi) * 1.6
	elseif acao == "Morder" then
		inclina = math.rad(18) - math.abs(math.sin(clock * 7)) * math.rad(35)
	elseif acao == "Pelos" then
		inclina = math.rad(-18)
	end
	local tremor = Vector3.new(math.noise(clock * 14, 0), math.noise(0, clock * 14), 0) * convulsao * 0.9
	local base = a.cf * CFrame.new((V(0, altura, 0) + tremor) * s)
		* CFrame.Angles(inclina + tremor.X, 0, tremor.Y)

	for _, c in a.corpo do
		local tam = c.tam * s
		if c.mut then tam *= math.max(m, 0.05) end
		if c.pulsa then tam *= 1 + math.sin(clock * (4 + 4 * m)) * (0.02 + 0.05 * m) end
		local pos = c.pos
		if c.presa then
			tam *= V(1, 1 + 0.7 * m, 1)
			pos += V(0, -0.2 * m, acao == "Morder" and -0.15 or 0)
		end
		c.p.Size = tam
		c.p.CFrame = base * CFrame.new(pos * s) * (c.rot or CFrame.identity)
		c.p.Transparency = c.mut and (m < 0.15 and 1 or 0) or 0
		if c.alvo then c.p.Color = c.cor:Lerp(c.alvo, m) end
		if c.olho then
			c.p.Color = c.cor:Lerp(OLHO, m)
			c.p.Material = m > 0.5 and M.Neon or M.Glass
		end
		if c.pulsa and c.cor == PELO then c.p.Color = c.cor:Lerp(C(48, 24, 20), m) end
	end

	for i, l in a.pernas do
		local extra = l.tipo == "extra"
		local quadril = base:PointToWorldSpace(l.quadril * s)
		local ideal = a.cf:PointToWorldSpace(l.descanso * s)
		local hit = workspace:Raycast(ideal + V(0, 3 * s, 0), V(0, -6 * s, 0), a.params)
		if hit then ideal = hit.Position end

		if not l.pe or (l.pe - ideal).Magnitude > 4 * s then l.pe = ideal end
		if l.passo then
			l.passo.k = math.min(1, l.passo.k + dt * (acao == "Bote" and 14 or 9))
			l.pe = l.passo.de:Lerp(ideal, l.passo.k) + V(0, math.sin(l.passo.k * math.pi) * 0.6 * s, 0)
			if l.passo.k >= 1 then l.passo = nil end
		elseif (l.pe - ideal).Magnitude > 0.65 * s and math.floor(clock * 9) % 2 == l.grupo then
			l.passo = { de = l.pe, k = 0 }
		end

		local pe = l.pe
		local frente = l.quadril.Z < -0.5
		if (acao == "Ameaca" and frente) then
			pe = base:PointToWorldSpace((l.descanso * 0.8 + V(0, 1.6 + math.sin(clock * 6 + i) * 0.25, -0.5)) * s)
		elseif acao == "Pelos" and i % 5 == 4 then -- patas traseiras raspam o abdômen
			pe = base:PointToWorldSpace(V(math.sign(l.quadril.X) * 0.7, 0.9, 1.2 + math.sin(clock * 35) * 0.4) * s)
		elseif extra then -- se contorce sozinho
			pe = base:PointToWorldSpace(V(1.5 + math.noise(clock * 3, 1), 0.9 + math.noise(clock * 4, 2), -0.4) * s)
		elseif convulsao > 0 or (math.noise(clock * 2, i * 9) > 0.45) then -- espasmos
			pe += V(0, math.abs(math.noise(clock * 12, i)) * s * (0.6 + convulsao), 0)
		end

		local fora = (pe - quadril) * V(1, 0, 1)
		fora = fora.Magnitude > 0.01 and fora.Unit or a.cf.RightVector
		local coxa = quadril + fora * 0.3 * s
		local joelho = coxa:Lerp(pe, 0.32) + V(0, 1.15 * s, 0)
		local patela = coxa:Lerp(pe, 0.52) + V(0, 1.05 * s, 0)
		local tarso = pe + V(0, 0.35 * s, 0) - fora * 0.1 * s
		local pontos = { quadril, coxa, joelho, patela, tarso, pe }
		local grossura = l.tipo == "palpo" and 0.8 or 1
		for n, sg in l.segs do
			local cor = sg.cor
			if (n == 2 and i % 3 == 0) or extra then cor = cor:Lerp(CARNE, m) end
			local larg = sg.larg * s * grossura
			if n == 2 then larg *= 1 + 0.35 * m end
			if extra then larg *= math.max(m, 0.05) sg.p.Transparency = m < 0.15 and 1 or 0 end
			osso(sg.p, pontos[n], pontos[n + 1], larg, cor)
		end
	end

	a.luz.Brightness = m * (1.2 + math.sin(clock * 5) * 0.6)
	a.pelos.Enabled = acao == "Pelos"
	a.pelos.Rate = 120
	a.baba.Enabled, a.baba.Rate = m > 0.8, acao == "Morder" and 25 or 5
	seringa(a, fase, t, s)
end

local function remover(model)
	if aranhas[model] then
		aranhas[model].pasta:Destroy()
		aranhas[model] = nil
	end
end

CollectionService:GetInstanceAddedSignal("AranhaGolias"):Connect(function(m) task.spawn(criar, m) end)
CollectionService:GetInstanceRemovedSignal("AranhaGolias"):Connect(remover)
for _, m in CollectionService:GetTagged("AranhaGolias") do task.spawn(criar, m) end

RunService.RenderStepped:Connect(function(dt)
	for model, a in aranhas do
		if model.Parent then atualizar(a, dt) else remover(model) end
	end
end)
