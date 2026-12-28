-- LaboratoryBuilderV3
-- Reconstrucao do laboratorio: salas acessiveis, celulas de contencao conectadas e acabamento sci-fi.
-- Execute no Studio (modo Edit): require(game.ServerScriptService.LabServer.LaboratoryBuilderV3).Build()

local Builder = {}

local M = Enum.Material
local C = {
	floor = Color3.fromRGB(29, 38, 52),
	floorTile = Color3.fromRGB(43, 54, 70),
	wall = Color3.fromRGB(174, 190, 208),
	wallLight = Color3.fromRGB(214, 225, 237),
	dark = Color3.fromRGB(13, 21, 34),
	metal = Color3.fromRGB(49, 66, 87),
	metalLight = Color3.fromRGB(105, 125, 148),
	white = Color3.fromRGB(239, 245, 250),
	cyan = Color3.fromRGB(42, 218, 255),
	blue = Color3.fromRGB(39, 119, 211),
	green = Color3.fromRGB(72, 232, 151),
	red = Color3.fromRGB(244, 73, 82),
	yellow = Color3.fromRGB(255, 190, 62),
	glass = Color3.fromRGB(126, 225, 245),
}

local function model(parent, name)
	local object = Instance.new("Model")
	object.Name = name
	object.Parent = parent
	return object
end

local function part(parent, name, size, cf, color, material, transparency)
	local object = Instance.new("Part")
	object.Name = name
	object.Size = size
	object.CFrame = cf
	object.Color = color
	object.Material = material or M.SmoothPlastic
	object.Transparency = transparency or 0
	object.Anchored = true
	object.TopSurface = Enum.SurfaceType.Smooth
	object.BottomSurface = Enum.SurfaceType.Smooth
	object.CastShadow = true
	object.Parent = parent
	return object
end

local function box(parent, name, x1, x2, y1, y2, z1, z2, color, material, transparency)
	return part(
		parent,
		name,
		Vector3.new(x2 - x1, y2 - y1, z2 - z1),
		CFrame.new((x1 + x2) / 2, (y1 + y2) / 2, (z1 + z2) / 2),
		color,
		material,
		transparency
	)
end

local function light(parent, name, position, size, range, brightness, color)
	local housing = part(parent, name, size, CFrame.new(position), color, M.Neon)
	local lamp = Instance.new("PointLight")
	lamp.Color = color
	lamp.Range = range
	lamp.Brightness = brightness
	lamp.Shadows = true
	lamp.Parent = housing
	return housing
end

local function sign(parent, facePart, face, headingText, subtitleText)
	local gui = Instance.new("SurfaceGui")
	gui.Name = "Display"
	gui.Face = face
	gui.PixelsPerStud = 48
	gui.LightInfluence = 0
	gui.Parent = facePart

	local frame = Instance.new("Frame")
	frame.Size = UDim2.fromScale(1, 1)
	frame.BackgroundColor3 = C.dark
	frame.BorderSizePixel = 0
	frame.Parent = gui

	local stroke = Instance.new("UIStroke")
	stroke.Color = C.cyan
	stroke.Thickness = 2
	stroke.Parent = frame

	local heading = Instance.new("TextLabel")
	heading.BackgroundTransparency = 1
	heading.Position = UDim2.fromScale(0.06, 0.10)
	heading.Size = UDim2.fromScale(0.88, 0.48)
	heading.Font = Enum.Font.GothamBold
	heading.Text = headingText
	heading.TextColor3 = C.cyan
	heading.TextScaled = true
	heading.Parent = frame

	local subtitle = Instance.new("TextLabel")
	subtitle.BackgroundTransparency = 1
	subtitle.Position = UDim2.fromScale(0.06, 0.60)
	subtitle.Size = UDim2.fromScale(0.88, 0.25)
	subtitle.Font = Enum.Font.GothamMedium
	subtitle.Text = subtitleText
	subtitle.TextColor3 = C.white
	subtitle.TextScaled = true
	subtitle.Parent = frame
end

