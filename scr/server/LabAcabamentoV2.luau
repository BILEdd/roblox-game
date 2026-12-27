-- ModuleScript: acabamento definitivo do Laboratório V2 (rodar no Studio, jogo parado)
local LabAcabamentoV2 = {}

local Lighting = game:GetService("Lighting")
local ServerStorage = game:GetService("ServerStorage")
local M = Enum.Material

local function rgb(r, g, b) return Color3.fromRGB(r, g, b) end

local BRANCO = rgb(225, 228, 234)
local PAREDE_REF = rgb(178, 183, 193)
local CINZA = rgb(155, 161, 174)
local METAL = rgb(62, 66, 76)
local PRETO = rgb(22, 24, 28)
local AZUL = rgb(40, 140, 255)
local TELA = rgb(8, 28, 48)
local CIANO = rgb(110, 220, 255)
local VERDE = rgb(70, 220, 110)
local VERMELHO = rgb(230, 55, 55)
local ROXO = rgb(165, 100, 235)
local VIDRO = rgb(170, 220, 255)
local DESTAQUE = {
	rgb(245, 190, 45),
	rgb(60, 200, 120),
	rgb(165, 100, 235),
}

local origem

local function grupo(pai, nome)
	local antigo = pai:FindFirstChild(nome)
	if antigo then antigo:Destroy() end
	local m = Instance.new("Model")
	m.Name = nome
	m.Parent = pai
	return m
end

local function peca(pai, nome, tam, cf, cor, material, classe)
	local p = Instance.new(classe or "Part")
	p.Name = nome
	p.Size = tam
	p.CFrame = cf
	p.Color = cor
	p.Material = material or M.SmoothPlastic
	p.Anchored = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = pai
	return p
end

local function caixa(pai, nome, x1, x2, y1, y2, z1, z2, cor, material)
	return peca(
		pai,
		nome,
		Vector3.new(x2 - x1, y2 - y1, z2 - z1),
		CFrame.new((x1 + x2) / 2, (y1 + y2) / 2, (z1 + z2) / 2) + origem,
		cor,
		material
	)
end

local function texto(p, face, conteudo, cor)
	local gui = Instance.new("SurfaceGui")
	gui.Face = face
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 40
	gui.LightInfluence = 0
	gui.Parent = p

	local t = Instance.new("TextLabel")
	t.Size = UDim2.fromScale(1, 1)
	t.BackgroundTransparency = 1
	t.Font = Enum.Font.Code
	t.TextScaled = true
	t.TextColor3 = cor or CIANO
	t.Text = conteudo
	t.Parent = gui
end

local function spot(p, face, alcance, brilho)
	local l = Instance.new("SpotLight")
	l.Face = face
	l.Range = alcance
	l.Brightness = brilho
	l.Angle = 80
	l.Color = rgb(215, 232, 255)
	l.Parent = p
end

local function parte(m, base, nome, x, y, z, lx, ly, lz, cor, material, classe)
	return peca(m, nome, Vector3.new(lx, ly, lz), base * CFrame.new(x, y, z), cor, material, classe)
end

local construtores = {}

function construtores.Cadeira(m, b)
	parte(m, b, "Base", 0, 0.15, 0, 1.8, 0.3, 1.8, PRETO, M.Metal)
	parte(m, b, "Haste", 0, 0.9, 0, 0.4, 1.2, 0.4, METAL, M.Metal)
	parte(m, b, "Assento", 0, 1.7, 0, 2.2, 0.4, 2.2, PRETO, M.Fabric, "Seat")
	parte(m, b, "Encosto", 0, 3.3, -0.95, 2.2, 2.6, 0.3, PRETO, M.Fabric)
	parte(m, b, "Detalhe", 0, 3.9, -0.78, 1.6, 0.2, 0.05, AZUL, M.Neon)
end

function construtores.Armario(m, b)
	parte(m, b, "Corpo", 0, 3.8, 0, 3, 7.6, 2, METAL, M.Metal)
	for _, x in { -0.74, 0.74 } do
		parte(m, b, "Porta", x, 3.8, 1.03, 1.4, 7.2, 0.08, CINZA, M.Metal)
		parte(m, b, "Puxador", x * 0.2, 3.9, 1.14, 0.1, 1.2, 0.14, PRETO, M.Metal)
		for n = 0, 2 do
			parte(m, b, "Fresta", x, 6.2 + n * 0.3, 1.08, 0.9, 0.1, 0.03, PRETO)
		end
	end
	parte(m, b, "Status", 0.9, 5.2, 1.09, 0.25, 0.25, 0.05, VERDE, M.Neon)
