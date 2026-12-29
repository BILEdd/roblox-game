-- ModuleScript: detalhamento do LaboratoryBuilderV3 (chamado por ele, em coordenadas locais)
local Detalhes = {}
local C, V, M = Color3.fromRGB, Vector3.new, Enum.Material
local GRAFITE, METAL, CLARO = C(34, 40, 52), C(96, 108, 126), C(225, 232, 240)
local CIANO, AMARELO, PRETO = C(42, 218, 255), C(255, 190, 62), C(12, 18, 30)
local DESTAQUE = { C(255, 180, 50), C(70, 225, 140), C(170, 110, 240) }

local function caixa(pai, nome, x1, x2, y1, y2, z1, z2, cor, material, transparencia)
	local p = Instance.new("Part")
	p.Name, p.Size = nome, V(x2 - x1, y2 - y1, z2 - z1)
	p.CFrame = CFrame.new((x1 + x2) / 2, (y1 + y2) / 2, (z1 + z2) / 2)
	p.Color, p.Material, p.Transparency = cor, material or M.SmoothPlastic, transparencia or 0
	p.Anchored = true
	p.Parent = pai
	return p
end

-- peça só de enfeite: não colide com ninguém
local function enfeite(...)
	local p = caixa(...)
	p.CanCollide, p.CanTouch, p.CastShadow = false, false, false
	return p
end

local function texto(p, face, conteudo, cor)
	local gui = Instance.new("SurfaceGui")
	gui.Face, gui.PixelsPerStud, gui.LightInfluence = face, 40, 0
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.Parent = p
	local t = Instance.new("TextLabel")
	t.Size, t.BackgroundTransparency = UDim2.fromScale(1, 1), 1
	t.Font, t.TextScaled, t.Text, t.TextColor3 = Enum.Font.Code, true, conteudo, cor or CIANO
	t.Parent = gui
	return t
end

local function placa(pai, nome, x1, x2, y1, y2, z1, z2, face, conteudo, cor)
	local p = enfeite(pai, nome, x1, x2, y1, y2, z1, z2, PRETO)
	texto(p, face, conteudo, cor)
	return p
end

local function bancada(pai, x1, x2, z1, z2)
	caixa(pai, "Tampo", x1, x2, 3, 3.35, z1, z2, CLARO, M.Marble)
	caixa(pai, "Gabinete", x1 + 0.3, x2 - 0.3, 0.42, 3, z1 + 0.3, z2 - 0.3, GRAFITE, M.Metal)
end

local function microscopio(pai, x, z)
	enfeite(pai, "Base", x - 0.6, x + 0.6, 3.35, 3.6, z - 0.7, z + 0.7, CLARO, M.Metal)
	enfeite(pai, "Braco", x - 0.15, x + 0.15, 3.6, 5, z - 0.6, z - 0.3, CLARO, M.Metal)
	enfeite(pai, "Tubo", x - 0.2, x + 0.2, 4.5, 5.4, z - 0.4, z + 0.1, PRETO, M.Metal)
	enfeite(pai, "Platina", x - 0.45, x + 0.45, 4, 4.12, z - 0.4, z + 0.45, PRETO, M.Metal)
end

local function frascos(pai, x, z)
	for i, cor in { C(40, 140, 255), C(70, 220, 110), C(170, 110, 240), C(255, 180, 50) } do
		local fx = x + i * 0.55
		enfeite(pai, "Liquido", fx - 0.14, fx + 0.14, 3.35, 4, z - 0.14, z + 0.14, cor, M.Neon)
		enfeite(pai, "Vidro", fx - 0.18, fx + 0.18, 3.35, 4.6, z - 0.18, z + 0.18, CLARO, M.Glass, 0.65)
	end
end

