-- ModuleScript: anatomia própria para cada híbrido, e os dedos do Dummy
local Hibridos = {}
local C, V, M = Color3.fromRGB, Vector3.new, Enum.Material
local A = function(x, y, z) return CFrame.Angles(math.rad(x), math.rad(y), math.rad(z)) end

local function peca(base, nome, tam, offset, cor, material, forma)
	local p = Instance.new("Part")
	p.Name, p.Size, p.Color, p.Material = nome, tam, cor, material or M.SmoothPlastic
	p.CanCollide, p.CanTouch, p.CanQuery, p.Massless = false, false, false, true
	p.CFrame = base.CFrame * offset
	if forma then
		local m = Instance.new("SpecialMesh")
		m.MeshType, m.Parent = forma, p
	end
	local w = Instance.new("WeldConstraint")
	w.Part0, w.Part1, w.Parent = base, p, p
	p.Parent = base
	return p
end

function Hibridos.Dedos(model)
	for _, nome in { "LeftHand", "RightHand" } do
		local mao = model:FindFirstChild(nome)
		if mao and not mao:FindFirstChild("Dedo") then
			local t = mao.Size
			for i = -1.5, 1.5 do
				peca(mao, "Dedo", V(t.X * 0.18, t.Y * 1.3, t.Z * 0.18),
					CFrame.new(i * t.X * 0.23, -t.Y * 0.9, 0) * A(-8, 0, i * 4), mao.Color)
			end
			local lado = nome == "LeftHand" and 1 or -1
			peca(mao, "Dedo", V(t.X * 0.2, t.Y, t.Z * 0.2),
				CFrame.new(lado * t.X * 0.55, -t.Y * 0.3, -t.Z * 0.2) * A(0, 0, lado * 40), mao.Color)
		end
	end
end

-- cauda de segmentos que afinam e sobem
local function cauda(base, s, cor, material, n)
	for i = 1, n do
		local d = (1 - i / (n + 2)) * 0.8 * s
		peca(base, "Cauda", V(d, d, d * 1.5), CFrame.new(0, -0.3 * s + (i * i) * 0.035 * s, (0.4 + i * 0.42) * s),
			cor, material, Enum.MeshType.Sphere)
	end
end

local FORMAS = {}

FORMAS["Criogênico Instável"] = function(b, s) -- garra de gelo de um lado, juba de fogo do outro
	for i = -1, 1 do
		peca(b.maoE, "Garra", V(0.25, 1.5, 0.35) * s, CFrame.new(i * 0.3 * s, -0.9 * s, 0) * A(0, 0, i * 14),
			C(180, 235, 255), M.Glass, Enum.MeshType.Wedge)
	end
	peca(b.bracoE, "Gelo", V(1.3, 1.4, 1.3) * s, CFrame.new(), C(150, 220, 255), M.Ice, Enum.MeshType.Sphere).Transparency = 0.25
	for i = 0, 4 do
		local f = peca(b.tronco, "Juba", V(0.3, 1.4 - i * 0.18, 0.3) * s,
			CFrame.new((0.3 + i * 0.18) * s, (1 - i * 0.12) * s, 0.45 * s) * A(35, 0, -25 - i * 8), C(255, 130, 40), M.Neon)
		Instance.new("Fire", f).Size = 2 * s
	end
end

FORMAS["Toxina Elétrica"] = function(b, s) -- corcunda de sacos tóxicos e cauda com ferrão
	for i, p in { V(-0.5, 0.6, 0.7), V(0.45, 0.35, 0.75), V(0, -0.05, 0.8) } do
		peca(b.tronco, "Saco", Vector3.one * (1.2 - i * 0.18) * s, CFrame.new(p * s), C(150, 255, 30), M.ForceField,
			Enum.MeshType.Sphere)
		peca(b.tronco, "Tubo", V(0.14, 1, 0.14) * s, CFrame.new((p + V(0, 0.55, 0)) * s) * A(30, 0, 0), C(40, 60, 30), M.Metal)
	end
	cauda(b.quadril, s, C(60, 110, 30), M.Slate, 7)
	peca(b.quadril, "Ferrao", V(0.3, 1, 0.3) * s, CFrame.new(0, 1.7 * s, 3.4 * s) * A(-50, 0, 0), C(255, 255, 90), M.Neon,
		Enum.MeshType.Wedge)
