-- LaboratoryBuilderV3
-- Constrói o laboratório físico em Workspace no modo Edit.
-- Execute pela Command Bar: require(game.ServerScriptService.LabServer.LaboratoryBuilderV3).Build()
local Builder = {}

local M = Enum.Material
local C = {
	floor = Color3.fromRGB(35, 42, 54),
	wall = Color3.fromRGB(83, 94, 112),
	white = Color3.fromRGB(205, 216, 230),
	dark = Color3.fromRGB(17, 23, 33),
	metal = Color3.fromRGB(48, 59, 76),
	cyan = Color3.fromRGB(36, 205, 255),
	blue = Color3.fromRGB(35, 105, 210),
	green = Color3.fromRGB(60, 230, 145),
	red = Color3.fromRGB(245, 65, 75),
	glass = Color3.fromRGB(105, 205, 245),
}

local function model(parent, name)
	local m = Instance.new("Model")
	m.Name = name
	m.Parent = parent
	return m
end

local function part(parent, name, size, cf, color, material, transparency)
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = material or M.SmoothPlastic
	p.Transparency = transparency or 0
	p.Anchored = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

local function box(parent, name, x1, x2, y1, y2, z1, z2, color, material, transparency)
	return part(parent, name, Vector3.new(x2-x1, y2-y1, z2-z1),
		CFrame.new((x1+x2)/2, (y1+y2)/2, (z1+z2)/2), color, material, transparency)
end

local function light(parent, name, position, size, range, brightness, color)
	local p = part(parent, name, size, CFrame.new(position), color, M.Neon)
	local l = Instance.new("PointLight")
	l.Color, l.Range, l.Brightness = color, range, brightness
	l.Shadows = true
	l.Parent = p
	return p
end

local function sign(parent, facePart, face, title, subtitle)
	local gui = Instance.new("SurfaceGui")
	gui.Name = "Display"
	gui.Face = face
	gui.PixelsPerStud = 45
	gui.LightInfluence = 0
	gui.Parent = facePart
	local frame = Instance.new("Frame")
	frame.Size = UDim2.fromScale(1,1)
	frame.BackgroundColor3 = C.dark
	frame.Parent = gui
	local heading = Instance.new("TextLabel")
	heading.BackgroundTransparency = 1
	heading.Position = UDim2.fromScale(0.06,0.12)
	heading.Size = UDim2.fromScale(0.88,0.42)
	heading.Font = Enum.Font.GothamBold
	heading.Text = title
	heading.TextColor3 = C.cyan
	heading.TextScaled = true
	heading.Parent = frame
	local sub = Instance.new("TextLabel")
	sub.BackgroundTransparency = 1
	sub.Position = UDim2.fromScale(0.06,0.56)
	sub.Size = UDim2.fromScale(0.88,0.28)
	sub.Font = Enum.Font.Gotham
	sub.Text = subtitle
	sub.TextColor3 = C.white
	sub.TextScaled = true
	sub.Parent = frame
end

local function makeDoor(doors, name, x, z, label)
	local d = model(doors, name)
	part(d, "Folha", Vector3.new(0.65, 10, 5.6), CFrame.new(x,5,z), C.metal, M.Metal)
	part(d, "Luz", Vector3.new(0.18,0.35,4.8), CFrame.new(x-0.38,10.5,z), C.red, M.Neon)
	for _, data in ipairs({{"BotaoFora",x+0.9},{"BotaoDentro",x-0.9}}) do
		local b = part(d,data[1],Vector3.new(0.35,1.2,0.7),CFrame.new(data[2],4.5,z-3.4),C.blue,M.Neon)
		local prompt = Instance.new("ProximityPrompt")
		prompt.Name = "ProximityPrompt"
		prompt.ActionText = "Abrir / Fechar"
		prompt.ObjectText = label
		prompt.KeyboardKeyCode = Enum.KeyCode.E
		prompt.HoldDuration = 0
		prompt.MaxActivationDistance = 10
		prompt.RequiresLineOfSight = false
		prompt.Parent = b
	end
	return d