-- acabamento em pixel: superfícies chapadas, piso quadriculado e fonte 8-bit
local function pixelar(lab, pasta)
	for _, z in { { 0, 30, -36, 0 }, { 0, 192, 0, 18 }, { 150, 192, -60, 0 } } do
		for x = z[3], z[4] - 6, 6 do
			for pz = z[1], z[2] - 6, 6 do
				if ((x - z[3]) // 6 + (pz - z[1]) // 6) % 2 == 0 then
					enfeite(pasta, "PixelPiso", x, x + 6, 0.43, 0.45, pz, pz + 6, C(110, 122, 145))
				end
			end
		end
	end
	local cores = { CIANO, C(60, 110, 235), C(170, 110, 240) }
	for z = 2, 186, 4 do -- faixa de pixels no corredor
		enfeite(pasta, "PixelParede", 17.4, 17.55, 5 + (z // 4) % 2, 6 + (z // 4) % 2, z, z + 2, cores[(z // 4) % 3 + 1], M.Neon)
	end
	for _, d in lab:GetDescendants() do
		if d:IsA("BasePart") and d.Material ~= M.Neon and d.Material ~= M.Glass then
			d.Material = M.SmoothPlastic
		elseif d:IsA("TextLabel") then
			d.Font = Enum.Font.Arcade
		end
	end
end

function Detalhes.Montar(lab)
	local pasta = Instance.new("Model")
	pasta.Name, pasta.Parent = "Detalhes", lab

	-- corredor: tubulações, calha de cabos, ventilação, painéis e setores
	for i, cor in { METAL, CIANO, AMARELO } do
		enfeite(pasta, "Tubo", 14.5 + i * 0.8, 15 + i * 0.8, 17.4, 17.9, 0, 190, cor, M.Metal)
	end
	enfeite(pasta, "Calha", 0.4, 2.4, 17.8, 18, 0, 190, GRAFITE, M.DiamondPlate)
	for z = 4, 184, 12 do
		enfeite(pasta, "Painel", 17.8, 18, 1.5, 12, z, z + 11, C(196, 206, 220), M.Metal)
		enfeite(pasta, "Junta", 17.75, 17.8, 1.5, 12, z + 11, z + 11.2, GRAFITE, M.Metal)
		for k = 0, 3 do
			enfeite(pasta, "Ventilacao", 17.7, 17.8, 13 + k * 0.5, 13.25 + k * 0.5, z + 3, z + 8, PRETO, M.Metal)
		end
	end
	for _, s in {
		{ 18, "← RECEPÇÃO\n← LAB. DE ANÁLISE" }, { 50, "← SALA 01\nCONTENÇÃO" }, { 90, "← SALA 02\nCONTENÇÃO" },
		{ 130, "← SALA 03\nCONTENÇÃO" }, { 164, "CENTRO DE\nMONITORAMENTO →" },
	} do
		placa(pasta, "Setor", 17.55, 17.75, 7, 11, s[1] - 5, s[1] + 5, Enum.NormalId.Left, s[2])
	end

	-- salas e câmaras, cada uma com sua cor
	for n = 1, 3 do
		local z, cor = 30 + (n - 1) * 40, DESTAQUE[n]
		placa(pasta, "PlacaPorta", -0.95, -0.8, 11, 14, z + 16, z + 24, Enum.NormalId.Right,
			"SALA 0" .. n .. "\nACESSO RESTRITO", cor)
		for k = 0, 7 do -- faixa de segurança na soleira
			enfeite(pasta, "Faixa", -0.8, 0.6, 0.43, 0.47, z + 16.8 + k * 0.8, z + 17.6 + k * 0.8,
				k % 2 == 0 and AMARELO or PRETO)
		end
		for _, zz in { z + 0.5, z + 39.3 } do
			enfeite(pasta, "FaixaCor", -36, -2, 13.6, 14, zz, zz + 0.2, cor, M.Neon)
		end
		for _, b in { { 5, 17.1 }, { 22.9, 35 } } do -- moldura do vidro reforçado
			for _, y in { 4.8, 14.2 } do
				enfeite(pasta, "Moldura", -37.7, -36.8, y - 0.25, y + 0.25, z + b[1], z + b[2], METAL, M.Metal)
			end
			for _, zz in { b[1], (b[1] + b[2]) / 2, b[2] } do
				enfeite(pasta, "Montante", -37.7, -36.8, 4.8, 14.2, z + zz - 0.12, z + zz + 0.12, METAL, M.Metal)
			end
		end
		for _, zz in { z + 4, z + 36 } do
			enfeite(pasta, "Duto", -59.4, -38, 17.8, 18.8, zz - 0.5, zz + 0.5, METAL, M.DiamondPlate)
		end
		placa(pasta, "Sinais" .. n, -59.5, -59.3, 7, 11, z + 8, z + 16, Enum.NormalId.Right, "SINAIS VITAIS", cor)
		placa(pasta, "Cobaia", -59.5, -59.3, 12, 14, z + 16, z + 24, Enum.NormalId.Right, "COBAIA 0" .. n, cor)
		for _, x in { -28, -10 } do -- luz ambiente na cor da sala
			local foco = enfeite(pasta, "FocoSala", x - 1.5, x + 1.5, 19.7, 20, z + 19.5, z + 20.5, cor, M.Neon)
			local ambiente = Instance.new("PointLight")
			ambiente.Color, ambiente.Range, ambiente.Brightness, ambiente.Parent = cor:Lerp(CLARO, 0.55), 20, 0.45, foco
		end
		local alerta = enfeite(pasta, "Alerta" .. n, -37.9, -37.6, 16, 17, z + 19, z + 21, cor, M.Neon)
		local luz = Instance.new("PointLight")
		luz.Color, luz.Range, luz.Brightness, luz.Parent = cor, 18, 0.5, alerta
	end

	-- laboratório de análise (ao lado da recepção)
	for _, z in { 6, 22 } do
		bancada(pasta, -56, -42, z - 1.5, z + 1.5)
		microscopio(pasta, -53, z)
		frascos(pasta, -50, z)
		microscopio(pasta, -45, z)
	end
	for k = 0, 2 do
		local z = 4 + k * 8
		caixa(pasta, "Estante", -60, -58.5, 0.42, 9, z, z + 6, GRAFITE, M.Metal)
		for y = 2, 8, 2 do
			enfeite(pasta, "Amostra", -58.5, -58.2, y, y + 0.9, z + 0.6, z + 5.4, DESTAQUE[(y // 2) % 3 + 1], M.Glass, 0.3)
		end
	end
	placa(pasta, "PlacaAnalise", -52, -38, 12, 15, 0.1, 0.4, Enum.NormalId.Back, "LABORATÓRIO DE ANÁLISE")
	local luzAnalise = enfeite(pasta, "Luminaria", -53, -45, 19.6, 20, 10, 18, CLARO, M.Neon)
	local l = Instance.new("PointLight")
	l.Range, l.Brightness, l.Parent = 30, 0.8, luzAnalise

	-- centro de monitoramento
	for i, x in { -20, -8, 4 } do
		bancada(pasta, x - 4, x + 4, 174, 177)
		for _, dx in { -2.2, 2.2 } do
			placa(pasta, "Monitor", x + dx - 1.8, x + dx + 1.8, 3.8, 6.2, 176, 176.3, Enum.NormalId.Front,
				"SALA 0" .. i .. "\n> ONLINE")
		end
		enfeite(pasta, "Teclado", x - 1.5, x + 1.5, 3.35, 3.5, 174.4, 175.4, PRETO)
		local ex = -4 + (i - 1) * 8
		placa(pasta, "Estado" .. i, ex - 3.6, ex + 3.6, 7, 12, 189, 189.4, Enum.NormalId.Front,
			"SALA 0" .. i .. "\nCobaia estável", DESTAQUE[i])
	end
	pixelar(lab, pasta)
end

return Detalhes