end

FORMAS["Cristal Vulcânico"] = function(b, s) -- ombros de rocha e coroa de cristais
	for _, l in { -1, 1 } do
		peca(b.tronco, "Rocha", V(1.3, 1, 1.3) * s, CFrame.new(l * 1.15 * s, 0.75 * s, 0) * A(20, l * 30, l * 15),
			C(45, 30, 35), M.Basalt)
		for i = 0, 2 do
			peca(b.tronco, "Cristal", V(0.3, 1.6 - i * 0.3, 0.3) * s,
				CFrame.new(l * (1 + i * 0.3) * s, (1.7 - i * 0.2) * s, 0) * A(0, 45, -l * (12 + i * 20)), C(255, 90, 60), M.Neon)
		end
	end
	for i = -2, 2 do
		peca(b.cabeca, "Coroa", V(0.18, 0.9 - math.abs(i) * 0.2, 0.18) * s, CFrame.new(i * 0.25 * s, 0.85 * s, 0) * A(0, 45, -i * 12),
			C(255, 120, 80), M.Neon)
	end
end

FORMAS["Entidade do Vazio"] = function(b, s) -- sem pernas: manto em espiral, aro e estilhaços
	for _, p in b.pernas do p.Transparency = 1 end
	for i = 0, 8 do
		local d = (1.9 - i * 0.2) * s
		local p = peca(b.quadril, "Manto", V(d, 0.45 * s, d), CFrame.new(math.sin(i) * 0.2 * s, -i * 0.3 * s, math.cos(i) * 0.2 * s),
			C(20, 0, 45), M.Neon, Enum.MeshType.Sphere)
		p.Transparency = 0.2 + i * 0.07
	end
	for i = 1, 10 do
		local a = i / 10 * math.pi * 2
		peca(b.cabeca, "Aro", V(0.2, 0.55, 0.2) * s, CFrame.new(math.cos(a) * 1.3 * s, math.sin(a) * 1.3 * s, 0.4 * s)
			* CFrame.Angles(0, 0, a - math.pi / 2), C(170, 110, 255), M.Neon)
	end
	peca(b.cabeca, "Olho", V(0.9, 0.18, 0.1) * s, CFrame.new(0, 0.05 * s, -0.65 * s), C(255, 255, 255), M.Neon)
end

FORMAS["Organismo Tecnológico"] = function(b, s) -- visor e quatro braços mecânicos nas costas
	peca(b.cabeca, "Visor", V(1.25, 0.35, 0.3) * s, CFrame.new(0, 0.15 * s, -0.55 * s), C(0, 230, 255), M.Neon)
	peca(b.cabeca, "Antena", V(0.08, 1, 0.08) * s, CFrame.new(0.4 * s, 0.9 * s, 0), C(100, 110, 125), M.Metal)
	for _, l in { -1, 1 } do
		for _, y in { 0.5, -0.4 } do
			peca(b.tronco, "Haste", V(1.7, 0.2, 0.2) * s, CFrame.new(l * 1.1 * s, (y + 0.45) * s, 0.7 * s) * A(0, 0, l * 30),
				C(100, 110, 125), M.DiamondPlate)
			peca(b.tronco, "Lamina", V(0.18, 1.6, 0.25) * s, CFrame.new(l * 2 * s, (y + 0.25) * s, 0.5 * s) * A(-20, 0, l * 12),
				C(0, 230, 255), M.Neon)
		end
	end
end