end

function construtores.Computador(m, b)
	parte(m, b, "Pe", 0, 0.08, -0.3, 1.2, 0.16, 0.8, PRETO, M.Metal)
	parte(m, b, "Haste", 0, 0.6, -0.5, 0.25, 1, 0.2, PRETO, M.Metal)
	parte(m, b, "Monitor", 0, 1.7, -0.45, 3, 1.8, 0.2, PRETO)
	parte(m, b, "Tela", 0, 1.7, -0.33, 2.8, 1.6, 0.05, TELA)
	parte(m, b, "Teclado", 0, 0.08, 0.55, 2.2, 0.16, 0.7, METAL, M.Metal)
	parte(m, b, "Mouse", 1.5, 0.1, 0.55, 0.3, 0.2, 0.5, PRETO)
end

function construtores.Microscopio(m, b)
	parte(m, b, "Base", 0, 0.12, 0, 1.2, 0.24, 1.4, BRANCO, M.Metal)
	parte(m, b, "Braco", 0, 0.95, -0.45, 0.35, 1.5, 0.35, BRANCO, M.Metal)
	parte(m, b, "Platina", 0, 0.8, 0.1, 0.9, 0.12, 0.8, PRETO, M.Metal)
	parte(m, b, "Tubo", 0, 1.55, 0.05, 0.4, 0.9, 0.4, PRETO, M.Metal)
	parte(m, b, "Braco2", 0, 1.75, -0.25, 0.3, 0.3, 0.3, BRANCO, M.Metal)
	parte(m, b, "Lente", 0, 1, 0.05, 0.2, 0.25, 0.2, CINZA, M.Metal)
end

function construtores.Servidor(m, b)
	parte(m, b, "Rack", 0, 4.5, 0, 3.4, 9, 2.4, PRETO, M.Metal)
	for n = 0, 9 do
		parte(m, b, "Gaveta", 0, 0.8 + n * 0.8, 1.23, 3, 0.6, 0.06, METAL, M.Metal)
		parte(m, b, "Led", -1.1, 0.8 + n * 0.8, 1.28, 0.18, 0.18, 0.04, n % 3 == 0 and AZUL or VERDE, M.Neon)
		parte(m, b, "Led", -0.75, 0.8 + n * 0.8, 1.28, 0.18, 0.18, 0.04, AZUL, M.Neon)
	end
end

function construtores.Centrifuga(m, b)
	parte(m, b, "Corpo", 0, 0.6, 0, 1.8, 1.2, 1.8, BRANCO)
	parte(m, b, "Tampa", 0, 1.3, -0.1, 1.5, 0.2, 1.4, METAL, M.Glass)
	parte(m, b, "Visor", 0, 0.6, 0.93, 0.9, 0.35, 0.05, AZUL, M.Neon)
end

function construtores.Frascos(m, b)
	parte(m, b, "Suporte", 0, 0.1, 0, 2.6, 0.2, 0.8, METAL, M.Metal)
	for n, cor in { AZUL, VERDE, ROXO } do
		local x = -0.8 + (n - 1) * 0.8
		local liquido = parte(m, b, "Liquido", x, 0.55, 0, 0.45, 0.7, 0.45, cor, M.Neon)
		liquido.Transparency = 0.3
		local vidro = parte(m, b, "Vidro", x, 0.8, 0, 0.55, 1.2, 0.55, BRANCO, M.Glass)
		vidro.Transparency = 0.6
	end
end

local function movel(pai, tipo, x, y, z, giro)
	local pos = Vector3.new(x, y, z) + origem
	local pasta = ServerStorage:FindFirstChild("LabAssets")
	local modelo = pasta and pasta:FindFirstChild(tipo)

	if modelo and modelo:IsA("Model") then
		local c = modelo:Clone()
		for _, d in c:GetDescendants() do
			if d:IsA("LuaSourceContainer") then
				d:Destroy()
			elseif d:IsA("BasePart") then
				d.Anchored = true
			end
		end
		c:PivotTo(CFrame.new(pos) * CFrame.Angles(0, giro, 0))
		local cf, tam = c:GetBoundingBox()
		c:PivotTo(c:GetPivot() + (pos - (cf.Position - Vector3.new(0, tam.Y / 2, 0))))
		c.Parent = pai
		return
	end

	local m = Instance.new("Model")
	m.Name = tipo
	m.Parent = pai
	construtores[tipo](m, CFrame.new(pos) * CFrame.Angles(0, giro, 0))