local function addDoor(doors, name, x, z, label)
	local door = model(doors, name)

	-- A folha ocupa exatamente a abertura e desce ao ser acionada.
	part(door, "Folha", Vector3.new(0.62, 9.8, 5.7), CFrame.new(x, 4.95, z), C.metal, M.Metal)
	part(door, "Luz", Vector3.new(0.18, 0.28, 5.8), CFrame.new(x - 0.39, 10.25, z), C.red, M.Neon)

	-- Batentes e cabeceira deixam a entrada legivel sem fechar o vao.
	part(door, "Batente", Vector3.new(0.8, 10.5, 0.38), CFrame.new(x, 5.1, z - 3.05), C.metalLight, M.Metal)
	part(door, "Batente", Vector3.new(0.8, 10.5, 0.38), CFrame.new(x, 5.1, z + 3.05), C.metalLight, M.Metal)
	part(door, "Cabeceira", Vector3.new(0.8, 0.42, 6.5), CFrame.new(x, 10.35, z), C.metalLight, M.Metal)

	for _, data in ipairs({
		{ "BotaoFora", x + 1.0 },
		{ "BotaoDentro", x - 1.0 },
	}) do
		local button = part(
			door,
			data[1],
			Vector3.new(0.34, 1.05, 0.72),
			CFrame.new(data[2], 4.2, z - 3.75),
			C.blue,
			M.Neon
		)
		local prompt = Instance.new("ProximityPrompt")
		prompt.Name = "ProximityPrompt"
		prompt.ActionText = "Abrir / Fechar"
		prompt.ObjectText = label
		prompt.KeyboardKeyCode = Enum.KeyCode.E
		prompt.HoldDuration = 0
		prompt.MaxActivationDistance = 11
		prompt.RequiresLineOfSight = false
		prompt.Parent = button
	end

	-- Faixa de seguranca no piso, sem bloquear a passagem.
	box(door, "FaixaSeguranca", x - 0.52, x + 0.52, 0.63, 0.72, z - 2.85, z + 2.85, C.yellow, M.Neon)
	return door
end