end

local function makeConsole(sala, numero, z)
	local p = model(sala, "PainelExterno")
	local cabinet = part(p,"Gabinete",Vector3.new(1.8,3.8,5.8),CFrame.new(-34.7,1.9,z),C.dark,M.Metal)
	local mesa = part(p,"Mesa",Vector3.new(3.2,0.35,6.4),CFrame.new(-32.8,3.8,z)*CFrame.Angles(0,0,math.rad(-8)),C.metal,M.Metal)
	for row=0,2 do
		for col=0,4 do
			part(p,"Tecla",Vector3.new(0.42,0.12,0.42),mesa.CFrame*CFrame.new(-1.05+row*0.95,0.23,-1.6+col*0.8),
				({C.cyan,C.blue,C.green,C.red})[(row+col)%4+1],M.Neon)
		end
	end
	local screen = part(p,"Tela",Vector3.new(0.12,2.2,3.4),CFrame.new(-34.1,6,z),C.dark,M.SmoothPlastic)
	sign(p,screen,Enum.NormalId.Right,"CONSOLE 0"..numero,"CONTENÇÃO  •  SISTEMA ONLINE")
	light(p,"Indicador",Vector3.new(-33.8,4.2,z-2.4),Vector3.new(0.2,0.2,0.2),7,0.45,C.green)
	return p
end

local function makeContainment(fundos, doors, i, z)
	local area = model(fundos,"Sala0"..i)
	-- Sala isolada, com vidro frontal voltado ao corredor das salas.
	box(area,"PisoSala",-60,-37,0,0.5,z,z+40,C.floor,M.DiamondPlate)
	box(area,"Teto",-60,-37,19.5,20,z,z+40,C.wall,M.Metal)
	box(area,"ParedeFundo",-60,-59.5,0,20,z,z+40,C.wall,M.Concrete)
	box(area,"ParedeInicio",-60,-37,0,20,z,z+0.5,C.wall,M.Concrete)
	box(area,"ParedeFim",-60,-37,0,20,z+39.5,z+40,C.wall,M.Concrete)
	box(area,"ParedeLateral",-60,-59.5,0,20,z,z+40,C.wall,M.Concrete)

	local vidro = box(area,"Vidro",-37.05,-36.85,5,14,z+5,z+35,C.glass,M.Glass,0.72)
	vidro.Reflectance = 0.12
	vidro.CanCollide = true
	box(area,"MolduraVidro",-37.35,-36.65,4.6,5,z+4.6,z+35.4,C.cyan,M.Neon)
	box(area,"MolduraVidro",-37.35,-36.65,14,14.4,z+4.6,z+35.4,C.cyan,M.Neon)
	box(area,"MolduraVidro",-37.35,-36.65,5,14,z+4.6,z+5,C.metal,M.Metal)
	box(area,"MolduraVidro",-37.35,-36.65,5,14,z+35,z+35.4,C.metal,M.Metal)

	local plataforma = part(area,"Plataforma",Vector3.new(9,0.55,10),CFrame.new(-49,0.78,z+20),C.metal,M.Metal)
	part(area,"BaseCilindro",Vector3.new(4,0.8,4),CFrame.new(-49,1.35,z+20),C.blue,M.Metal)
	part(area,"DiscoLuz",Vector3.new(5,0.12,5),CFrame.new(-49,1.82,z+20),C.cyan,M.Neon)
	for _,x in ipairs({-53,-45}) do
		part(area,"Coluna",Vector3.new(0.35,9,0.35),CFrame.new(x,5,z+20),C.metal,M.Metal)
	end
	box(area,"ArcoSuperior",-53,-45,9.2,9.6,z+19.8,z+20.2,C.cyan,M.Neon)
	light(area,"LuzContencao",Vector3.new(-49,18,z+20),Vector3.new(2,0.25,7),24,1.2,C.cyan)
	-- Bancada científica e monitores laterais.
	box(area,"Bancada",-58,-51,3,3.4,z+34,z+38,C.white,M.Marble)
	box(area,"Armario",-58,-56,0.5,3,z+34.5,z+37.5,C.metal,M.Metal)
	local monitor = part(area,"Monitor",Vector3.new(0.2,2.8,4),CFrame.new(-59,5,z+36),C.dark,M.Metal)
	sign(area,monitor,Enum.NormalId.Right,"ANÁLISE","SINAIS VITAIS • CÂMERA")
	part(area,"Servidor",Vector3.new(2.4,7,2),CFrame.new(-57,3.5,z+4),C.dark,M.Metal)
	for n=0,5 do
		part(area,"LED",Vector3.new(0.12,0.18,0.12),CFrame.new(-55.7,1+n,z+2.9),C.cyan,M.Neon)
	end
	makeDoor(doors,"AcessoContencao"..i,-38.5,z+20,"Câmara 0"..i)
	return area
