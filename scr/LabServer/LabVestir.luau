-- ModuleScript: troca os blocos do LabNovo pelas peças do Blender (ServerStorage.LabAssets.LabKit)
--   require(game.ServerScriptService.LabServer.LabVestir).Build()
local Medidas = require(script.Parent.KitMedidas)
local LabVestir = {}
local V, C, M = Vector3.new, Color3.fromRGB, Enum.Material
local GIRO = 0 -- se as peças vierem viradas de costas, troque para 180

local ESTILO = {
	Base = { C(38, 46, 52), M.Metal }, Placa = { C(150, 160, 164), M.Metal },
	Metal = { C(70, 80, 88), M.DiamondPlate }, Folha = { C(84, 94, 102), M.Metal },
	Luz = { C(120, 245, 230), M.Neon },
}

function LabVestir.Build()
	local assets = game:GetService("ServerStorage"):FindFirstChild("LabAssets")
	local kit = assets and assets:FindFirstChild("LabKit")
	assert(kit, "Coloque o modelo importado em ServerStorage > LabAssets > LabKit")
	for nome in Medidas do
		local p = kit:FindFirstChild(nome, true)
		assert(p and p:IsA("MeshPart"), "Falta a peça no LabKit: " .. nome)
	end

	require(script.Parent.LabNovo).Build() -- base limpa (guarda o anterior)
	local lab = workspace.Laboratory
	local piso = lab.Structure.Floor.Piso
	local O = piso.Position - V(3, -0.5, 54) -- mesma origem do LabNovo
	local pasta = Instance.new("Model")
	pasta.Name, pasta.Parent = "Kit", lab

	local function parte(nome, cf, pai)
		local p = kit:FindFirstChild(nome, true):Clone()
		p:ClearAllChildren()
		local tam, centro = table.unpack(Medidas[nome])
		local estilo = ESTILO[nome:match("_(%a+)$")]
		p.Name, p.Size, p.Color, p.Material = nome, tam, estilo[1], estilo[2]
		p.CFrame = cf * CFrame.new(centro) * CFrame.Angles(0, math.rad(GIRO), 0)
		p.TextureID, p.Anchored = "", true
		p.CanCollide = false -- a colisão continua nos blocos
		p.Parent = pai or pasta
		return p
	end
	-- coloca todas as partes de um módulo; giro em graus no eixo vertical
	local function modulo(prefixo, x, y, z, giro)
		local cf = CFrame.new(O + V(x, y, z)) * CFrame.Angles(0, math.rad(giro or 0), 0)
		for nome in Medidas do
			if nome:match("^(%a+)_") == prefixo then parte(nome, cf) end
		end
	end

	for i = 0, 17 do
		local z = 3 + i * 6
		modulo("Parede", 33.7, 7, z, 180) -- fundo do salão
	end
	for i = 0, 4 do
		modulo("Parede", 3 + i * 6, 7, 0.3, -90)
		modulo("Parede", 3 + i * 6, 7, 107.7, 90)
	end
	for n = 1, 3 do
		local z0 = (n - 1) * 36
		for i = 0, 5 do modulo("Parede", -26.7, 7, z0 + 3 + i * 6, 0) end
		for i = 0, 3 do
			modulo("Parede", -23 + i * 6, 7, z0 + 0.9, -90)
			modulo("Parede", -23 + i * 6, 7, z0 + 35.1, 90)
		end
		for _, dz in { -9, 9 } do modulo("Lampada", -14, 13.7, z0 + 18 + dz) end

		-- porta: a própria folha vira a malha, então continua deslizando
		local porta = lab.Structure.Doors["Porta0" .. n]
		local antiga = porta.Folha
		local nova = parte("Porta_Folha", CFrame.new(antiga.Position), porta)
		antiga:Destroy()
		nova.Name, nova.CanCollide = "Folha", true

		local painel = lab.TestRooms["TestRoom" .. n].PainelExterno
		painel.Gabinete.Transparency = 1
		painel.Mesa.Transparency = 1
		for _, d in painel:GetChildren() do
			if d.Name == "Tecla" or d.Name == "Indicador" then d:Destroy() end
		end
		modulo("Console", 2.2, 2, z0 + 18, 0)
	end
	for z = 8, 100, 18 do modulo("Lampada", 15, 15.7, z) end
	for i = 0, 8 do
		modulo("Cano", 31.5, 14.6, 6 + i * 12)
		modulo("Cano", 6, 15.2, 6 + i * 12)
	end

	for _, d in lab.Capsulas:GetChildren() do
		if d.Name == "Base" or d.Name == "Tampa" or d.Name == "Anel" then d:Destroy() end
	end
	for _, z in { 20, 34, 74 } do
		modulo("CapsulaBase", 29, 2, z)
		modulo("CapsulaTampa", 29, 12.2, z)
	end
	-- remove os enfeites de bloco que o kit substitui
	for _, d in lab.Structure.Walls:GetChildren() do
		if d.Name == "PainelParede" or d.Name == "Friso" then d:Destroy() end
	end
	print("[LabVestir] laboratório montado. Salve o lugar (Ctrl+S).")
end

return LabVestir