end

local function bancada(pai, x1, x2, z1, z2)
	caixa(pai, "Tampo", x1, x2, 3, 3.3, z1, z2, BRANCO, M.Marble)
	caixa(pai, "Gavetas", x1 + 0.2, x1 + 2.2, 0, 3, z1 + 0.2, z2 - 0.2, METAL, M.Metal)
	caixa(pai, "Perna", x2 - 0.5, x2 - 0.2, 0, 3, z1 + 0.2, z2 - 0.2, METAL, M.Metal)
end

local VIRA_FRENTE, VIRA_TRAS = 0, math.pi
local VIRA_MAIS_X, VIRA_MENOS_X = math.pi / 2, -math.pi / 2

local function aplicarMateriaisEIluminacao(lab)
	if lab:GetAttribute("LuzBrilho") == nil then
		lab:SetAttribute("LuzBrilho", Lighting.Brightness)
		lab:SetAttribute("LuzAmbiente", Lighting.Ambient)
		lab:SetAttribute("LuzExterna", Lighting.OutdoorAmbient)
	end

	Lighting.Brightness = 1.25
	Lighting.ExposureCompensation = -0.2
	Lighting.Ambient = rgb(62, 68, 82)
	Lighting.OutdoorAmbient = rgb(85, 91, 105)

	local cor = Lighting:FindFirstChild("LabCor")
	if not cor then
		cor = Instance.new("ColorCorrectionEffect")
		cor.Name = "LabCor"
		cor.Parent = Lighting
	end
	cor.Contrast = 0.12
	cor.Brightness = -0.015
	cor.Saturation = 0.08
	cor.TintColor = rgb(232, 240, 255)

	local materiais = {
		Divisoria = { M.Plaster, PAREDE_REF },
		DivisoriaFinal = { M.Plaster, PAREDE_REF },
		Fachada = { M.Concrete, rgb(112, 118, 132) },
		Teto = { M.Plaster, PAREDE_REF },
		Piso = { M.CeramicTiles, rgb(128, 133, 145) },
		Coluna = { M.Metal, METAL },
		Viga = { M.DiamondPlate, METAL },
	}

	for _, p in lab:GetDescendants() do
		if p:IsA("BasePart") and materiais[p.Name]
			and not (p.Name == "Fachada" and p.Parent.Name == "Reception") then
			p.Material = materiais[p.Name][1]
			p.Color = materiais[p.Name][2]
		end

		if p:IsA("BasePart") and p.Name == "Luminaria" then
			p.Color = rgb(190, 206, 226)
			local ponto = p:FindFirstChildWhichIsA("PointLight")
			if ponto then
				ponto.Brightness = 0.2
				ponto.Range = 22
			end
			local s = p:FindFirstChildWhichIsA("SurfaceLight") or Instance.new("SurfaceLight")
			s.Face = Enum.NormalId.Bottom
			s.Angle = 120
			s.Range = 24
			s.Brightness = 0.65
			s.Parent = p
		end
	end

	local bloom = Lighting:FindFirstChildWhichIsA("BloomEffect")
	if bloom then
		bloom.Intensity = 0.25
		bloom.Threshold = 2
	end
end

