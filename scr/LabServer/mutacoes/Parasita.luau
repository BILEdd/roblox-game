-- ModuleScript: sequência de infecção por parasita (original, tudo feito por código)
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")

local Parasita = {}
local V = Vector3.new
local CARNE, ESCURO, SANGUE = Color3.fromRGB(92, 36, 70), Color3.fromRGB(38, 18, 30), Color3.fromRGB(105, 8, 12)

local function peca(pai, nome, tam, cor, material, forma)
	local p = Instance.new("Part")
	p.Name, p.Size, p.Color, p.Material = nome, tam, cor, material or Enum.Material.SmoothPlastic
	p.Shape = forma or Enum.PartType.Block
	p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.Massless = true, false, false, false, true
	p.Parent = pai
	return p
end

local function posar(dummy, nome)
	dummy:SetAttribute("PoseInicio", workspace:GetServerTimeNow())
	dummy:SetAttribute("Pose", nome)
end

local function sangue(pasta, centro, y, quantidade, raio)
	for _ = 1, quantidade do
		local d = math.random(3, 14) / 10
		local ang, r = math.random() * math.pi * 2, math.random() * raio
		local m = peca(pasta, "Sangue", V(0.04, 0.1, 0.1), SANGUE, Enum.Material.Glass, Enum.PartType.Cylinder)
		m.CFrame = CFrame.new(centro.X + math.cos(ang) * r, y + 0.03 + math.random() * 0.02, centro.Z + math.sin(ang) * r)
			* CFrame.Angles(0, 0, math.rad(90))
		TweenService:Create(m, TweenInfo.new(0.5), { Size = V(0.04, d, d) }):Play()
	end
end

-- criatura com corpo e oito patas; devolve o modelo
local function criatura(pasta, cf)
	local modelo = Instance.new("Model")
	modelo.Name = "Criatura"
	local corpo = peca(modelo, "Corpo", V(0.8, 0.6, 1), CARNE, nil, Enum.PartType.Ball)
	corpo.Size = V(0.8, 0.8, 0.8)
	corpo.CFrame = cf
	modelo.PrimaryPart = corpo
	for i = 0, 7 do
		local lado = i < 4 and -1 or 1
		local z = (i % 4 - 1.5) * 0.3
		local joelho = cf * V(lado * 0.8, 0.4, z * 1.8)
		local pontos = { cf * V(lado * 0.3, 0, z), joelho, cf * V(lado * 1.2, -0.35, z * 2.6) }
		for s = 1, 2 do
			local a, b = pontos[s], pontos[s + 1]
			local pata = peca(modelo, "Pata", V(0.11, 0.11, (b - a).Magnitude), ESCURO)
			pata.CFrame = CFrame.lookAt((a + b) / 2, b)
		end
	end
	modelo.Parent = pasta
	return modelo
end

-- move o modelo suavemente; altura > 0 faz um salto em arco
local function mover(modelo, destino, tempo, altura)
	local origem = modelo:GetPivot()
	local inicio = os.clock()
	repeat
		task.wait()
		local k = math.min((os.clock() - inicio) / tempo, 1)
		local tremida = altura == 0 and math.sin(k * tempo * 40) * 0.08 or 0
		modelo:PivotTo(origem:Lerp(destino, k) + V(0, math.sin(k * math.pi) * altura + tremida, 0))
	until k >= 1
end

