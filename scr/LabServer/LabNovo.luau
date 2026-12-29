-- ModuleScript: laboratório novo (salão de operações + 3 câmaras de isolamento)
-- Studio em modo Edit, barra de comando:
--   require(game.ServerScriptService.LabServer.LabNovo).Build()
local LabNovo = {}
local C, V, M = Color3.fromRGB, Vector3.new, Enum.Material
local CONCRETO, PISO_ESC, METAL, ESCURO = C(190, 196, 198), C(62, 70, 74), C(48, 56, 62), C(20, 24, 28)
local TURQUESA, AMBAR, BRANCO = C(120, 245, 230), C(255, 190, 60), C(225, 232, 232)

function LabNovo.Build()
	local antigo = workspace:FindFirstChild("Laboratory")
	if antigo then -- guarda o anterior em ServerStorage (nada é apagado)
		antigo.Name = "Laboratory_backup"
		antigo.Parent = game:GetService("ServerStorage")
	end
	local spawnLoc = workspace:FindFirstChildWhichIsA("SpawnLocation", true)
	local base = spawnLoc and spawnLoc.Position or Vector3.zero
	local O = V(base.X, base.Y + 1, base.Z + 30)

	local function grupo(pai, nome)
		local m = Instance.new("Model")
		m.Name, m.Parent = nome, pai
		return m
	end
	local function peca(pai, nome, tam, pos, cor, mat, transp)
		local p = Instance.new("Part")
		p.Name, p.Size, p.Color, p.Material = nome, tam, cor, mat or M.SmoothPlastic
		p.CFrame = CFrame.new(O + pos)
		p.Anchored, p.Transparency = true, transp or 0
		p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		p.Parent = pai
		return p
	end
	local function caixa(pai, nome, x1, x2, y1, y2, z1, z2, cor, mat, transp)
		return peca(pai, nome, V(x2 - x1, y2 - y1, z2 - z1), V((x1 + x2) / 2, (y1 + y2) / 2, (z1 + z2) / 2), cor, mat, transp)
	end
	local function disco(pai, nome, diametro, altura, pos, cor, mat, transp)
		local p = peca(pai, nome, V(altura, diametro, diametro), pos, cor, mat, transp)
		p.Shape = Enum.PartType.Cylinder
		p.CFrame *= CFrame.Angles(0, 0, math.rad(90))
		return p
	end
	local function luz(p, cor, alcance, brilho)
		local l = Instance.new("PointLight")
		l.Color, l.Range, l.Brightness, l.Shadows, l.Parent = cor, alcance, brilho, true, p
	end
	local function placa(p, face, texto, cor)
		local g = Instance.new("SurfaceGui")
		g.Face, g.SizingMode, g.PixelsPerStud = face, Enum.SurfaceGuiSizingMode.PixelsPerStud, 50
		g.LightInfluence, g.Parent = 0.2, p
		local t = Instance.new("TextLabel")
		t.Size, t.BackgroundTransparency = UDim2.fromScale(1, 1), 1
		t.Text, t.TextColor3, t.TextScaled, t.Font = texto, cor, true, Enum.Font.GothamBold
		t.Parent = g
	end

	local lab = grupo(workspace, "Laboratory")
	lab:SetAttribute("Versao", 3)
	lab:SetAttribute("Entrada", O + V(22, 3.5, 6))
	local estrutura = grupo(lab, "Structure")
	local piso, paredes, portas = grupo(estrutura, "Floor"), grupo(estrutura, "Walls"), grupo(estrutura, "Doors")
	local salas = grupo(lab, "TestRooms")
	local fundos = grupo(salas, "SalasFundo")

	caixa(piso, "Piso", -28, 34, -1, 0, 0, 108, PISO_ESC, M.Concrete)
	caixa(paredes, "Teto", -28, 34, 16, 17, 0, 108, ESCURO, M.Metal)
	caixa(paredes, "Fundo", 34, 35, 0, 16, 0, 108, METAL, M.Metal)
	caixa(paredes, "Norte", -28, 34, 0, 16, -1, 0, METAL, M.Metal)
	caixa(paredes, "Sul", -28, 34, 0, 16, 108, 109, METAL, M.Metal)

	for z = 8, 100, 18 do -- luminárias e painéis do salão
		local l = caixa(paredes, "Lampada", 14, 16, 15.8, 16, z - 3, z + 3, C(200, 230, 228), M.Neon)
		luz(l, C(190, 225, 225), 26, 0.7)
		caixa(paredes, "Viga", 0, 34, 15, 16, z + 8, z + 9, METAL, M.Metal)
		caixa(paredes, "Friso", 33.8, 34, 10, 10.25, z - 7, z + 7, TURQUESA, M.Neon)
		caixa(paredes, "PainelParede", 33.6, 34, 1, 9, z - 6, z + 6, C(38, 45, 50), M.DiamondPlate)
	end

	for n = 1, 3 do
		local z0 = (n - 1) * 36
		local zc = z0 + 18
		local area = grupo(fundos, "Sala0" .. n)
		-- interior claro e liso
		caixa(area, "Chao", -27, -0.6, 0, 0.05, z0 + 0.6, z0 + 35.4, BRANCO, M.Concrete)
		caixa(area, "ParedeFundo", -28, -27, 0, 14, z0, z0 + 36, CONCRETO, M.Concrete)
		caixa(area, "ParedeA", -27, -0.6, 0, 14, z0, z0 + 0.6, CONCRETO, M.Concrete)
		caixa(area, "ParedeB", -27, -0.6, 0, 14, z0 + 35.4, z0 + 36, CONCRETO, M.Concrete)
		caixa(area, "Forro", -28, 0, 14, 16, z0, z0 + 36, ESCURO, M.Metal)
		caixa(area, "Plataforma", -18, -12, 0, 0.06, zc - 3, zc + 3, C(175, 182, 184), M.Metal)
		for _, dz in { -9, 9 } do
			local l = caixa(area, "Lampada", -17, -11, 13.9, 14, zc + dz - 1, zc + dz + 1, C(235, 250, 250), M.Neon)
			luz(l, C(225, 245, 250), 28, 0.9)
		end
		-- frente: mureta, vidro, verga e vão da porta (z0+29 a z0+34)
		caixa(area, "Mureta", -0.6, 0.6, 0, 3, z0, z0 + 29, METAL, M.Metal)
		caixa(area, "Vidro", -0.15, 0.15, 3, 11, z0 + 1, z0 + 28, C(170, 225, 230), M.Glass, 0.82)
		caixa(area, "Verga", -0.6, 0.6, 11, 16, z0, z0 + 29, METAL, M.Metal)
		caixa(area, "Pilar", -0.6, 0.6, 3, 11, z0, z0 + 1, ESCURO, M.Metal)
		caixa(area, "Pilar", -0.6, 0.6, 3, 11, z0 + 28, z0 + 29, ESCURO, M.Metal)
		caixa(area, "SobrePorta", -0.6, 0.6, 10.5, 16, z0 + 29, z0 + 34, METAL, M.Metal)
		caixa(area, "Canto", -0.6, 0.6, 0, 16, z0 + 34, z0 + 36, METAL, M.Metal)
		local faixa = caixa(area, "Placa", 0.62, 0.72, 12, 14, zc - 9, zc + 5, ESCURO)
		placa(faixa, Enum.NormalId.Right, "ISOLAMENTO 0" .. n, TURQUESA)

		local porta = grupo(portas, "Porta0" .. n)
		caixa(porta, "Folha", -0.3, 0.3, 0, 10, z0 + 29, z0 + 34, METAL, M.DiamondPlate)
		caixa(porta, "Luz", 0.4, 0.6, 10.1, 10.4, z0 + 29, z0 + 34, C(230, 60, 60), M.Neon)
		for _, b in { { "BotaoFora", 0.8, z0 + 34.6 }, { "BotaoDentro", -0.8, z0 + 28.4 } } do
			local botao = peca(porta, b[1], V(0.3, 1.2, 0.8), V(b[2], 4, b[3]), AMBAR, M.Neon)
			local pp = Instance.new("ProximityPrompt")
			pp.ActionText, pp.ObjectText, pp.RequiresLineOfSight = "Abrir", "Câmara 0" .. n, false
			pp.Parent = botao
		end

		-- console inclinado na frente do vidro
		local painel = grupo(grupo(salas, "TestRoom" .. n), "PainelExterno")
		caixa(painel, "Gabinete", 0.8, 3.4, 0, 3, zc - 6, zc + 6, ESCURO, M.Metal)
		local mesa = peca(painel, "Mesa", V(3.2, 0.3, 12.4), V(2.4, 3.3, zc), METAL, M.Metal)
		mesa.CFrame *= CFrame.Angles(0, 0, math.rad(-14))
		for i, b in { { "ADMITIR", TURQUESA }, { "ESTADO", BRANCO }, { "MUTAR", AMBAR } } do
			local tecla = peca(painel, "Tecla", V(1.8, 0.2, 2.6), V(0, 0, 0), C(28, 36, 40), M.Metal)
			tecla.CFrame = mesa.CFrame * CFrame.new(0.2, 0.25, (i - 2) * 3.4)
			local barra = peca(painel, "Indicador", V(0.25, 0.1, 1.6), V(0, 0, 0), b[2], M.Neon)
			barra.CFrame = tecla.CFrame * CFrame.new(-0.55, 0.14, 0)
			local g = Instance.new("SurfaceGui")
			g.Face, g.SizingMode, g.PixelsPerStud, g.Parent = Enum.NormalId.Top, Enum.SurfaceGuiSizingMode.PixelsPerStud, 50, tecla
			local t = Instance.new("TextLabel")
			t.AnchorPoint, t.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.6, 0.5)
			t.Size, t.Rotation = UDim2.fromOffset(110, 26), 90
			t.BackgroundTransparency, t.Text, t.TextColor3 = 1, b[1], b[2]
			t.Font, t.TextScaled, t.Parent = Enum.Font.GothamBold, true, g
		end
	end

	-- cápsulas de contenção no fundo do salão
	local capsulas = grupo(lab, "Capsulas")
	for i, z in { 20, 34, 74 } do
		disco(capsulas, "Base", 6, 3, V(29, 1.5, z), ESCURO, M.Metal)
		disco(capsulas, "Anel", 5.2, 0.3, V(29, 3.15, z), TURQUESA, M.Neon)
		disco(capsulas, "Vidro", 4.6, 8, V(29, 7.3, z), C(170, 235, 235), M.Glass, 0.8)
		disco(capsulas, "Tampa", 6, 1.4, V(29, 12, z), ESCURO, M.Metal)
		for _, dz in { -2.6, 2.6 } do
			caixa(capsulas, "Tubo", 30.6, 31, 3, 15, z + dz - 0.2, z + dz + 0.2, TURQUESA, M.Neon)
		end
		local nucleo = peca(capsulas, "Especime", V(1.2, 1.2, 1.2), V(29, 7.5, z), C(105, 45, 90), M.Fabric)
		nucleo.Shape = Enum.PartType.Ball
		luz(nucleo, TURQUESA, 12, 1.4)
		for k = 1, 8 do
			local pata = peca(capsulas, "Pata", V(0.14, 0.14, 1.6), V(0, 0, 0), C(45, 25, 40))
			pata.CFrame = nucleo.CFrame * CFrame.Angles(math.rad((k % 2) * 50 - 25), math.rad(k * 45 + i * 15), 0) * CFrame.new(0, 0, -1.1)
		end
	end

	-- operações: bancada, prateleiras com frascos e placas
	local mobilia = grupo(lab, "Mobilia")
	caixa(mobilia, "Bancada", 30, 33.6, 0, 3, 46, 64, C(40, 46, 52), M.Metal)
	caixa(mobilia, "Tampo", 29.8, 33.8, 3, 3.3, 45.8, 64.2, C(110, 120, 126), M.Metal)
	local cores = { C(230, 190, 110), C(160, 90, 220), TURQUESA, BRANCO }
	for _, y in { 6, 8.5 } do
		caixa(mobilia, "Prateleira", 32, 33.6, y, y + 0.2, 46, 64, METAL, M.Metal)
		for k = 0, 11 do
			disco(mobilia, "Frasco", 0.8, 1.2, V(32.8, y + 0.8, 47 + k * 1.45), cores[k % 4 + 1], M.Glass, 0.25)
		end
	end
	placa(caixa(mobilia, "Operacoes", 33.4, 33.6, 11, 13, 48, 62, ESCURO), Enum.NormalId.Left, "OPERAÇÕES", BRANCO)
	placa(caixa(mobilia, "Socorro", 33.4, 33.6, 5, 9, 86, 90, C(35, 120, 80)), Enum.NormalId.Left, "✚", BRANCO)

	-- a iluminação "Future" só pode ser trocada pelo editor/barra de comando
	pcall(function()
		game:GetService("Lighting").Technology = Enum.Technology.Future
	end)
	print("[LabNovo] pronto. Salve o lugar (Ctrl+S).")
end

return LabNovo
