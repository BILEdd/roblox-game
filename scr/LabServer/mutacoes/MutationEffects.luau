-- ModuleScript: aplica o visual no Dummy (tudo fica dentro dele, então sai junto no reset)
local TweenService = game:GetService("TweenService")
local MutationEffects = {}

local TEXTURAS = {
	brilho = "rbxasset://textures/particles/sparkles_main.dds",
	fumaca = "rbxasset://textures/particles/smoke_main.dds",
	fogo = "rbxasset://textures/particles/fire_main.dds",
}

-- apoia os pés no chão, olhando para a direção dada
function MutationEffects.Apoiar(model, chao)
	model:PivotTo(chao)
	local cf, tam = model:GetBoundingBox()
	model:PivotTo(model:GetPivot() + Vector3.new(0, chao.Position.Y - (cf.Position.Y - tam.Y / 2), 0))
end

local function corpo(model)
	local lista = {}
	for _, p in model:GetChildren() do
		if p:IsA("BasePart") and p.Name ~= "HumanoidRootPart" then table.insert(lista, p) end
	end
	table.sort(lista, function(a, b) return a.Name < b.Name end)
	return lista
end

local function novaPeca(model, nome, tam, cf, cor, material)
	local p = Instance.new("Part")
	p.Name, p.Size, p.CFrame, p.Color, p.Material = nome, tam, cf, cor, material
	p.CanCollide, p.CanTouch, p.CanQuery, p.Massless = false, false, false, true
	p.Parent = model
	return p
end

local function soldar(model, base, nome, tam, offset, cor, material)
	local p = novaPeca(model, nome, tam, base.CFrame * offset, cor, material)
	local w = Instance.new("WeldConstraint")
	w.Part0, w.Part1, w.Parent = base, p, p
	return p
end

local function malha(p, tipo)
	local m = Instance.new("SpecialMesh")
	m.MeshType, m.Parent = tipo, p
end

