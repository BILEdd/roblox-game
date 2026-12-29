-- ModuleScript: estante "Anti-Guabiru" em cada sala de teste (rodar pela barra de comando, jogo parado)
local LabArsenal = {}

local M = Enum.Material
local MADEIRA = Color3.fromRGB(122, 84, 50)
local METAL = Color3.fromRGB(62, 66, 76)
local PRETO = Color3.fromRGB(22, 24, 28)
local AMARELO = Color3.fromRGB(245, 205, 50)
local VERDE = Color3.fromRGB(70, 220, 110)
local PEDRA = Color3.fromRGB(130, 130, 135)

function LabArsenal.Build()
	local lab = workspace:FindFirstChild("Laboratory")
	assert(lab and lab:GetAttribute("Versao"), "Construa o laboratorio antes")
	local piso = lab.Structure.Floor.Piso
	local origem = piso.Position + Vector3.new(piso.Size.X / 2 - (piso.Size.X > 60 and 19 or 18), 0.2, -95)

	for i = 1, 3 do
		local sala = lab.TestRooms["TestRoom" .. i]
		local z = 30 + (i - 1) * 40

		local antigo = sala:FindFirstChild("ArsenalAntiPragas")
		if antigo then antigo:Destroy() end
		local estante = Instance.new("Model")
		estante.Name = "ArsenalAntiPragas"
		estante.Parent = sala

		local function peca(nome, tam, x, y, zl, cor, material)
			local p = Instance.new("Part")
			p.Name = nome
			p.Size = tam
			p.Position = origem + Vector3.new(x, y, z + zl)
			p.Color = cor
			p.Material = material or M.SmoothPlastic
			p.Anchored = true
			p.TopSurface = Enum.SurfaceType.Smooth
			p.BottomSurface = Enum.SurfaceType.Smooth
			p.Parent = estante
			return p
		end

		local function prompt(pai, item, acao, nomeObjeto)
			local pr = Instance.new("ProximityPrompt")
			pr.Name = "PromptArsenal"
			pr.ActionText = acao
			pr.ObjectText = nomeObjeto
			pr.MaxActivationDistance = 8
			pr.RequiresLineOfSight = false
			pr:SetAttribute("Item", item)
			pr.Parent = pai
		end

		-- estante presa na parede lateral (z + 39.5)
		peca("Fundo", Vector3.new(6, 3.9, 0.25), -30, 4.95, 39.35, METAL, M.Metal)
		for _, x in { -32.9, -27.1 } do
			peca("Lateral", Vector3.new(0.2, 3.9, 1.3), x, 4.95, 38.6, MADEIRA, M.Wood)
		end
		for _, y in { 3.1, 5.1 } do
			peca("Prateleira", Vector3.new(6, 0.2, 1.3), -30, y, 38.6, MADEIRA, M.Wood)
		end

		-- placa
		local placa = peca("PlacaArsenal", Vector3.new(6, 0.9, 0.2), -30, 7.4, 39.4, AMARELO)
		local gui = Instance.new("SurfaceGui")
		gui.Face = Enum.NormalId.Front
		gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		gui.PixelsPerStud = 50
		gui.Parent = placa
		local t = Instance.new("TextLabel")
		t.Size = UDim2.fromScale(1, 1)
		t.BackgroundTransparency = 1
		t.Text = "Anti-Guabiru"
		t.TextColor3 = PRETO
		t.Font = Enum.Font.Arcade
		t.TextScaled = true
		t.Parent = gui

		-- spray (prateleira de cima)
		local lata = peca("LataSpray", Vector3.new(0.8, 1.2, 0.8), -31.4, 5.8, 38.6, VERDE, M.Metal)
		Instance.new("CylinderMesh").Parent = lata
		peca("Bico", Vector3.new(0.3, 0.25, 0.3), -31.4, 6.53, 38.6, PRETO)
		prompt(lata, "Spray", "Pegar", "Spray Anti-Guabiru")

		-- estilingue e pedras (prateleira de baixo)
		local cabo = peca("CaboEstilingue", Vector3.new(0.3, 0.8, 0.3), -29, 3.6, 38.5, MADEIRA, M.Wood)
		peca("Forquilha", Vector3.new(1.1, 0.25, 0.3), -29, 4.1, 38.5, MADEIRA, M.Wood)
		for _, x in { -29.45, -28.55 } do
			peca("Ponta", Vector3.new(0.2, 0.6, 0.3), x, 4.5, 38.5, MADEIRA, M.Wood)
		end
		peca("Elastico", Vector3.new(0.9, 0.08, 0.08), -29, 4.75, 38.5, PRETO)
		for n = 0, 3 do
			local pedra = peca("PedraDecorativa", Vector3.new(0.45, 0.45, 0.45),
				-28.3 + (n % 3) * 0.4, 3.43 + math.floor(n / 3) * 0.4, 38.6, PEDRA, M.Slate)
			pedra.Shape = Enum.PartType.Ball
		end
		prompt(cabo, "Estilingue", "Pegar", "Estilingue")
	end

	print("Arsenal Anti-Guabiru instalado nas 3 salas")
end

return LabArsenal