-- patas enormes que rasgam as costas e crescem a partir do tronco
local function patasNasCostas(dummy, s)
	local tronco = dummy:FindFirstChild("UpperTorso") or dummy:FindFirstChild("Torso")
	if not tronco then return end
	for _, lado in { -1, 1 } do
		for nivel = 0, 1 do
			local raiz = V(lado * 0.4, 0.4 - nivel * 0.7, 0.5) * s
			local joelho = V(lado * 2.3, 2 - nivel * 1.6, 1) * s
			local ponta = V(lado * 2.8, -1.6 - nivel * 0.8, -0.8) * s
			for i, trecho in { { raiz, joelho, 0.3 }, { joelho, ponta, 0.18 } } do
				local a, b = trecho[1], trecho[2]
				local p = peca(dummy, "PataInfectada", V(0.05, 0.05, 0.05), i == 1 and CARNE or ESCURO)
				p.Anchored = false
				local w = Instance.new("Weld")
				w.Part0, w.Part1 = tronco, p
				w.C0 = CFrame.lookAt(raiz, b)
				w.Parent = p
				local info = TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out, 0, false, (i - 1) * 0.3)
				TweenService:Create(p, info, { Size = V(trecho[3] * s, trecho[3] * s, (b - a).Magnitude) }):Play()
				TweenService:Create(w, info, { C0 = CFrame.lookAt((a + b) / 2, b) }):Play()
			end
		end
	end
end

-- manchas no chão em volta da cobaia (somem em "Remover modificações")
function Parasita.Sangue(sala, quantidade, raio)
	if not sala.pastaParasita then
		sala.pastaParasita = Instance.new("Folder")
		sala.pastaParasita.Name = "Parasita"
		sala.pastaParasita.Parent = sala.area
	end
	sangue(sala.pastaParasita, sala.dummy:GetPivot().Position, sala.chao.Position.Y, quantidade, raio)
end

function Parasita.Remover(sala)
	if sala.pastaParasita then
		sala.pastaParasita:Destroy()
		sala.pastaParasita = nil
	end
end

function Parasita.Iniciar(sala)
	Parasita.Remover(sala)
	local dummy = sala.dummy
	local pasta = Instance.new("Folder")
	pasta.Name = "Parasita"
	pasta.Parent = sala.area
	sala.pastaParasita = pasta

	local pivo = dummy:GetPivot()
	local chao = sala.chao.Position.Y
	local s = dummy:GetScale()

	-- 1. a criatura aparece e rasteja até a cobaia
	posar(dummy, "Medo")
	local de = V(pivo.X, chao + 0.4, pivo.Z) + pivo.LookVector * 6
	local perto = V(pivo.X, chao + 0.4, pivo.Z) + pivo.LookVector * 2.5
	local bicho = criatura(pasta, CFrame.lookAt(de, perto))
	mover(bicho, CFrame.lookAt(perto, V(pivo.X, chao + 0.4, pivo.Z)), 1.6, 0)

	-- 2. salta no peito
	local tronco = dummy:FindFirstChild("UpperTorso") or dummy:FindFirstChild("HumanoidRootPart")
	local peito = tronco.Position + pivo.LookVector * 0.8
	mover(bicho, CFrame.lookAt(peito, peito + Vector3.yAxis, pivo.LookVector), 0.4, 1.5)
	posar(dummy, "Cambalear")
	task.wait(1.4)
	bicho:Destroy()
	sangue(pasta, pivo.Position, chao, 6, 1.5)
	task.wait(0.8)

	-- 3. cai de joelhos e convulsiona
	posar(dummy, "Ajoelhar")
	task.wait(1.6)
	dummy:SetAttribute("FxParasita", workspace:GetServerTimeNow())
	posar(dummy, "Convulsao")
	task.wait(2.2)

	-- 4. as patas rompem as costas
	patasNasCostas(dummy, s)
	sangue(pasta, pivo.Position, chao, 22, 4)
	for _, p in dummy:GetChildren() do
		if p:IsA("BasePart") and p.Name ~= "HumanoidRootPart" then
			TweenService:Create(p, TweenInfo.new(1.5), { Color = p.Color:Lerp(Color3.fromRGB(150, 135, 140), 0.6) }):Play()
		end
	end
	posar(dummy, "Rugido")
	task.wait(1.5)

	sala.animacao = "Infectado"
	posar(dummy, "Infectado")
end

return Parasita