local function construirSala(lab, i)
	local s = lab.TestRooms["TestRoom" .. i]
	local z = 30 + (i - 1) * 40
	local destaque = DESTAQUE[i]

	for _, nome in { "Refino", "PainelInterno" } do
		local v = s:FindFirstChild(nome)
		if v then v:Destroy() end
	end
	for _, p in s:GetChildren() do
		if p.Name == "Pe" or p.Name == "Console" or p.Name == "Botao" then p:Destroy() end
	end

	local chao = s:FindFirstChild("PisoSala")
	if chao then chao.Color = rgb(105, 112, 126) end

	local vidro = s:FindFirstChild("Vidro")
	if vidro then
		vidro.Material = M.SmoothPlastic
		vidro.Color = VIDRO
		vidro.Transparency = 0.9
		vidro.Reflectance = 0.08
		vidro.CastShadow = false
	end

	local borda = grupo(s, "BordaVidro")
	caixa(borda, "Filete", -0.25, 0.25, 3, 3.12, z + 6, z + 24, AZUL, M.Neon)
	caixa(borda, "Filete", -0.25, 0.25, 13.88, 14, z + 6, z + 24, AZUL, M.Neon)

	local numero = s:FindFirstChild("Numero")
	local rotulo = numero and numero:FindFirstChildWhichIsA("SurfaceGui")
	if rotulo then
		rotulo:FindFirstChildWhichIsA("TextLabel").Text = "TEST ROOM 0" .. i
	end

	-- Painel interno (sem texto)
	local painelInt = grupo(s, "PainelInterno")
	caixa(painelInt, "Gabinete", -9, -2, 3, 9, z + 39, z + 39.5, PRETO, M.Metal)
	caixa(painelInt, "Tela", -8.5, -2.5, 5.2, 8.5, z + 38.85, z + 39, rgb(10, 35, 60))
	for n = 0, 4 do
		local x = -8.2 + n * 1.2
		caixa(painelInt, "Tecla", x, x + 0.8, 3.6, 4.4, z + 38.8, z + 39, n == 4 and destaque or AZUL, M.Neon)
	end
	caixa(painelInt, "Borda", -9, -2, 9, 9.3, z + 39, z + 39.5, destaque, M.Neon)

	-- Mobiliário e acabamento interno
	local g = grupo(s, "Moderno")
	for _, parede in { { z + 0.5, z + 0.65 }, { z + 39.35, z + 39.5 } } do
		caixa(g, "Rodape", -35.5, -1, 0.1, 1, parede[1], parede[2], METAL, M.Metal)
		caixa(g, "Led", -35.5, -1, 1, 1.15, parede[1], parede[2], AZUL, M.Neon)
		caixa(g, "Cimalha", -35.5, -1, 15, 15.4, parede[1], parede[2], METAL, M.Metal)
		for x = -34, -2, 8 do
			caixa(g, "Friso", x, x + 0.25, 15.4, 20, parede[1], parede[2], CINZA, M.Metal)
		end
	end
	for _, zv in { z + 8, z + 32 } do
		caixa(g, "VigaTeto", -36, -0.75, 19.3, 20, zv - 0.4, zv + 0.4, METAL, M.Metal)
	end

	for n = 0, 1 do
		movel(g, "Armario", -10.5 + n * 3.2, 0.1, z + 1.8, VIRA_FRENTE)
	end

	bancada(g, -25, -14, z + 36.5, z + 39.3)
	movel(g, "Microscopio", -23.5, 3.3, z + 37.8, VIRA_TRAS)
	movel(g, "Frascos", -21, 3.3, z + 38.3, VIRA_TRAS)
	movel(g, "Computador", -17, 3.3, z + 38.2, VIRA_TRAS)
	movel(g, "Cadeira", -17, 0.1, z + 34.5, VIRA_FRENTE)
	movel(g, "Armario", -6, 0.1, z + 38.2, VIRA_TRAS)

	local placa = caixa(g, "PlacaPorta", 0.75, 0.9, 6, 8, z + 37.7, z + 39.8, PRETO)
	texto(placa, Enum.NormalId.Right, "TEST\nROOM\n0" .. i)

	-- Painel externo (sem texto)
	local p = grupo(s, "PainelExterno")
	local zc = z + 15
	caixa(p, "Gabinete", 0.75, 2.4, 0, 2.6, zc - 3.5, zc + 3.5, METAL, M.Metal)
	for n = 0, 5 do
		caixa(p, "Fresta", 2.4, 2.45, 0.6, 2, zc - 3 + n * 0.35, zc - 2.85 + n * 0.35, PRETO)
	end
	local mesa = peca(
		p,
		"Mesa",
		Vector3.new(2.4, 0.3, 7.4),
		CFrame.new(Vector3.new(2, 2.9, zc) + origem) * CFrame.Angles(0, 0, math.rad(-18)),
		CINZA,
		M.Metal
	)
	local function naMesa(nome, x, zl, lx, ly, lz, cor, material)
		return peca(p, nome, Vector3.new(lx, ly, lz), mesa.CFrame * CFrame.new(x, 0.15 + ly / 2, zl), cor, material)
	end
	naMesa("Tela", -0.1, -1.6, 1.7, 0.08, 2.8, TELA)
	for linha = 0, 2 do
		for col = 0, 4 do
			naMesa("Tecla", -0.5 + linha * 0.45, 0.5 + col * 0.4, 0.3, 0.12, 0.28, PRETO)
		end
	end
	for n = 0, 2 do
		naMesa("Luz", -0.8, 0.6 + n * 0.6, 0.25, 0.1, 0.25, ({ VERDE, AZUL, VERMELHO })[n + 1], M.Neon)
	end
	naMesa("Emergencia", 0.2, 3, 0.6, 0.4, 0.6, VERMELHO)

	-- Sala de testes do fundo (se existir)
	local anexas = lab.TestRooms:FindFirstChild("SalasFundo")
	local fundo = anexas and anexas:FindFirstChild("Sala0" .. i)
	if not fundo then return end

	local f = grupo(fundo, "Moderno")
	caixa(f, "Rodape", -60, -59.85, 0, 1, z + 0.5, z + 39.5, METAL, M.Metal)
	for n = 1, 4 do
		caixa(f, "Friso", -60, -59.8, 1, 20, z + n * 8, z + n * 8 + 0.25, CINZA, M.Metal)
	end
	caixa(f, "Arco", -49.6, -48.4, 0, 9, z + 9.5, z + 10.5, BRANCO, M.Metal)
	caixa(f, "Arco", -49.6, -48.4, 0, 9, z + 19.5, z + 20.5, BRANCO, M.Metal)
	caixa(f, "ArcoTopo", -49.6, -48.4, 9, 10, z + 9.5, z + 20.5, BRANCO, M.Metal)
	local sensor = caixa(f, "Sensor", -49.3, -48.7, 8.8, 9, z + 12, z + 18, AZUL, M.Neon)
	spot(sensor, Enum.NormalId.Bottom, 12, 1)

	bancada(f, -57, -47, z + 36.5, z + 39.3)
	movel(f, "Centrifuga", -55, 3.3, z + 37.8, VIRA_TRAS)
	movel(f, "Frascos", -52, 3.3, z + 38, VIRA_TRAS)
	movel(f, "Computador", -49, 3.3, z + 38.2, VIRA_TRAS)
	movel(f, "Servidor", -57.5, 0, z + 2, VIRA_FRENTE)
	movel(f, "Armario", -42, 0, z + 1.6, VIRA_FRENTE)

	local monitor = caixa(f, "MonitorParede", -60, -59.7, 8, 14, z + 24, z + 34, PRETO)
	monitor.Material = M.Metal
	caixa(f, "Imagem", -59.7, -59.65, 8.3, 13.7, z + 24.3, z + 33.7, TELA)
	caixa(f, "SuporteCamera", -59.9, -59, 17, 17.3, z + 1, z + 1.4, METAL, M.Metal)
	caixa(f, "Camera", -59.2, -58, 16.2, 17, z + 0.8, z + 1.8, PRETO)
	caixa(f, "Gravando", -58, -57.95, 16.5, 16.7, z + 1.2, z + 1.4, VERMELHO, M.Neon)
