-- ModuleScript: estação de controle embaixo da placa "SORRIA" (uma por sala)
local LabPainel = {}

local M = Enum.Material
local METAL = Color3.fromRGB(62, 66, 76)
local PRETO = Color3.fromRGB(22, 24, 28)
local CINZA = Color3.fromRGB(150, 156, 168)
local AZUL = Color3.fromRGB(40, 140, 255)
local VERDE = Color3.fromRGB(70, 220, 110)
local VERMELHO = Color3.fromRGB(230, 55, 55)

function LabPainel.Build()
	local lab = workspace:FindFirstChild("Laboratory")
	assert(lab and lab:GetAttribute("Versao") == 2, "Rode o LabV2 antes")
	local origem = lab.Structure.Floor.Piso.Position + Vector3.new(9, 0.2, -95)

	for i = 1, 3 do
		local sala = lab.TestRooms["TestRoom" .. i]
		local z = 30 + (i - 1) * 40

		for _, nome in { "PainelSorria", "PainelInterno" } do
			local antigo = sala:FindFirstChild(nome)
			if antigo then antigo:Destroy() end
		end
		local painel = Instance.new("Model")
		painel.Name = "PainelSorria"
		painel.Parent = sala

		local function peca(nome, tam, cf, cor, material)
			local p = Instance.new("Part")
			p.Name = nome
			p.Size = tam
			p.CFrame = cf + origem
			p.Color = cor
			p.Material = material or M.SmoothPlastic
			p.Anchored = true
			p.TopSurface = Enum.SurfaceType.Smooth
			p.BottomSurface = Enum.SurfaceType.Smooth
			p.Parent = painel
			return p
		end

		-- gabinete com grades de ventilação
		peca("Gabinete", Vector3.new(7, 3, 1.5), CFrame.new(-18.5, 1.5, z + 1.25), METAL, M.Metal)
		for n = 0, 3 do
			peca("Fresta", Vector3.new(2.4, 0.15, 0.1),
				CFrame.new(-20.3, 0.8 + n * 0.4, z + 2.05), PRETO)
		end

		-- mesa inclinada com teclado, botões giratórios e botão de emergência
		local mesa = peca("Mesa", Vector3.new(7.4, 0.3, 2.2),
			CFrame.new(-18.5, 3.3, z + 1.7) * CFrame.Angles(math.rad(20), 0, 0), CINZA, M.Metal)
		local function naMesa(nome, tam, x, zLocal, cor, material)
			local p = peca(nome, tam, CFrame.new(), cor, material)
			p.CFrame = mesa.CFrame * CFrame.new(x, 0.15 + tam.Y / 2, zLocal)
			return p
		end
		for linha = 0, 2 do
			for col = 0, 6 do
				naMesa("Tecla", Vector3.new(0.3, 0.12, 0.3),
					-3.2 + col * 0.42, -0.45 + linha * 0.45, PRETO)
			end
		end
		for n = 0, 2 do
			naMesa("Giro", Vector3.new(0.5, 0.35, 0.5), 0.5 + n * 0.8, -0.4, PRETO, M.Metal)
			naMesa("Marca", Vector3.new(0.08, 0.38, 0.25), 0.5 + n * 0.8, -0.5, AZUL, M.Neon)
		end
		naMesa("BaseEmergencia", Vector3.new(0.9, 0.15, 0.9), 3, 0.35, Color3.fromRGB(245, 205, 50))
		naMesa("Emergencia", Vector3.new(0.55, 0.45, 0.55), 3, 0.35, VERMELHO)

		-- monitor principal
		peca("Moldura", Vector3.new(5.4, 3.4, 0.4), CFrame.new(-19.3, 5.6, z + 0.7), PRETO, M.Metal)
		local tela = peca("Tela", Vector3.new(5, 3, 0.1), CFrame.new(-19.3, 5.6, z + 0.95),
			Color3.fromRGB(8, 28, 48))
		local gui = Instance.new("SurfaceGui")
		gui.Face = Enum.NormalId.Back
		gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		gui.PixelsPerStud = 40
		gui.LightInfluence = 0
		gui.Parent = tela
		local t = Instance.new("TextLabel")
		t.Size = UDim2.fromScale(1, 1)
		t.BackgroundTransparency = 1
		t.Font = Enum.Font.Code
		t.TextScaled = true
		t.TextColor3 = Color3.fromRGB(110, 220, 255)
		t.Text = "CONTROLE - SALA 0" .. i .. "\n> CÂMERAS: ATIVAS\n> PORTAS: MANUAL\n> STATUS: EM ESPERA"
		t.Parent = gui

		-- coluna de indicadores
		peca("Indicadores", Vector3.new(1, 3.4, 0.4), CFrame.new(-15.8, 5.6, z + 0.7), METAL, M.Metal)
		for n, cor in { VERDE, AZUL, VERMELHO } do
			peca("Lampada", Vector3.new(0.5, 0.5, 0.15),
				CFrame.new(-15.8, 7.5 - n * 0.9, z + 0.95), cor, M.Neon)
		end
	end

	print("Painéis de controle instalados")
end

return LabPainel
