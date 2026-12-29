-- ModuleScript: detalhes em pixel por cima do corpo do Dummy, e os dedos
-- Cada desenho é uma grade de texto: letra = cor da paleta, ponto = vazio.
local Hibridos = {}
local C, V = Color3.fromRGB, Vector3.new
local function A(x, y, z) return CFrame.Angles(math.rad(x), math.rad(y), math.rad(z)) end

local PALETA = {
	k = C(18, 18, 24), w = C(245, 248, 255), r = C(230, 50, 55), o = C(255, 135, 30), y = C(255, 220, 60),
	g = C(90, 210, 70), d = C(45, 110, 45), c = C(90, 225, 255), b = C(45, 110, 235), p = C(165, 90, 230),
	m = C(240, 90, 180), a = C(150, 158, 172), e = C(85, 88, 98), n = C(120, 80, 50), t = C(215, 195, 150),
}
local BRILHA = { r = true, o = true, y = true, c = true, g = true, m = true }

local SPRITES = {
	chifres = { "w.....w", "ww...ww", ".r...r.", ".rr.rr." },
	coroa = { "y..y..y", "yy.y.yy", "yyyyyyy", "yryryry" },
	antena = { "r.....r", ".a...a.", "..a.a..", "..aaa.." },
	halo = { ".yyyyy.", "yy...yy", ".yyyyy.", "......." },
	chama = { "...r...", "..ror..", ".royor.", "royyyor", "rooyoor" },
	cristais = { "...c...", "c..cc..", "cc.cw.c", "cwccccw", ".ccbcc." },
	raio = { "...yy", "..yy.", ".yyyy", "..yy.", ".yy..", "yy..." },
	folhas = { "..g....", ".ggd.g.", "..dggg.", "...d...", "..ddd.." },
	orelhas = { "n.....n", "nm...mn", "nnn.nnn" },
	cogumelo = { "..rrr..", ".rwrrr.", "rrrrwrr", "...t...", "..ttt.." },
	cartola = { "..kkk..", "..kkk..", "..rrr..", "kkkkkkk" },
	nuvem = { "..www..", ".wwwww.", "wwwawww", ".a.a.a." },

	asaGelo = { "c.......", "cwc.....", ".cwwc...", ".ccwwcc.", "..bccwwc", "...bbccc", "....c.bc", "....c..b" },
	asaFogo = { "r.......", "orr.....", ".yorr...", ".yyoorr.", "..yyooor", "...yyoor", "....y.or", "....y..r" },
	asaSombra = { "k.......", "kkk.....", ".kpkk...", ".kppkkk.", "kkpppkkk", "k.kpkkkk", "..k.k.kk", "......k." },
	asaLuz = { "w.......", "wwy.....", ".wwwy...", "yywwwwy.", "..yywwww", "yyywwwwy", "...yywwy", "......yy" },
	espinhos = { "w......", "awa....", ".aawa..", "..aaaa.", ".aawa..", "awa....", "w......" },
	tanques = { ".aa..aa.", ".gg..gg.", ".gg..gg.", ".gg..gg.", ".aa..aa.", "..aaaa.." },
	estrelas = { "y.....w", "...p...", "..pyp..", "w..p...", "......y", ".y...w." },
	engrenagem = { "..a.a..", ".aaaaa.", "aaekeaa", ".akkka.", "aaekeaa", ".aaaaa.", "..a.a.." },
	rochas = { ".eee...", "eeaee..", "eeeeeee", "neeeaee", ".nneee." },
	cauda = { "g....", "gg...", ".gd..", ".ggd.", "..ggd", "...gg" },
	faixasSoltas = { "tt...t.", ".t...t.", ".tt..tt", "..t...t", "..t....", "..tt..." },
	nucleo = { ".ppp.", "pmwmp", "pwwwp", "pmwmp", ".ppp." },
}

-- id = { topo (cabeça), costas, cor dos olhos, cor das manchas, asas (desenha espelhado) }
local DESIGNS = {
	veneno = { "cogumelo", "tanques", "g", "d" }, gelo = { "cristais", "asaGelo", "c", "w", true },
	fogo = { "chama", "asaFogo", "y", "r", true }, eletricidade = { "raio", "antena", "y", "w" },
	cristal = { "cristais", "cristais", "c", "b" }, lava = { "chifres", "rochas", "o", "r" },
	sombra = { "chifres", "asaSombra", "m", "k", true }, radiacao = { "antena", "tanques", "g", "y" },
	plasma = { "halo", "nucleo", "m", "p" }, pedra = { "rochas", "rochas", "w", "e" },
	metal = { "antena", "engrenagem", "c", "a" }, mutacao = { "orelhas", "cauda", "r", "m" },
	invisibilidade = { "halo", "nuvem", "w", "c" }, gigantismo = { "coroa", "rochas", "r", "n" },
	miniatura = { "orelhas", "cogumelo", "b", "m" }, cosmico = { "estrelas", "estrelas", "w", "p" },
	vapor = { "cartola", "nuvem", "w", "a" }, acido = { "folhas", "tanques", "y", "g" },
	luz = { "halo", "asaLuz", "c", "y", true }, monstro = { "chifres", "espinhos", "r", "d" },
	mumia = { "faixasSoltas", "faixasSoltas", "y", "t" },
}