end

local function construirAreasComuns(lab)
	local deco = lab:FindFirstChild("Decorations") or Instance.new("Model")
	deco.Name = "Decorations"
	deco.Parent = lab
	local velho = deco:FindFirstChild("Refino")
	if velho then velho:Destroy() end

	-- Corredor
	local c = grupo(lab.MainCorridor, "Moderno")
	local telas = { [2] = "SETOR B\n← SALAS 01-03", [5] = "SILÊNCIO\nTESTE EM ANDAMENTO" }
	for k = 0, 8 do
		local z = 10 + k * 20
		caixa(c, "Painel", 17.75, 18, 2, 12, z + 2, z + 18, CINZA, M.Metal)
		caixa(c, "Friso", 17.7, 17.75, 6.8, 7, z + 2, z + 18, AZUL, M.Neon)
		if telas[k] then
			local t = caixa(c, "Aviso", 17.5, 17.75, 7.5, 11.5, z + 5, z + 15, TELA)
			texto(t, Enum.NormalId.Left, telas[k])
		end
	end
	for z = 25, 185, 20 do
		caixa(c, "VigaTeto", 0, 18, 19.2, 20, z - 0.4, z + 0.4, METAL, M.Metal)
	end
	for _, y in { { 17, 17.7 }, { 18.2, 18.6 } } do
		caixa(c, "Duto", 16.2, 16.9, y[1], y[2], 0, 190, y[1] == 17 and METAL or AZUL, M.Metal)
	end
	caixa(c, "GradePiso", 15.6, 17, 0, 0.06, 0, 190, METAL, M.DiamondPlate)
	for i = 0, 2 do
		local z = 30 + i * 40
		caixa(c, "Rodape", 0.75, 0.95, 0, 2, z, z + 11.5, METAL, M.Metal)
		caixa(c, "Rodape", 0.75, 0.95, 0, 2, z + 18.5, z + 29.4, METAL, M.Metal)
		caixa(c, "FaixaSala", 0.75, 0.9, 17.8, 18.1, z + 2, z + 28, AZUL, M.Neon)
	end

	-- Recepção
	local r = grupo(lab.Reception, "Moderno")
	for _, x in { -17, -9 } do
		movel(r, "Computador", x, 3.8, 16, VIRA_FRENTE)
		movel(r, "Cadeira", x, 0, 21, VIRA_TRAS)
	end
	for n = 0, 3 do
		movel(r, "Cadeira", -33.5, 0, 6 + n * 4, VIRA_MAIS_X)
	end
	movel(r, "Armario", -33, 0, 28, VIRA_TRAS)
	for n = 0, 7 do
		caixa(r, "Ripa", -30 + n * 3.4, -29 + n * 3.4, 0, 20, 29.3, 29.5, METAL, M.Metal)
	end
	caixa(r, "Pendente", -20, -6, 12, 12.4, 15.5, 16.5, PRETO, M.Metal)
	local luzBalcao = caixa(r, "LuzPendente", -19.8, -6.2, 11.9, 12, 15.7, 16.3, BRANCO, M.Neon)
	spot(luzBalcao, Enum.NormalId.Bottom, 14, 1.2)
	for _, x in { -19, -7.2 } do
		caixa(r, "Cabo", x, x + 0.2, 12.4, 20, 15.9, 16.1, PRETO, M.Metal)
	end

	-- Sala principal (telão sem texto)
	local m = grupo(lab.MainRoom, "Moderno")
	for _, x in { -13, -5 } do
		movel(m, "Cadeira", x, 0, 163, VIRA_FRENTE)
		movel(m, "Cadeira", x, 0, 177, VIRA_TRAS)
	end
	movel(m, "Microscopio", -15, 3.5, 170, VIRA_FRENTE)
	movel(m, "Frascos", -10, 3.5, 170, VIRA_FRENTE)
	movel(m, "Centrifuga", -4, 3.5, 170, VIRA_FRENTE)
	for _, z in { 165, 175 } do
		movel(m, "Microscopio", -34, 3.2, z, VIRA_MAIS_X)
		movel(m, "Frascos", 15, 3.2, z, VIRA_MENOS_X)
	end
	for _, z in { 160, 180 } do
		movel(m, "Cadeira", -30, 0, z, VIRA_MENOS_X)
		movel(m, "Cadeira", 11, 0, z, VIRA_MAIS_X)
	end
	for n = 0, 4 do
		movel(m, "Servidor", -30 + n * 3.6, 0, 151.8, VIRA_FRENTE)
	end
	for _, x0 in { -32, 6 } do
		for n = 0, 2 do
			movel(m, "Armario", x0 + n * 3.2, 0, 188.8, VIRA_TRAS)
		end
	end
	caixa(m, "Telao", -20, 2, 6, 15, 189.6, 190, PRETO, M.Metal)
	caixa(m, "Imagem", -19.5, 1.5, 6.5, 14.5, 189.5, 189.6, TELA)
	for z = 160, 180, 20 do
		caixa(m, "VigaTeto", -36, 0, 19.2, 20, z - 0.4, z + 0.4, METAL, M.Metal)
	end
end

function LabAcabamentoV2.Build()
	local lab = workspace:FindFirstChild("Laboratory")
	assert(lab and lab:GetAttribute("Versao") == 2, "Rode o LabV2 antes")
	origem = lab.Structure.Floor.Piso.Position + Vector3.new(9, 0.2, -95)

	for i = 1, 3 do
		construirSala(lab, i)
	end
	construirAreasComuns(lab)
	aplicarMateriaisEIluminacao(lab)
	print("Laboratório V2: acabamento definitivo concluído")
end

return LabAcabamentoV2