FORMAS["Mutante Radioativo"] = function(b, s) -- um braço gigante, vários olhos e cauda grossa
	for i, p in { b.bracoD, b.maoD } do
		peca(p, "Tumor", Vector3.one * (1.2 + i * 0.3) * s, CFrame.new(), C(90, 120, 40), M.Slate, Enum.MeshType.Sphere)
		peca(p, "Pustula", Vector3.one * 0.55 * s, CFrame.new(0.5 * s, 0.2 * s, -0.5 * s), C(170, 255, 0), M.Neon, Enum.MeshType.Sphere)
	end
	for i, p in { V(-0.3, 0.3, -0.6), V(0.35, 0.05, -0.62), V(0.05, 0.55, -0.55), V(-0.45, -0.15, -0.55) } do
		peca(b.cabeca, "Olho", Vector3.one * (0.42 - i * 0.05) * s, CFrame.new(p * s), C(200, 255, 40), M.Neon, Enum.MeshType.Sphere)
	end
	cauda(b.quadril, s, C(90, 120, 40), M.Slate, 5)
end

FORMAS["Núcleo Estelar"] = function(b, s) -- asas de lâminas de luz e auréola
	for _, l in { -1, 1 } do
		for i = 0, 4 do
			peca(b.tronco, "Asa", V(0.12, 2.6 - i * 0.35, 0.45) * s,
				CFrame.new(l * (1 + i * 0.55) * s, (0.9 - i * 0.15) * s, 0.75 * s) * A(0, 0, -l * (25 + i * 14)),
				C(255, 235 - i * 30, 150 + i * 20), M.Neon)
		end
	end
	for i = 1, 14 do
		local a = i / 14 * math.pi * 2
		peca(b.cabeca, "Aureola", Vector3.one * 0.22 * s, CFrame.new(math.cos(a) * 0.9 * s, 1.1 * s, math.sin(a) * 0.9 * s),
			C(255, 210, 90), M.Neon, Enum.MeshType.Sphere)
	end
end

-- combinações não previstas: forma sorteada a partir do nome, sempre igual para a mesma mistura
local function livre(b, s, res)
	local semente = 0
	for _, c in utf8.codes(res.nome) do semente = (semente * 31 + c) % 100000 end
	local rng = Random.new(semente)
	local cor, cor2 = res.cores[1] or C(200, 200, 210), res.cores[2] or res.cores[1] or C(90, 90, 110)
	if rng:NextNumber() < 0.6 then cauda(b.quadril, s, cor, res.materiais[1] or M.Slate, rng:NextInteger(4, 8)) end
	local n = rng:NextInteger(3, 6)
	for i = 1, n do
		peca(b.tronco, "Crista", V(0.15, rng:NextNumber(0.5, 1.4), 0.6) * s,
			CFrame.new(0, (1 - i * 1.8 / n) * s, 0.75 * s) * A(45, 0, 0), cor2, M.SmoothPlastic, Enum.MeshType.Wedge)
	end
	local inclina = rng:NextNumber(10, 60)
	for _, l in { -1, 1 } do
		peca(b.cabeca, "Crista", V(0.2, rng:NextNumber(0.6, 1.3), 0.3) * s,
			CFrame.new(l * 0.5 * s, 0.6 * s, 0) * A(0, 0, -l * inclina), cor2, M.Neon)
	end
end

function Hibridos.Aplicar(model, res)
	local function p(nome) return model:FindFirstChild(nome) end
	local b = {
		tronco = p("UpperTorso"), cabeca = p("Head"), quadril = p("LowerTorso"),
		bracoE = p("LeftLowerArm"), bracoD = p("RightLowerArm"), maoE = p("LeftHand"), maoD = p("RightHand"),
		pernas = {},
	}
	if not (b.tronco and b.cabeca and b.quadril and b.bracoE and b.bracoD and b.maoE and b.maoD) then return end
	for _, parte in model:GetChildren() do
		if parte.Name:find("Leg") or parte.Name:find("Foot") then table.insert(b.pernas, parte) end
	end
	local forma = FORMAS[res.nome]
	if forma then
		forma(b, model:GetScale())
	elseif res.tipo ~= "Modificação simples" then
		livre(b, model:GetScale(), res)
	end
end

return Hibridos
