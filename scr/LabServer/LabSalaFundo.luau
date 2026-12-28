-- ModuleScript: remove os painéis coloridos e cria uma sala de testes atrás de cada sala
local LabSalaFundo = {}

local M = Enum.Material
local PAREDE = Color3.fromRGB(178, 183, 193)
local METAL = Color3.fromRGB(62, 66, 76)
local PRETO = Color3.fromRGB(22, 24, 28)
local AZUL = Color3.fromRGB(40, 140, 255)
local H = 20

local function novoGrupo(pai, nome)
	local antigo = pai:FindFirstChild(nome)
	if antigo then antigo:Destroy() end
	local m = Instance.new("Model")
	m.Name = nome
	m.Parent = pai
	return m
end

function LabSalaFundo.Build()
	local lab = workspace:FindFirstChild("Laboratory")
	assert(lab and lab:GetAttribute("Versao") == 2, "Rode o LabV2 antes")
	local estrutura = lab.Structure
	local origem = estrutura.Floor.Piso.Position + Vector3.new(9, 0.2, -95)

	local function caixa(pai, nome, x1, x2, y1, y2, z1, z2, cor, material)
		local p = Instance.new("Part")
		p.Name = nome
		p.Size = Vector3.new(x2 - x1, y2 - y1, z2 - z1)
		p.Position = origem + Vector3.new((x1 + x2) / 2, (y1 + y2) / 2, (z1 + z2) / 2)
		p.Color = cor
		p.Material = material or M.SmoothPlastic
		p.Anchored = true
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		p.Parent = pai
		return p
	end

	-- reabre a parede esquerda com os vãos de janela e porta
	local antiga = estrutura.Walls:FindFirstChild("Esquerda")
	if antiga then antiga:Destroy() end
	local fundo = novoGrupo(estrutura.Walls, "ParedeFundoSalas")
	local function muro(y1, y2, z1, z2)
		caixa(fundo, "Divisoria", -37, -36, y1, y2, z1, z2, PAREDE, M.Plaster)
	end
	muro(0, H, 0, 30)
	muro(0, H, 150, 190)

	local anexas = novoGrupo(lab.TestRooms, "SalasFundo")

	for i = 1, 3 do
		local sala = lab.TestRooms["TestRoom" .. i]
		local z = 30 + (i - 1) * 40

		-- tira os consoles coloridos e a janela/porta falsas
		local remover = {
			Pe = true, Console = true, Botao = true,
			MolduraFundo = true, VisorFundo = true, PortaFundo = true,
		}
		for _, p in sala:GetChildren() do
			if remover[p.Name] then p:Destroy() end
		end

		muro(0, H, z, z + 6)
		muro(0, 5, z + 6, z + 24)
		muro(13, H, z + 6, z + 24)
		muro(0, H, z + 24, z + 28)
		muro(10, H, z + 28, z + 33)
		muro(0, H, z + 33, z + 40)

		local nova = novoGrupo(anexas, "Sala0" .. i)

		-- janela
		local vidro = caixa(nova, "Vidro", -36.55, -36.45, 5, 13, z + 6, z + 24,
			Color3.fromRGB(170, 220, 255))
		vidro.Transparency = 0.9
		vidro.Reflectance = 0.08
		vidro.CastShadow = false
		caixa(nova, "Moldura", -37.2, -35.8, 4.5, 5, z + 5.5, z + 24.5, METAL, M.Metal)
		caixa(nova, "Moldura", -37.2, -35.8, 13, 13.5, z + 5.5, z + 24.5, METAL, M.Metal)
		caixa(nova, "Moldura", -37.2, -35.8, 5, 13, z + 5.5, z + 6, METAL, M.Metal)
		caixa(nova, "Moldura", -37.2, -35.8, 5, 13, z + 24, z + 24.5, METAL, M.Metal)

		-- casca da sala
		caixa(nova, "PisoSala", -60, -36, -0.4, 0, z, z + 40,
			Color3.fromRGB(105, 112, 126), M.DiamondPlate)
		caixa(nova, "Teto", -60, -36, H, H + 0.6, z, z + 40, PAREDE, M.Plaster)
		caixa(nova, "Divisoria", -61, -60, 0, H, z, z + 40, PAREDE, M.Plaster)
		caixa(nova, "Divisoria", -60, -37, 0, H, z, z + 0.5, PAREDE, M.Plaster)
		caixa(nova, "Divisoria", -60, -37, 0, H, z + 39.5, z + 40, PAREDE, M.Plaster)

		-- luz
		local lamp = caixa(nova, "Luminaria", -49.5, -48.5, H - 0.4, H, z + 8, z + 32,
			Color3.fromRGB(165, 182, 205), M.Neon)
		local luz = Instance.new("SurfaceLight")
		luz.Face = Enum.NormalId.Bottom
		luz.Angle = 120
		luz.Range = 24
		luz.Brightness = 0.8
		luz.Parent = lamp

		-- plataforma e cadeira para o NPC
		caixa(nova, "Plataforma", -53, -45, 0, 0.4, z + 11, z + 19, PRETO, M.Metal)
		caixa(nova, "Base", -49.6, -48.4, 0.4, 1.8, z + 14.4, z + 15.6, METAL, M.Metal)
		caixa(nova, "Assento", -50.5, -47.5, 1.8, 2.3, z + 13.5, z + 16.5, AZUL, M.Fabric)
		caixa(nova, "Encosto", -51, -50.5, 1.8, 5.5, z + 13.5, z + 16.5, AZUL, M.Fabric)
		caixa(nova, "Led", -60, -59.85, 9, 9.3, z + 2, z + 38, AZUL, M.Neon)

		-- porta que funciona com o LabDoors
		local porta = novoGrupo(estrutura.Doors, "DoorFundo" .. i)
		caixa(porta, "Folha", -36.75, -36.25, 0, 10, z + 28, z + 33, METAL, M.Metal)
		caixa(porta, "Luz", -36, -35.8, 10.5, 11, z + 29, z + 32,
			Color3.fromRGB(230, 55, 55), M.Neon)
		for _, b in { { "BotaoFora", -35.85 }, { "BotaoDentro", -37.15 } } do
			local botao = caixa(porta, b[1], b[2] - 0.15, b[2] + 0.15, 4, 5,
				z + 26, z + 27, AZUL, M.Neon)
			local prompt = Instance.new("ProximityPrompt")
			prompt.ActionText = "Abrir / Fechar"
			prompt.ObjectText = "Sala de testes " .. i
			prompt.MaxActivationDistance = 8
			prompt.Parent = botao
		end
	end

	print("Salas de teste do fundo construídas")
end

return LabSalaFundo