-- combinações especiais: topo, asa/costas esquerda, direita, ombro, olhos, mancha
local ESPECIAIS = {
	["Criogênico Instável"] = { "chama", "asaGelo", "asaFogo", "cristais", "c", "o" },
	["Toxina Elétrica"] = { "raio", "cauda", "raio", "tanques", "y", "g" },
	["Cristal Vulcânico"] = { "coroa", "cristais", "cristais", "rochas", "o", "r" },
	["Entidade do Vazio"] = { "halo", "asaSombra", "asaSombra", "estrelas", "w", "p" },
	["Organismo Tecnológico"] = { "antena", "engrenagem", "engrenagem", "nucleo", "c", "c" },
	["Mutante Radioativo"] = { "orelhas", "espinhos", "cauda", "cogumelo", "g", "y" },
	["Núcleo Estelar"] = { "coroa", "asaLuz", "asaLuz", "nucleo", "w", "m" },
}

local function peca(base, nome, tam, offset, cor, material)
	local p = Instance.new("Part")
	p.Name, p.Size, p.Color, p.Material = nome, tam, cor, material or Enum.Material.SmoothPlastic
	p.CanCollide, p.CanTouch, p.CanQuery, p.Massless, p.CastShadow = false, false, false, true, false
	p.CFrame = base.CFrame * offset
	local w = Instance.new("WeldConstraint")
	w.Part0, w.Part1, w.Parent = base, p, p
	p.Parent = base
	return p
end

-- desenha a grade; pixels vizinhos da mesma cor viram uma peça só
local function sprite(base, nome, px, offset, espelhar)
	local grade = SPRITES[nome]
	for linha, texto in grade do
		local largura, i = #texto, 1
		while i <= largura do
			local letra, j = texto:sub(i, i), i
			while j < largura and texto:sub(j + 1, j + 1) == letra do j += 1 end
			if letra ~= "." then
				local x = ((i + j) / 2 - (largura + 1) / 2) * px * (espelhar and -1 or 1)
				peca(base, "Pixel", V((j - i + 1) * px, px, px), offset * CFrame.new(x, ((#grade + 1) / 2 - linha) * px, 0),
					PALETA[letra], BRILHA[letra] and Enum.Material.Neon or nil)
			end
			i = j + 1
		end
	end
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

local function manchas(model, cor, semente)
	local rng = Random.new(semente)
	for _, p in model:GetChildren() do
		if p:IsA("BasePart") and p.Name ~= "HumanoidRootPart" then
			local t = p.Size
			for _ = 1, 4 do
				local lado = rng:NextInteger(0, 1) * 2 - 1
				peca(p, "Mancha", V(0.25, 0.25, 0.06),
					CFrame.new(rng:NextInteger(-2, 2) * t.X / 6, rng:NextInteger(-2, 2) * t.Y / 6, lado * (t.Z / 2 + 0.02)), cor)
			end
		end
	end
end

function Hibridos.Aplicar(model, res)
	local cabeca, tronco = model:FindFirstChild("Head"), model:FindFirstChild("UpperTorso")
	local ids = res.ids
	if not cabeca or not tronco or not ids or not ids[1] then return end
	local s = model:GetScale()
	local semente = 0
	for _, id in ids do for i = 1, #id do semente = (semente * 31 + id:byte(i)) % 100000 end end

	local olhos, mancha
	local alto = CFrame.new(0, 1.35 * s, 0)
	local function costas(x) return CFrame.new(x * s, 0.35 * s, 0.75 * s) end
	local especial = ESPECIAIS[res.nome]
	if especial then
		local topo, esq, dir, ombro = especial[1], especial[2], especial[3], especial[4]
		olhos, mancha = PALETA[especial[5]], PALETA[especial[6]]
		sprite(cabeca, topo, 0.26 * s, CFrame.new(0, 1.45 * s, 0))
		sprite(tronco, esq, 0.36 * s, costas(-1.9), false)
		sprite(tronco, dir, 0.36 * s, costas(1.9), true)
		for _, lado in { -1, 1 } do
			local braco = model:FindFirstChild(lado == -1 and "LeftUpperArm" or "RightUpperArm")
			if braco then sprite(braco, ombro, 0.16 * s, CFrame.new(0, 0.85 * s, -0.1 * s), lado == 1) end
		end
	else
		-- misturas livres: cabeça de um ingrediente, costas de outro, olhos de um terceiro
		local a = DESIGNS[ids[1]]
		local b = DESIGNS[ids[2] or ids[1]]
		local c = DESIGNS[ids[3] or ids[#ids]]
		if not a or not b or not c then return end
		olhos, mancha = PALETA[c[3]], PALETA[b[4]]
		sprite(cabeca, a[1], 0.22 * s, alto)
		if b[5] then
			sprite(tronco, b[2], 0.3 * s, costas(-1.6), false)
			sprite(tronco, b[2], 0.3 * s, costas(1.6), true)
		else
			sprite(tronco, b[2], 0.34 * s, costas(0))
		end
	end

	for _, x in { -0.24, 0.24 } do -- olhos quadrados acesos
		peca(cabeca, "Olho", V(0.24, 0.2, 0.1) * s, CFrame.new(x * s, 0.1 * s, -cabeca.Size.Z / 2 - 0.03 * s),
			olhos, Enum.Material.Neon)
	end
	manchas(model, mancha, semente)
end

return Hibridos
