-- ModuleScript: laboratório V2 (rodar pela barra de comando, com o jogo parado)
local LabV2 = {}

local PISO, H = 0.4, 20
local CLARO = Color3.fromRGB(216, 219, 224)
local PAREDE = Color3.fromRGB(145, 150, 162)
local MOLDURA = Color3.fromRGB(62, 66, 76)
local ESCURO = Color3.fromRGB(38, 41, 48)
local CHAO = Color3.fromRGB(205, 208, 212)
local CIANO = Color3.fromRGB(70, 200, 255)
local VERDE = Color3.fromRGB(70, 220, 110)
local VERMELHO = Color3.fromRGB(230, 55, 55)
local AMARELO = Color3.fromRGB(245, 205, 50)

local M = Enum.Material

local function grupo(pai, nome)
	local m = pai:FindFirstChild(nome)
	if not m then
		m = Instance.new("Model")
		m.Name = nome
		m.Parent = pai
	end
	return m
end

function LabV2.Build()
	-- guarda o laboratório antigo em ServerStorage em vez de apagar
	local antigo = workspace:FindFirstChild("Laboratory")
	if antigo then
		if antigo:GetAttribute("Versao") == 2 then
			antigo:Destroy()
		else
			antigo.Name = "Laboratory_antigo"
			antigo.Parent = game:GetService("ServerStorage")
		end
	end

	local lab = Instance.new("Model")
	lab.Name = "Laboratory"
	lab:SetAttribute("Versao", 2)
	lab.Parent = workspace

	local estrutura = grupo(lab, "Structure")
	local piso = grupo(estrutura, "Floor")
	local paredes = grupo(estrutura, "Walls")
	local teto = grupo(estrutura, "Ceiling")
	local portas = grupo(estrutura, "Doors")
	local salas = grupo(lab, "TestRooms")
	local recepcao = grupo(lab, "Reception")
	local corredor = grupo(lab, "MainCorridor")
	local principal = grupo(lab, "MainRoom")

	-- entrada 20 studs à frente do spawn
	local spawnLoc = workspace:FindFirstChildWhichIsA("SpawnLocation", true)
	local base = spawnLoc and spawnLoc.Position or Vector3.zero
	local origem = Vector3.new(base.X - 9, PISO, base.Z + 20)

	local function peca(pai, nome, tam, cf, cor, material, classe)
		local p = Instance.new(classe or "Part")
		p.Name = nome
		p.Size = tam
		p.CFrame = cf + origem
		p.Color = cor
		p.Material = material or M.SmoothPlastic
		p.Anchored = true
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		p.Parent = pai
		return p
	end

	-- caixa definida pelos limites: x1..x2, y1..y2 (acima do piso), z1..z2
	local function caixa(pai, nome, x1, x2, y1, y2, z1, z2, cor, material)
		return peca(pai, nome, Vector3.new(x2 - x1, y2 - y1, z2 - z1),
			CFrame.new((x1 + x2) / 2, (y1 + y2) / 2, (z1 + z2) / 2), cor, material)
	end

	local function cilindro(pai, x, y, z, altura, diametro, cor, material)
		local p = peca(pai, "Cilindro", Vector3.new(altura, diametro, diametro),
			CFrame.new(x, y, z) * CFrame.Angles(0, 0, math.rad(90)), cor, material)
		p.Shape = Enum.PartType.Cylinder
		return p
	end

	local function texto(p, face, conteudo, corTexto)
		local gui = Instance.new("SurfaceGui")
		gui.Face = face
		gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		gui.PixelsPerStud = 40
		gui.Parent = p
		local t = Instance.new("TextLabel")
		t.Size = UDim2.fromScale(1, 1)
		t.BackgroundTransparency = 1
		t.Text = conteudo
		t.TextColor3 = corTexto or Color3.new(1, 1, 1)
		t.Font = Enum.Font.GothamBold
		t.TextScaled = true
		t.Parent = gui
	end

	local function luminaria(pai, x, z, lx, lz)
		local p = caixa(pai, "Luminaria", x - lx / 2, x + lx / 2, H - 0.4, H,
			z - lz / 2, z + lz / 2, Color3.new(1, 1, 1), M.Neon)
		local luz = Instance.new("PointLight")
		luz.Range = 32
		luz.Brightness = 0.6
		luz.Parent = p
	end

	-- mesa de controle inclinada; lado = 1 inclina para +X, -1 para -X
	local function console(pai, x, z, lado)
		caixa(pai, "Pe", x - 0.6, x + 0.6, 0, 3, z - 1.2, z + 1.2, MOLDURA, M.Metal)
		local mesa = peca(pai, "Console", Vector3.new(3, 0.5, 8),
			CFrame.new(x, 3.4, z) * CFrame.Angles(0, 0, math.rad(-22 * lado)), CLARO, M.Metal)
		local cores = { CIANO, VERMELHO, VERDE, AMARELO }
		for linha = 0, 1 do
			for col = 0, 3 do
				local b = peca(pai, "Botao", Vector3.new(0.9, 0.2, 1.3),
					CFrame.new(), cores[(col + linha) % 4 + 1], M.Neon)
				b.CFrame = mesa.CFrame * CFrame.new(-0.7 + linha * 1.4, 0.35, -2.7 + col * 1.8)
			end
		end
	end

	-------------------------------------------------- piso, teto e casca
	caixa(piso, "Piso", -36, 18, -PISO, 0, 0, 190, CHAO, M.Concrete)
	for z = 4, 188, 4 do
		caixa(piso, "Rejunte", 0, 18, 0, 0.02, z - 0.06, z + 0.06, PAREDE)
	end
	for x = 4, 16, 4 do
		caixa(piso, "Rejunte", x - 0.06, x + 0.06, 0, 0.02, 0, 190, PAREDE)
	end
	caixa(teto, "Teto", -36, 18, H, H + 0.6, 0, 190, CLARO, M.Plaster)

	caixa(paredes, "Esquerda", -37, -36, 0, H, 0, 190, PAREDE, M.Concrete)
	caixa(paredes, "Direita", 18, 19, 0, H, 0, 190, PAREDE, M.Concrete)
	caixa(paredes, "Fundo", -36, 18, 0, H, 190, 191, PAREDE, M.Concrete)
	caixa(paredes, "FrenteA", -36, 2, 0, H, -1, 0, PAREDE, M.Concrete)
	caixa(paredes, "FrenteB", 16, 18, 0, H, -1, 0, PAREDE, M.Concrete)
	caixa(paredes, "SobreEntrada", 2, 16, 14, H, -1, 0, PAREDE, M.Concrete)

	-------------------------------------------------- corredor
	for z = 30, 150, 20 do
		caixa(corredor, "Coluna", 17, 18, 0, H, z - 0.8, z + 0.8, MOLDURA, M.Metal)
	end
	caixa(corredor, "Viga", 17.4, 18, 14, 15.4, 0, 190, MOLDURA, M.Metal)
	caixa(corredor, "Rodape", 17.6, 18, 0, 1, 0, 190, ESCURO, M.Metal)
	for z = 15, 175, 20 do
		luminaria(corredor, 9, z, 3, 8)
	end

	-------------------------------------------------- recepção
	caixa(recepcao, "Balcao", -20, -6, 0, 3.4, 14, 18, ESCURO, M.Metal)
	caixa(recepcao, "Tampo", -20.5, -5.5, 3.4, 3.8, 13.5, 18.5, CLARO, M.Marble)
	caixa(recepcao, "Faixa", -20, -6, 2, 2.4, 13.9, 14, CIANO, M.Neon)
	local placa = caixa(recepcao, "Placa", -30, -6, 10, 15, 28.9, 29.5, ESCURO)
	texto(placa, Enum.NormalId.Front, "LABORATÓRIO", CIANO)
	local fachada = caixa(recepcao, "Fachada", -1, 17, 15, 19, -1.3, -1, ESCURO)
	texto(fachada, Enum.NormalId.Front, "LABORATÓRIO", CIANO)
	luminaria(recepcao, -13, 14, 12, 3)

	-------------------------------------------------- salas de teste
	for i = 1, 3 do
		local sala = grupo(salas, "TestRoom" .. i)
		local z = 30 + (i - 1) * 40

		-- parede lateral e piso interno
		caixa(sala, "Divisoria", -36, -0.75, 0, H, z - 0.5, z + 0.5, CLARO)
		caixa(sala, "PisoSala", -36, -0.75, 0, 0.1, z + 0.5, z + 39.5,
			Color3.fromRGB(180, 184, 192), M.DiamondPlate)

		-- fachada com vãos da janela e da porta
		local function frente(y1, y2, z1, z2)
			caixa(sala, "Fachada", -0.75, 0.75, y1, y2, z + z1, z + z2, PAREDE, M.Concrete)
		end
		frente(0, H, 0, 3)
		frente(0, 3, 3, 27)
		frente(14, H, 3, 27)
		frente(0, H, 27, 30)
		frente(11, H, 30, 37)
		frente(0, H, 37, 40)

		-- janelão com moldura e cantos chanfrados
		local vidro = caixa(sala, "Vidro", -0.15, 0.15, 3, 14, z + 3, z + 27,
			Color3.fromRGB(190, 225, 255), M.Glass)
		vidro.Transparency = 0.8
		local function moldura(y1, y2, z1, z2)
			caixa(sala, "Moldura", -1.1, 1.1, y1, y2, z + z1, z + z2, MOLDURA, M.Metal)
		end
		moldura(2.4, 3, 2.4, 27.6)
		moldura(14, 14.6, 2.4, 27.6)
		moldura(3, 14, 2.4, 3)
		moldura(3, 14, 27, 27.6)
		local cantos = {
			{ 4.5, 4.5, CFrame.Angles(0, math.pi, 0) },
			{ 4.5, 25.5, CFrame.new() },
			{ 12.5, 4.5, CFrame.Angles(math.pi, 0, 0) },
			{ 12.5, 25.5, CFrame.Angles(0, 0, math.pi) },
		}
		for _, c in cantos do
			peca(sala, "Canto", Vector3.new(2.2, 3, 3),
				CFrame.new(0, c[1], z + c[2]) * c[3], MOLDURA, M.Metal, "WedgePart")
		end

		console(sala, 2.6, z + 15, 1)

		-- porta deslizante
		local porta = grupo(portas, "Door" .. i)
		caixa(porta, "Folha", -0.3, 0.3, 0, 11, z + 30, z + 37, ESCURO, M.Metal)
		caixa(sala, "BatenteA", -1.1, 1.1, 0, 11.6, z + 29.4, z + 30, MOLDURA, M.Metal)
		caixa(sala, "BatenteB", -1.1, 1.1, 0, 11.6, z + 37, z + 37.6, MOLDURA, M.Metal)
		caixa(sala, "Verga", -1.1, 1.1, 11, 11.6, z + 30, z + 37, MOLDURA, M.Metal)
		caixa(porta, "Luz", 0.75, 1, 12.2, 12.8, z + 31.5, z + 35.5, VERMELHO, M.Neon)

		for _, b in { { "BotaoFora", 0.95 }, { "BotaoDentro", -0.95 } } do
			local botao = caixa(porta, b[1], b[2] - 0.2, b[2] + 0.2, 4, 5,
				z + 28, z + 29, CIANO, M.Neon)
			local prompt = Instance.new("ProximityPrompt")
			prompt.ActionText = "Abrir / Fechar"
			prompt.ObjectText = "Sala " .. i
			prompt.MaxActivationDistance = 8
			prompt.Parent = botao
		end

		local numero = caixa(sala, "Numero", 0.75, 1, 14.5, 17, z + 30, z + 37, ESCURO)
		texto(numero, Enum.NormalId.Right, "TESTE 0" .. i)

		-- teto da sala
		luminaria(sala, -12, z + 20, 1.2, 28)
		luminaria(sala, -26, z + 20, 1.2, 28)

		-- parede do fundo: janela de observação, painéis e porta falsa
		caixa(sala, "MolduraFundo", -36, -35.6, 4, 13, z + 5, z + 25, MOLDURA, M.Metal)
		caixa(sala, "VisorFundo", -35.6, -35.5, 5, 12, z + 6, z + 24,
			Color3.fromRGB(95, 115, 135), M.Glass)
		console(sala, -33.5, z + 10, 1)
		console(sala, -33.5, z + 20, 1)
		caixa(sala, "PortaFundo", -36, -35.7, 0, 10, z + 28, z + 33, ESCURO, M.Metal)
		for n = 0, 5 do
			caixa(sala, "Indicador", -36, -35.7, 6 + (n % 3) * 1.4, 7 + (n % 3) * 1.4,
				z + 35 + math.floor(n / 3) * 1.6, z + 36 + math.floor(n / 3) * 1.6,
				n < 3 and VERMELHO or VERDE, M.Neon)
		end

		-- aviso amarelo
		local aviso = caixa(sala, "Aviso", -22, -15, 8, 12, z + 0.5, z + 0.7, AMARELO)
		texto(aviso, Enum.NormalId.Back, "SORRIA\nVOCÊ ESTÁ SENDO FILMADO", ESCURO)

		-- saídas de ventilação
		for _, x in { -28, -14 } do
			caixa(sala, "Duto", x - 2.5, x + 2.5, 8, 13, z + 39.2, z + 39.5, MOLDURA, M.Metal)
			for y = 8.6, 12.4, 0.9 do
				caixa(sala, "Grade", x - 2.2, x + 2.2, y, y + 0.3, z + 39.1, z + 39.2, ESCURO, M.Metal)
			end
		end

		-- máquinas e tubulação
		cilindro(sala, -31, 2.5, z + 4, 5, 3, Color3.fromRGB(165, 40, 45), M.Metal)
		cilindro(sala, -31, 5.3, z + 4, 0.6, 2, MOLDURA, M.Metal)
		caixa(sala, "Gerador", -27, -23, 0, 3, z + 1, z + 4, ESCURO, M.Metal)
		caixa(sala, "Tela", -26.5, -23.5, 1, 2.4, z + 4, z + 4.1, VERDE, M.Neon)
		cilindro(sala, -35, H / 2, z + 2, H, 1.2, PAREDE, M.Metal)
		cilindro(sala, -35, H / 2, z + 3.8, H, 0.7, MOLDURA, M.Metal)
	end

	-- fecha a última sala
	caixa(salas.TestRoom3, "DivisoriaFinal", -36, 0.75, 0, H, 149.5, 150.5, CLARO)

	-------------------------------------------------- sala principal
	for _, x in { -34, 15 } do
		caixa(principal, "Bancada", x - 1.5, x + 1.5, 0, 3.2, 156, 184, MOLDURA, M.Metal)
		local lado = x < 0 and 1 or -1
		for z = 160, 180, 10 do
			caixa(principal, "Monitor", x - 0.2, x + 0.2, 3.8, 6, z - 1.8, z + 1.8, ESCURO)
			caixa(principal, "Tela", x + 0.2 * lado - 0.03, x + 0.2 * lado + 0.03,
				4, 5.8, z - 1.6, z + 1.6, CIANO, M.Neon)
			caixa(principal, "Suporte", x - 0.2, x + 0.2, 3.2, 3.8, z - 0.2, z + 0.2, ESCURO, M.Metal)
		end
	end
	caixa(principal, "PeMesa", -15, -3, 0, 3, 168, 172, ESCURO, M.Metal)
	caixa(principal, "MesaCentral", -18, 0, 3, 3.5, 166, 174, CLARO, M.Marble)
	luminaria(principal, -20, 170, 14, 3)

	print("Laboratório V2 construído")
end

return LabV2