end

function Builder.Build()
	local old = workspace:FindFirstChild("Laboratory")
	if old then old:Destroy() end

	local spawn = workspace:FindFirstChildWhichIsA("SpawnLocation",true)
	local base = spawn and spawn.Position or Vector3.zero
	local origin = Vector3.new(base.X-9,0.4,base.Z+20)
	local function shiftX(x) return x+origin.X end
	local function shiftZ(z) return z+origin.Z end

	-- O construtor usa coordenadas locais; desloca os modelos no final.
	local lab = model(workspace,"Laboratory")
	lab:SetAttribute("Versao",3)
	lab:SetAttribute("ConstrutorOficial","LaboratoryBuilderV3")
	lab:SetAttribute("BuildRevision",3)

	local structure = model(lab,"Structure")
	local floor = model(structure,"Floor")
	local walls = model(structure,"Walls")
	local ceiling = model(structure,"Ceiling")
	local doors = model(structure,"Doors")
	local rooms = model(lab,"TestRooms")
	local reception = model(lab,"Reception")
	local corridor = model(lab,"MainCorridor")
	local main = model(lab,"MainRoom")
	local fondos = model(rooms,"SalasFundo")

	-- Todo o layout é construído na origem e depois deslocado junto pelo pivô do modelo.
	box(floor,"Piso",-36,18,-0.1,0.4,0,190,C.floor,M.Concrete)
	box(ceiling,"Teto",-36,18,20,20.6,0,190,C.dark,M.Metal)
	box(walls,"ParedeDireita",18,19,0,20,0,190,C.wall,M.Concrete)
	box(walls,"ParedeFundo",-36,19,0,20,190,191,C.wall,M.Concrete)
	box(walls,"ParedeEsquerda",-37,-36,0,20,0,190,C.wall,M.Concrete)
	box(walls,"ParedeEntrada",-36,-5,0,20,-1,0,C.wall,M.Concrete)
	box(walls,"ParedeEntrada2",10,18,0,20,-1,0,C.wall,M.Concrete)

	-- Corredor central e recepção.
	box(corridor,"FaixaCentral",0,17,0.42,0.52,0,190,C.metal,M.DiamondPlate)
	for z=10,180,20 do
		box(corridor,"Viga",0,18,18.7,19.3,z,z+0.7,C.metal,M.Metal)
		light(corridor,"Luminaria",Vector3.new(8,18.2,z+9),Vector3.new(3,0.18,8),30,0.8,C.cyan)
	end
	box(reception,"Balcao",-28,-8,0.5,3.5,8,13,C.dark,M.Metal)
	box(reception,"Tampo",-28.5,-7.5,3.5,3.8,7.5,13.5,C.white,M.Marble)
	local welcome = part(reception,"Placa",Vector3.new(20,4,0.3),CFrame.new(-17,12,29),C.dark,M.Metal)
	sign(reception,welcome,Enum.NormalId.Front,"CENTRO DE PESQUISA","UNIDADE DE CONTENÇÃO BIOLÓGICA")
	light(reception,"LuzRecepcao",Vector3.new(-17,16,12),Vector3.new(7,0.2,2),26,1,C.cyan)

	-- Três laboratórios com painel externo e porta.
	for i=1,3 do
		local z=30+(i-1)*40
		local sala=model(rooms,"TestRoom"..i)
		box(sala,"PisoSala",-36,-1,0.4,0.55,z,z+40,C.floor,M.DiamondPlate)
		box(sala,"TetoSala",-36,-1,19.4,19.8,z,z+40,C.wall,M.Metal)
		box(sala,"ParedeFundo",-36,-1,0,20,z+39.5,z+40,C.wall,M.Concrete)
		box(sala,"ParedeInicio",-36,-1,0,20,z,z+0.5,C.wall,M.Concrete)
		box(sala,"ParedeDivisoria",-1.5,-1,0,20,z,z+40,C.wall,M.Concrete)
		box(sala,"ParedeJanela",-36,-1,0,4.8,z+5,z+35,C.wall,M.Concrete)
		box(sala,"ParedeJanelaTopo",-36,-1,14.2,20,z+5,z+35,C.wall,M.Concrete)
		local window=box(sala,"Vidro",-36.2,-36,4.8,14.2,z+5,z+35,C.glass,M.Glass,0.75)
		window.Reflectance=0.12
		local plac=part(sala,"Numero",Vector3.new(0.2,2.5,5),CFrame.new(-1.2,16,z+20),C.dark,M.Metal)
		sign(sala,plac,Enum.NormalId.Right,"SALA 0"..i,"EXPERIMENTO CONTROLADO")
		light(sala,"LuzSala",Vector3.new(-18,18,z+20),Vector3.new(3,0.2,8),24,0.8,C.cyan)
		makeConsole(sala,i,z+20)
		makeDoor(doors,"PortaSala"..i,-0.5,z+20,"Sala de testes 0"..i)
		makeContainment(fondos,doors,i,z)
	end

	-- Sala principal ao fundo, com laboratório de análise.
	box(main,"PisoPrincipal",-36,18,0.4,0.55,150,190,C.floor,M.DiamondPlate)
	box(main,"ParedeTelão",-36,18,0,20,189.5,190,C.wall,M.Concrete)
	local display=part(main,"Telão",Vector3.new(22,10,0.25),CFrame.new(-9,11,189),C.dark,M.Metal)
	sign(main,display,Enum.NormalId.Front,"BIORESEARCH","MONITORAMENTO CENTRAL")
	for i=0,4 do
		box(main,"Rack",-32+i*5,-29+i*5,0.5,8,155,158,C.dark,M.Metal)
		for n=0,5 do
			part(main,"LED",Vector3.new(0.18,0.18,0.12),CFrame.new(-31.5+i*5,1+n,154.8),C.cyan,M.Neon)
		end
	end

	-- Desloca todos os descendentes para a posição do Spawn sem quebrar as referências.
	lab:PivotTo(lab:GetPivot() + origin)
	-- iluminação global do laboratório
	local Lighting=game:GetService("Lighting")
	Lighting.Brightness=2
	Lighting.ClockTime=14
	Lighting.Ambient=Color3.fromRGB(80,90,110)
	Lighting.OutdoorAmbient=Color3.fromRGB(105,115,135)
	local cc=Lighting:FindFirstChild("LaboratoryColor")
	if not cc then cc=Instance.new("ColorCorrectionEffect"); cc.Name="LaboratoryColor"; cc.Parent=Lighting end
	cc.Contrast=0.12
	cc.Saturation=0.08
	cc.TintColor=Color3.fromRGB(220,238,255)

	print("[LaboratoryBuilderV3] Laboratório V3 construído. Execute Play para iniciar os painéis e gerar as 3 cobaias.")
	return lab
end

return Builder