function MutationEffects.Aplicar(model, res, chao)
	local raiz = model:FindFirstChild("HumanoidRootPart")
	local rng = Random.new()

	-- remove roupas e texturas que esconderiam o material
	for _, d in model:GetDescendants() do
		if d:IsA("Clothing") or d:IsA("ShirtGraphic") or d:IsA("BodyColors") or d:IsA("SurfaceAppearance") then
			d:Destroy()
		end
	end

	-- escala com transição
	local inicial = model:GetScale()
	for passo = 1, 20 do
		model:ScaleTo(inicial * (1 + (res.escala - 1) * passo / 20))
		MutationEffects.Apoiar(model, chao)
		task.wait(0.03)
	end

	local partes = corpo(model)
	local s = model:GetScale()
	local cor1 = res.cores[1] or Color3.fromRGB(255, 255, 255)
	local cor2 = res.cores[2] or cor1
	local transicao = TweenInfo.new(1)

	for i, p in partes do
		local n = #res.cores > 0 and (i - 1) % #res.cores + 1
		if n then
			if p:IsA("MeshPart") then p.TextureID = "" end
			p.Material = res.materiais[n] or p.Material
		end
		p.Reflectance = res.reflexo
		TweenService:Create(p, transicao, {
			Color = n and res.cores[n] or p.Color,
			Transparency = res.transparencia,
		}):Play()
	end

	for _, p in partes do
		for _, dedo in p:GetChildren() do
			if dedo.Name == "Dedo" then
				dedo.Color, dedo.Material, dedo.Transparency = cor1, res.materiais[1] or dedo.Material, res.transparencia
			end
		end
	end

	local tronco = model:FindFirstChild("UpperTorso") or model:FindFirstChild("Torso") or raiz
	local cabeca = model:FindFirstChild("Head") or tronco

	for _, q in res.particulas do
		local e = Instance.new("ParticleEmitter")
		e.Texture = TEXTURAS[q.tex]
		e.Color = ColorSequence.new(q.cor)
		e.Rate = q.rate / math.max(1, #res.particulas / 2)
		e.Lifetime = NumberRange.new(0.8, 1.6)
		e.Speed = NumberRange.new(0.5, 1.5)
		e.SpreadAngle = Vector2.new(180, 180)
		e.Acceleration = Vector3.new(0, q.subida, 0)
		e.Size = NumberSequence.new((q.tex == "brilho" and 0.35 or 1.2) * s, 0)
		e.Transparency = NumberSequence.new(0.2, 1)
		e.LightEmission = q.tex == "fumaca" and 0 or 0.8
		e.Parent = tronco
	end

	local luz = Instance.new("PointLight")
	luz.Color, luz.Range, luz.Brightness, luz.Parent = cor2, 12 * s, 1.5, tronco

	local tem = {}
	for _, nome in res.extras do tem[nome] = true end
	-- com os modelos do Blender, os enfeites antigos de blocos não são usados
	local comModelos = require(script.Parent.Modelos).Aplicar(model, res.ids)
	if comModelos then tem = { contorno = tem.contorno, fusao = tem.fusao } end
	local arcos, orbitas = {}, {}

	if tem.contorno then
		local h = Instance.new("Highlight")
		h.FillColor, h.OutlineColor, h.FillTransparency = cor1, cor2, 0.8
		h.DepthMode, h.Parent = Enum.HighlightDepthMode.Occluded, model
	end

	for i, p in partes do
		local t = p.Size
		if tem.cristais and i % 2 == 0 then
			local c = soldar(model, p, "Cristal", Vector3.new(0.3, 1.1, 0.3) * s,
				CFrame.new(rng:NextNumber(-t.X, t.X) / 2, t.Y / 2, t.Z / 2)
				* CFrame.Angles(math.rad(rng:NextNumber(20, 60)), 0, math.rad(rng:NextNumber(-40, 40))),
				cor2, Enum.Material.Glass)
			c.Transparency = 0.2
			malha(c, Enum.MeshType.Wedge)
		end
		if tem.bolhas and i % 2 == 1 then
			local d = rng:NextNumber(0.35, 0.75) * s
			local b = soldar(model, p, "Bolha", Vector3.one * d,
				CFrame.new(t.X / 2 * rng:NextNumber(-1, 1), t.Y / 2 * rng:NextNumber(-1, 1), -t.Z / 2),
				cor2, Enum.Material.SmoothPlastic)
			malha(b, Enum.MeshType.Sphere)
		end
		if tem.placas and i % 2 == 0 then
			soldar(model, p, "Placa", Vector3.new(t.X * 1.1, t.Y * 0.5, 0.15 * s),
				CFrame.new(0, 0, -t.Z / 2), cor1, res.materiais[1] or Enum.Material.Slate)
		end
		if tem.circuitos then
			soldar(model, p, "Circuito", Vector3.new(0.08 * s, t.Y * 0.9, 0.05 * s),
				CFrame.new(0, 0, -t.Z / 2 - 0.02), cor2, Enum.Material.Neon)
		end
	end
	if tem.faixas then
		for _, p in partes do
			local t = p.Size
			local voltas = math.max(2, math.floor(t.Y / (0.28 * s)))
			for n = 1, voltas do
				local y = -t.Y / 2 + (n - 0.5) * t.Y / voltas
				soldar(model, p, "Faixa", Vector3.new(t.X + 0.08 * s, 0.16 * s, t.Z + 0.08 * s),
					CFrame.new(0, y, 0) * CFrame.Angles(0, 0, math.rad(rng:NextNumber(-7, 7))),
					n % 2 == 0 and Color3.fromRGB(225, 212, 175) or Color3.fromRGB(168, 148, 108),
					Enum.Material.Fabric)
			end
		end
		-- olhos brilhantes e pontas soltas
		for _, lado in { -1, 1 } do
			soldar(model, cabeca, "Olho", Vector3.new(0.22, 0.12, 0.08) * s,
				CFrame.new(lado * 0.22 * s, 0.1 * s, -cabeca.Size.Z / 2 - 0.06 * s),
				Color3.fromRGB(255, 190, 40), Enum.Material.Neon)
			soldar(model, tronco, "PontaSolta", Vector3.new(0.18, 1.3, 0.05) * s,
				CFrame.new(lado * 0.6 * s, -0.9 * s, -tronco.Size.Z / 2 - 0.1 * s) * CFrame.Angles(0, 0, math.rad(12 * lado)),
				Color3.fromRGB(196, 178, 138), Enum.Material.Fabric)
		end
	end

	if tem.espinhos then
		for n = -1, 1 do
			soldar(model, tronco, "Espinho", Vector3.new(0.25, 0.9, 0.9) * s,
				CFrame.new(0, n * 0.55 * s, tronco.Size.Z / 2 + 0.35 * s), cor2, Enum.Material.Slate)
				.Shape = Enum.PartType.Wedge
		end
	end
	if tem.chifres then
		for _, lado in { -1, 1 } do
			local c = soldar(model, cabeca, "Chifre", Vector3.new(0.25, 1, 0.45) * s,
				CFrame.new(lado * 0.45 * s, cabeca.Size.Y / 2 + 0.3 * s, 0) * CFrame.Angles(0, 0, math.rad(-28 * lado)),
				Color3.fromRGB(60, 40, 35), Enum.Material.Slate)
			malha(c, Enum.MeshType.Wedge)
		end
	end
	if tem.nucleo then
		local n = soldar(model, tronco, "Nucleo", Vector3.one * 0.8 * s,
			CFrame.new(0, 0, -tronco.Size.Z / 2), cor2, Enum.Material.Neon)
		n.Shape = Enum.PartType.Ball
	end

	local function anexo(p)
		local a = Instance.new("Attachment")
		a.Parent = p
		return a
	end
	local function feixe(a0, a1, cor, largura)
		local b = Instance.new("Beam")
		b.Attachment0, b.Attachment1 = a0, a1
		b.Color = ColorSequence.new(cor)
		b.Width0, b.Width1 = largura * s, largura * s
		b.LightEmission, b.FaceCamera, b.Segments = 1, true, 12
		b.Parent = model
		return b
	end
	if tem.arcos and #partes > 1 then
		for _ = 1, 5 do
			local a, b = partes[rng:NextInteger(1, #partes)], partes[rng:NextInteger(1, #partes)]
			table.insert(arcos, feixe(anexo(a), anexo(b), cor2, 0.12))
		end
	end
	if tem.fusao then
		feixe(anexo(cabeca), anexo(raiz), cor1, 0.2).CurveSize0 = 3 * s
		feixe(anexo(cabeca), anexo(raiz), cor2, 0.2).CurveSize0 = -3 * s
	end

	local function satelites(qtd, raioOrbita, altura, diametro, cor, velocidade)
		for n = 1, qtd do
			local p = novaPeca(model, "Orbita", Vector3.one * diametro * s, raiz.CFrame, cor, Enum.Material.Neon)
			p.Shape, p.Anchored = Enum.PartType.Ball, true
			table.insert(orbitas, { p = p, fase = n / qtd * math.pi * 2, r = raioOrbita * s, y = altura * s, v = velocidade })
		end
	end
	if tem.orbitas then satelites(5, 3, 0.5, 0.5, cor2, 2) end
	if tem.anel then satelites(18, 2.2, -0.5, 0.22, cor1, -1) end

	if not comModelos then require(script.Parent.Hibridos).Aplicar(model, res) end
	

	-- comportamentos: um único laço, que termina quando o Dummy é destruído
	local faz = {}
	for _, nome in res.acoes do faz[nome] = true end
	task.spawn(function()
		local base = model:GetPivot()
		model:SetAttribute("Base", base) -- a Vida move a cobaia por este atributo
		local t = 0
		while model.Parent do
			t += 0.05
			local cf = model:GetAttribute("Base") or base
			if faz.flutuar then cf += Vector3.new(0, 1 + math.sin(t * 2) * 0.4, 0) end
			if faz.girar then cf *= CFrame.Angles(0, t, 0) end
			if faz.tremer and t % 2 < 0.4 then
				cf += Vector3.new(rng:NextNumber(-0.08, 0.08), 0, rng:NextNumber(-0.08, 0.08))
			end
			model:PivotTo(cf)
			if faz.pulsar then luz.Brightness = 1.5 + math.sin(t * 5) end
			if faz.piscar and t > 1.2 then
				for _, p in partes do
					p.Transparency = math.clamp(res.transparencia + math.sin(t * 3) * 0.2, 0, 0.95)
				end
			end
			for _, o in orbitas do
				local a = o.fase + t * o.v
				o.p.Position = raiz.Position + Vector3.new(math.cos(a) * o.r, o.y, math.sin(a) * o.r)
			end
			for _, b in arcos do
				b.CurveSize0, b.CurveSize1 = rng:NextNumber(-2, 2), rng:NextNumber(-2, 2)
				b.Enabled = rng:NextNumber() > 0.3
			end
			task.wait(0.05)
		end
	end)
end

return MutationEffects
