-- ModuleScript: veste a cobaia com os modelos do Blender (ServerStorage.LabAssets.MutKit)
local ServerStorage = game:GetService("ServerStorage")
local Config = require(game:GetService("ReplicatedStorage"):WaitForChild("MutationConfig"))
local Medidas = require(script.Parent.Parent.MutMedidas)

local Modelos = {}
local GIRO = 0 -- se as peças nascerem de costas, troque para 180
local SLOTS = { cab = "Head", tro = "UpperTorso", bE = "LeftUpperArm", bD = "RightUpperArm",
	mE = "LeftLowerArm", mD = "RightLowerArm" }
local COR_PADRAO = Color3.fromRGB(205, 170, 150)

-- receitas viram um modelo próprio; o resto entra como está
local function chaves(ids)
	local resto, lista = table.clone(ids), {}
	table.sort(resto)
	for _, r in Config.Receitas do
		local a, b = r.ingredientes[1], r.ingredientes[2]
		if table.find(resto, a) and table.find(resto, b) then
			table.remove(resto, table.find(resto, a))
			table.remove(resto, table.find(resto, b))
			table.insert(lista, { chave = "r_" .. a .. "_" .. b, cor = r.cores[1], brilho = r.cores[2] })
		end
	end
	for _, id in resto do
		local cor = Config.PorId[id].cor or COR_PADRAO
		table.insert(lista, { chave = id, cor = cor, brilho = cor:Lerp(Color3.new(1, 1, 1), 0.35) })
	end
	return lista
end

function Modelos.Aplicar(model, ids)
	local assets = ServerStorage:FindFirstChild("LabAssets")
	local kit = assets and assets:FindFirstChild("MutKit")
	if not kit or not ids then return false end

	local lista = chaves(ids)
	local escala = model:GetScale()

	-- quais slots cada mutação tem
	local disponiveis = {}
	for nome in Medidas do
		local chave, slot, tom = table.unpack(string.split(nome, "-"))
		disponiveis[slot] = disponiveis[slot] or {}
		disponiveis[slot][chave] = disponiveis[slot][chave] or {}
		table.insert(disponiveis[slot][chave], { nome = nome, tom = tom })
	end

	-- na mistura, cada região do corpo vem de uma mutação diferente
	local ordem = { "cab", "tro", "bE", "bD", "mE", "mD" }
	local dono = { cab = 1, tro = 2, bE = 3, bD = 3, mE = 4, mD = 4 }
	local usados = {}
	local function vestir(slot, i)
		local parte = model:FindFirstChild(SLOTS[slot])
		local item = lista[i]
		local pecas = parte and disponiveis[slot] and disponiveis[slot][item.chave]
		if not pecas then return false end
		-- o brilho vem da outra mutação: a junção ganha cores novas
		local outro = lista[i % #lista + 1]
		for _, info in pecas do
			local origem = kit:FindFirstChild(info.nome, true)
			if not origem then continue end
			local p = origem:Clone()
			p:ClearAllChildren()
			local tam, centro = table.unpack(Medidas[info.nome])
			p.Name, p.Size, p.TextureID = "Modelo", tam * escala, ""
			p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.Massless = false, false, false, false, true
			if info.tom == "1" then
				p.Color, p.Material = item.cor, Enum.Material.SmoothPlastic
			elseif info.tom == "2" then
				p.Color, p.Material = outro.brilho, Enum.Material.Neon
			else
				p.Color, p.Material = item.cor:Lerp(Color3.new(0, 0, 0), 0.65), Enum.Material.Metal
			end
			local solda = Instance.new("Weld")
			solda.Part0, solda.Part1 = parte, p
			solda.C0 = CFrame.new(centro * escala) * CFrame.Angles(0, math.rad(GIRO), 0)
			p.CFrame = parte.CFrame * solda.C0
			solda.Parent = p
			p.Parent = model
		end
		usados[i] = true
		return true
	end

	for _, slot in ordem do
		local preferido = (dono[slot] - 1) % #lista + 1
		for passo = 0, #lista - 1 do
			if vestir(slot, (preferido - 1 + passo) % #lista + 1) then break end
		end
	end
	-- ninguém fica de fora: quem não ganhou região entra por cima
	for i in lista do
		if not usados[i] then
			for _, slot in ordem do vestir(slot, i) end
		end
	end
	return true
end

return Modelos