local function makeConsole(room, number, z)
	local console = model(room, "PainelExterno")

	part(console, "Gabinete", Vector3.new(1.8, 3.8, 5.8), CFrame.new(-34.7, 1.9, z), C.dark, M.Metal)
	part(console, "Base", Vector3.new(2.1, 0.28, 6.1), CFrame.new(-33.4, 3.45, z), C.metal, M.Metal)
	local tableTop = part(
		console,
		"Mesa",
		Vector3.new(3.2, 0.38, 6.4),
		CFrame.new(-32.8, 3.75, z) * CFrame.Angles(0, 0, math.rad(-5)),
		C.metal,
		M.Metal
	)

	for row = 0, 2 do
		for column = 0, 4 do
			local colors = { C.cyan, C.blue, C.green, C.yellow }
			part(
				console,
				"Tecla",
				Vector3.new(0.42, 0.12, 0.42),
				tableTop.CFrame * CFrame.new(-1.05 + row * 0.95, 0.25, -1.6 + column * 0.8),
				colors[(row + column) % #colors + 1],
				M.Neon
			)
		end
	end

	local screen = part(console, "Tela", Vector3.new(0.16, 2.25, 3.5), CFrame.new(-34.1, 5.8, z), C.dark, M.Metal)
	sign(console, screen, Enum.NormalId.Right, "CONSOLE 0" .. number, "CONTENCAO • SISTEMA ONLINE")

	part(console, "Leitor", Vector3.new(0.12, 0.8, 0.65), CFrame.new(-31.05, 4.2, z - 2.35), C.cyan, M.Neon)
	light(console, "Indicador", Vector3.new(-31.0, 4.45, z + 2.4), Vector3.new(0.22, 0.22, 0.22), 8, 0.45, C.green)
	return console
end

local function addRoomFurniture(room, number, z)
	-- Bancada auxiliar no fundo: deixa livre o centro da sala e o acesso a camara.
	box(room, "BancadaAuxiliar", -27, -19, 2.6, 3.0, z + 31, z + 36, C.white, M.Marble)
	box(room, "ArmarioBancada", -26.6, -19.4, 0.65, 2.6, z + 31.4, z + 35.6, C.metal, M.Metal)

	for i = 0, 2 do
		local monitor = part(
			room,
			"MonitorAuxiliar",
			Vector3.new(0.18, 1.7, 1.5),
			CFrame.new(-25 + i * 2.5, 4.0, z + 33.5),
			C.dark,
			M.Metal
		)
		sign(room, monitor, Enum.NormalId.Right, "LAB", "LEITURA")
	end

	for rack = 0, 1 do
		local x = -9 + rack * 3.4
		part(room, "RackEquipamento", Vector3.new(2.4, 6.8, 2.5), CFrame.new(x, 3.8, z + 33), C.dark, M.Metal)
		for led = 0, 4 do
			part(room, "LedRack", Vector3.new(0.12, 0.16, 0.12), CFrame.new(x - 0.55, 1.5 + led, z + 31.72), C.cyan, M.Neon)
		end
	end

	local warning = part(room, "Identificacao", Vector3.new(0.18, 2.0, 4.8), CFrame.new(-1.18, 15.8, z + 20), C.dark, M.Metal)
	sign(room, warning, Enum.NormalId.Right, "SALA 0" .. number, "AREA DE EXPERIMENTOS")
end

local function makeContainment(containmentFolder, doors, number, z)
	local area = model(containmentFolder, "Sala0" .. number)

	-- Camara com piso, teto e tres paredes fechadas.
	box(area, "PisoSala", -60, -37, 0.42, 0.68, z, z + 40, C.floorTile, M.DiamondPlate)
	box(area, "Teto", -60, -37, 19.3, 19.8, z, z + 40, C.dark, M.Metal)
	box(area, "ParedeFundo", -60, -59.5, 0, 20, z, z + 40, C.wall, M.Concrete)
	box(area, "ParedeInicio", -60, -37.5, 0, 20, z, z + 0.5, C.wall, M.Concrete)
	box(area, "ParedeFim", -60, -37.5, 0, 20, z + 39.5, z + 40, C.wall, M.Concrete)

	-- Fachada de vidro dividida em dois paineis; o vao central e a entrada real.
	local zA1, zA2 = z + 5, z + 17.1
	local zB1, zB2 = z + 22.9, z + 35
	local x1, x2 = -37.5, -37
	for _, bounds in ipairs({ { zA1, zA2 }, { zB1, zB2 } }) do
		box(area, "ParedeBaixaVidro", x1, x2, 0, 4.8, bounds[1], bounds[2], C.wall, M.Concrete)
		box(area, "ParedeAltaVidro", x1, x2, 14.2, 20, bounds[1], bounds[2], C.wall, M.Concrete)
		local pane = box(area, "PainelVidro", x1, x2, 4.8, 14.2, bounds[1], bounds[2], C.glass, M.Glass, 0.34)
		pane.Reflectance = 0.08
		pane.CanCollide = true
	end

	-- Cabecalho acima da porta; a passagem de 5.8 x 10 studs fica completamente livre.
	box(area, "VergaAcesso", x1, x2, 10, 20, z + 17.1, z + 22.9, C.wall, M.Metal)
	part(area, "ColunaAcesso", Vector3.new(0.5, 10, 0.35), CFrame.new(-37.25, 5, z + 17.1), C.metalLight, M.Metal)
	part(area, "ColunaAcesso", Vector3.new(0.5, 10, 0.35), CFrame.new(-37.25, 5, z + 22.9), C.metalLight, M.Metal)

	-- Referencia invisivel usada pelo controlador para alinhar o painel externo.
	local vidro = part(area, "Vidro", Vector3.new(0.08, 8.8, 0.08), CFrame.new(-37.25, 9.4, z + 20), C.glass, M.Glass, 1)
	vidro.CanCollide = false
	vidro.CanTouch = false
	vidro.CanQuery = false

	-- Acesso de verdade entre a sala de testes e a camara.
	addDoor(doors, "AcessoContencao" .. number, -37.25, z + 20, "Camara 0" .. number)

	-- Plataforma e arco de contencao da cobaia.
	local platform = part(area, "Plataforma", Vector3.new(9, 0.55, 10), CFrame.new(-49, 0.86, z + 20), C.metal, M.Metal)
	part(area, "BaseCilindro", Vector3.new(4.8, 0.72, 4.8), CFrame.new(-49, 1.48, z + 20), C.blue, M.Metal)
	part(area, "DiscoLuz", Vector3.new(5.8, 0.12, 5.8), CFrame.new(-49, 1.9, z + 20), C.cyan, M.Neon)
	for _, x in ipairs({ -53, -45 }) do
		part(area, "ColunaContencao", Vector3.new(0.38, 9, 0.38), CFrame.new(x, 5.4, z + 20), C.metalLight, M.Metal)
		part(area, "LuzColuna", Vector3.new(0.12, 7.4, 0.12), CFrame.new(x, 5.5, z + 20), C.cyan, M.Neon)
	end
	box(area, "ArcoSuperior", -53, -45, 9.7, 10.1, z + 19.7, z + 20.3, C.cyan, M.Neon)
	light(area, "LuzContencao", Vector3.new(-49, 17.8, z + 20), Vector3.new(2.8, 0.2, 7), 25, 1.0, C.cyan)

	-- Equipamentos laterais, sem invadir a area de circulacao ou a plataforma.
	box(area, "Bancada", -58.5, -52, 3.0, 3.4, z + 33.5, z + 38, C.white, M.Marble)
	box(area, "Armario", -58.2, -56, 0.65, 2.9, z + 34, z + 37.5, C.metal, M.Metal)
	local monitor = part(area, "Monitor", Vector3.new(0.18, 2.8, 4.0), CFrame.new(-59.0, 5.2, z + 35.8), C.dark, M.Metal)
	sign(area, monitor, Enum.NormalId.Right, "ANALISE", "SINAIS VITAIS • CAMERA")
	part(area, "Servidor", Vector3.new(2.5, 7, 2.2), CFrame.new(-57.1, 3.8, z + 4.5), C.dark, M.Metal)
	for led = 0, 5 do
		part(area, "LedServidor", Vector3.new(0.13, 0.16, 0.13), CFrame.new(-55.78, 1.2 + led, z + 3.35), C.cyan, M.Neon)
	end

	-- Iluminacao e sinalizacao de seguranca da camara.
	box(area, "FaixaPiso", -58.5, -38.5, 0.70, 0.76, z + 1.2, z + 1.55, C.yellow, M.Neon)
	light(area, "LuzTetoCamara", Vector3.new(-48.5, 18.8, z + 8), Vector3.new(5, 0.18, 2), 20, 0.55, C.white)
	return area
end

local function addCorridorDetails(corridor)
	box(corridor, "FaixaCentral", 0.8, 17.2, 0.68, 0.76, 0, 190, C.floorTile, M.DiamondPlate)
	box(corridor, "LinhaCianoA", 0.7, 0.84, 0.78, 0.82, 0, 190, C.cyan, M.Neon)
	box(corridor, "LinhaCianoB", 17.15, 17.29, 0.78, 0.82, 0, 190, C.cyan, M.Neon)

	for z = 10, 180, 20 do
		box(corridor, "Viga", -0.2, 18, 18.7, 19.15, z, z + 0.55, C.metal, M.Metal)
		box(corridor, "PainelLuz", 5, 12, 18.2, 18.35, z + 3, z + 15, C.white, M.Neon)
		light(corridor, "Luminaria", Vector3.new(8.5, 17.9, z + 9), Vector3.new(2.8, 0.16, 7), 30, 0.65, C.cyan)
	end

	for z = 8, 184, 8 do
		box(corridor, "MarcacaoPiso", 1.4, 2.8, 0.77, 0.81, z, z + 0.12, C.white, M.Neon)
	end
end

function Builder.Build()
	local old = workspace:FindFirstChild("Laboratory")
	if old then
		old:Destroy()
	end

	local spawn = workspace:FindFirstChildWhichIsA("SpawnLocation", true)
	local base = spawn and spawn.Position or Vector3.zero
	local origin = Vector3.new(base.X - 9, 0.4, base.Z + 20)

	local lab = model(workspace, "Laboratory")
	lab:SetAttribute("Versao", 3)
	lab:SetAttribute("ConstrutorOficial", "LaboratoryBuilderV3")
	lab:SetAttribute("BuildRevision", 4)

	local structure = model(lab, "Structure")
	local floor = model(structure, "Floor")
	local walls = model(structure, "Walls")
	local ceiling = model(structure, "Ceiling")
	local doors = model(structure, "Doors")
	local rooms = model(lab, "TestRooms")
	local reception = model(lab, "Reception")
	local corridor = model(lab, "MainCorridor")
	local main = model(lab, "MainRoom")
	local containmentFolder = model(rooms, "SalasFundo")

	-- Casca externa ampliada: as tres celulas ficam dentro do laboratorio, nao isoladas do mapa.
	box(floor, "Piso", -61, 19, -0.1, 0.42, 0, 190, C.floor, M.Concrete)
	box(ceiling, "Teto", -61, 19, 20, 20.6, 0, 190, C.dark, M.Metal)
	box(walls, "ParedeDireita", 18, 19, 0, 20, 0, 190, C.wall, M.Concrete)
	box(walls, "ParedeFundo", -61, 19, 0, 20, 190, 191, C.wall, M.Concrete)
	box(walls, "ParedeEsquerda", -61, -60, 0, 20, 0, 190, C.wall, M.Concrete)
	box(walls, "ParedeEntrada", -61, -5, 0, 20, -1, 0, C.wall, M.Concrete)
	box(walls, "ParedeEntrada2", 10, 18, 0, 20, -1, 0, C.wall, M.Concrete)

	-- Acabamento interno das paredes externas.
	box(walls, "RodapeDireito", 17.65, 18, 0.4, 1.1, 0, 190, C.metal, M.Metal)
	box(walls, "FrisoDireito", 17.55, 17.72, 16.5, 16.72, 0, 190, C.cyan, M.Neon)
	addCorridorDetails(corridor)

	-- Recepcao visivel logo apos a entrada.
	box(reception, "Balcao", -28, -8, 0.65, 3.55, 8, 13, C.dark, M.Metal)
	box(reception, "Tampo", -28.5, -7.5, 3.55, 3.9, 7.5, 13.5, C.white, M.Marble)
	local welcome = part(reception, "Placa", Vector3.new(20, 4, 0.3), CFrame.new(-18, 12, 27), C.dark, M.Metal)
	sign(reception, welcome, Enum.NormalId.Front, "CENTRO DE PESQUISA", "UNIDADE DE CONTENCAO BIOLOGICA")
	box(reception, "PainelDecorativo", -29, -8, 8, 11, 14.2, 14.55, C.metal, M.Metal)
	light(reception, "LuzRecepcao", Vector3.new(-18, 16, 11), Vector3.new(7, 0.18, 2), 28, 0.8, C.cyan)

	-- Tres salas de testes: piso livre, paredes finas e entrada alinhada com a porta.
	for number = 1, 3 do
		local z = 30 + (number - 1) * 40
		local room = model(rooms, "TestRoom" .. number)

		box(room, "PisoSala", -37.5, -1, 0.42, 0.68, z, z + 40, C.floorTile, M.DiamondPlate)
		box(room, "TetoSala", -37.5, -1, 19.35, 19.8, z, z + 40, C.wall, M.Metal)
		box(room, "ParedeFundo", -37.5, -1, 0, 20, z + 39.5, z + 40, C.wall, M.Concrete)
		box(room, "ParedeInicio", -37.5, -1, 0, 20, z, z + 0.5, C.wall, M.Concrete)

		-- A divisoria com o corredor e interrompida para formar um vao real de porta.
		box(room, "ParedeDivisoriaA", -1.5, -1, 0, 20, z, z + 16.8, C.wall, M.Concrete)
		box(room, "ParedeDivisoriaB", -1.5, -1, 0, 20, z + 23.2, z + 40, C.wall, M.Concrete)
		box(room, "VergaPorta", -1.5, -1, 10, 20, z + 16.8, z + 23.2, C.wall, M.Metal)

		-- Acabamento das paredes e trilhos no piso.
		box(room, "PainelDecorativo", -2.2, -1.95, 3, 16, z + 4, z + 36, C.metal, M.Metal)
		box(room, "FrisoCiano", -1.9, -1.75, 16.1, 16.25, z + 4, z + 36, C.cyan, M.Neon)
		for x = -34, -6, 7 do
			box(room, "JuntaPiso", x, x + 0.08, 0.70, 0.74, z + 2, z + 38, C.metalLight, M.Metal)
		end

		addRoomFurniture(room, number, z)
		makeConsole(room, number, z + 9)
		addDoor(doors, "PortaSala" .. number, -1.25, z + 20, "Sala de testes 0" .. number)
		makeContainment(containmentFolder, doors, number, z)

		light(room, "LuzSala", Vector3.new(-19, 18.2, z + 20), Vector3.new(4, 0.18, 9), 26, 0.75, C.white)
		light(room, "LuzBancada", Vector3.new(-23, 6, z + 33), Vector3.new(2.2, 0.16, 3), 14, 0.35, C.cyan)
	end

	-- Sala principal de analise no final do corredor.
	box(main, "PisoPrincipal", -60, 18, 0.42, 0.68, 150, 190, C.floorTile, M.DiamondPlate)
	box(main, "TetoPrincipal", -60, 18, 19.35, 19.8, 150, 190, C.wall, M.Metal)
	box(main, "ParedeTelão", -60, 18, 0, 20, 189.5, 190, C.wall, M.Concrete)
	local display = part(main, "Telão", Vector3.new(24, 10, 0.25), CFrame.new(-20, 11, 189.0), C.dark, M.Metal)
	sign(main, display, Enum.NormalId.Front, "BIORESEARCH", "MONITORAMENTO CENTRAL")
	for rackIndex = 0, 5 do
		local x = -53 + rackIndex * 5
		part(main, "Rack", Vector3.new(3.4, 8, 3.2), CFrame.new(x, 4.4, 157), C.dark, M.Metal)
		for led = 0, 5 do
			part(main, "LedRack", Vector3.new(0.16, 0.18, 0.12), CFrame.new(x - 0.75, 1.3 + led, 155.32), C.cyan, M.Neon)
		end
	end
	light(main, "LuzSalaPrincipal", Vector3.new(-20, 18.2, 170), Vector3.new(7, 0.18, 10), 32, 0.9, C.cyan)

	-- Move toda a construcao para perto do Spawn, preservando as referencias dos modelos.
	lab:PivotTo(lab:GetPivot() + origin)

	local Lighting = game:GetService("Lighting")
	Lighting.Brightness = 2.4
	Lighting.ClockTime = 13.5
	Lighting.Ambient = Color3.fromRGB(105, 117, 135)
	Lighting.OutdoorAmbient = Color3.fromRGB(125, 138, 155)

	local colorCorrection = Lighting:FindFirstChild("LaboratoryColor")
	if not colorCorrection then
		colorCorrection = Instance.new("ColorCorrectionEffect")
		colorCorrection.Name = "LaboratoryColor"
		colorCorrection.Parent = Lighting
	end
	colorCorrection.Contrast = 0.08
	colorCorrection.Saturation = 0.06
	colorCorrection.TintColor = Color3.fromRGB(232, 244, 255)

	local bloom = Lighting:FindFirstChild("LaboratoryBloom")
	if not bloom then
		bloom = Instance.new("BloomEffect")
		bloom.Name = "LaboratoryBloom"
		bloom.Parent = Lighting
	end
	bloom.Intensity = 0.22
	bloom.Size = 24
	bloom.Threshold = 1.1

	print("[LaboratoryBuilderV3] Reconstrucao concluida: 3 salas acessiveis, 3 camaras conectadas, paineis e portas preservados.")
	return lab
end

return Builder
