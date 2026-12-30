-- ModuleScript: a cobaia afunda na areia e um verme gigante irrompe no lugar
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local Verme = {}
local Medidas = require(script.Parent.Parent.VermeMedidas)
local GIRO = 0 -- se a boca nascer virada para trás, troque para 180
local V, C, M = Vector3.new, Color3.fromRGB, Enum.Material
local AREIA, COURO, SULCO = C(196, 150, 92), C(150, 112, 74), C(96, 68, 46)

local function peca(pai, nome, tam, cor, mat, forma)
	local p = Instance.new("Part")
	p.Name, p.Size, p.Color, p.Material = nome, tam, cor, mat or M.Slate
	p.Shape = forma or Enum.PartType.Block
	p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery = true, false, false, false
	p.Parent = pai
	return p
end

function Verme.Remover(sala)
	if sala.verme then
		sala.verme:Destroy()
		sala.verme = nil
	end
	if sala.pivoAntes then
		if sala.dummy and sala.dummy.Parent then sala.dummy:PivotTo(sala.pivoAntes) end
		sala.pivoAntes = nil
	end
end

function Verme.Iniciar(sala)
	local dummy = sala.dummy
	local pivo = dummy:GetPivot()
	local base = V(pivo.X, sala.chao.Position.Y, pivo.Z)
	local modelo = Instance.new("Model")
	modelo.Name = "VermeDuna"
	modelo:SetAttribute("Base", base)
	sala.verme, sala.pivoAntes = modelo, pivo
	modelo.Parent = sala.area

	-- areia se espalha e a cobaia afunda
	local areia = peca(modelo, "Areia", V(0.3, 1, 1), AREIA, M.Sand, Enum.PartType.Cylinder)
	areia.CFrame = CFrame.new(base + V(0, 0.1, 0)) * CFrame.Angles(0, 0, math.rad(90))
	TweenService:Create(areia, TweenInfo.new(2), { Size = V(0.3, 20, 20) }):Play()
	modelo:SetAttribute("Tremor", workspace:GetServerTimeNow())
	for i = 1, 40 do
		if not modelo.Parent then return end
		dummy:PivotTo(pivo - V(0, i * 0.2, 0))
		task.wait(0.05)
	end

	local function pedra(raio, tam)
		local a = math.random() * math.pi * 2
		local p = peca(modelo, "Pedra", V(tam, tam * 0.7, tam), AREIA:Lerp(SULCO, math.random()), M.Sandstone)
		p.CFrame = CFrame.new(base + V(math.cos(a) * raio, 0.3, math.sin(a) * raio))
			* CFrame.Angles(math.random() * 3, math.random() * 3, math.random() * 3)
		return p
	end
	for _ = 1, 30 do pedra(3 + math.random() * 6, 0.4 + math.random() * 1.6) end

	-- corpo: anéis (o cliente anima posição e ondulação)
	local N = 22
	modelo:SetAttribute("Aneis", N)
	for i = 1, N do
		local d = 5.6 - i / N * 1.6
		local anel = peca(modelo, "Anel" .. i, V(0.85, d, d), i % 3 == 0 and SULCO or COURO:Lerp(AREIA, (i % 2) * 0.4), M.Slate, Enum.PartType.Cylinder)
		anel.Position = base - V(0, 8, 0)
	end

	-- boca: goela escura, três coroas de dentes e um brilho no fundo
	local boca = Instance.new("Model")
	boca.Name, boca.Parent = "Boca", modelo
	local centro = peca(boca, "Goela", V(3.6, 3.6, 0.3), C(30, 10, 8), M.SmoothPlastic, Enum.PartType.Ball)
	centro.Size = V(3.6, 3.6, 3.6)
	centro.CFrame = CFrame.new(base - V(0, 20, 0))
	boca.PrimaryPart = centro
	local function dente(raio, z, ang, comp, grosso, cor)
		local fora = V(math.cos(ang) * raio, math.sin(ang) * raio, z)
		local ponta = V(math.cos(ang) * raio * 0.6, math.sin(ang) * raio * 0.6, z - comp * 0.8)
		for s = 0, 2 do
			local a, b = fora:Lerp(ponta, s / 3), fora:Lerp(ponta, (s + 1) / 3)
			local g = grosso * (1 - s * 0.3)
			local p = peca(boca, "Dente", V(g, g, (b - a).Magnitude + 0.05), cor, M.SmoothPlastic)
			p.CFrame = centro.CFrame * CFrame.lookAt((a + b) / 2, b)
		end
	end
	for i = 0, 19 do dente(2.6, -0.9, i / 20 * math.pi * 2, 1.7, 0.42, C(225, 205, 165)) end
	for i = 0, 15 do dente(2.0, -0.5, (i + 0.5) / 16 * math.pi * 2, 1.3, 0.3, C(200, 170, 130)) end
	for i = 0, 11 do dente(1.3, -0.2, i / 12 * math.pi * 2, 0.9, 0.2, C(170, 120, 90)) end
	for i = 0, 27 do -- lábio
		local a = i / 28 * math.pi * 2
		local p = peca(boca, "Labio", V(0.8, 0.8, 1.5), i % 2 == 0 and SULCO or COURO, M.Slate)
		p.CFrame = centro.CFrame * CFrame.new(math.cos(a) * 2.8, math.sin(a) * 2.8, -0.4) * CFrame.Angles(0, 0, a)
	end
	local luz = Instance.new("PointLight")
	luz.Color, luz.Range, luz.Brightness, luz.Parent = C(255, 120, 40), 14, 2, centro

	-- com o VermeKit importado, as peças simples dão lugar às malhas do Blender
	local assets = game:GetService("ServerStorage"):FindFirstChild("LabAssets")
	local kit = assets and assets:FindFirstChild("VermeKit")
	if kit then
		local function malha(nome, cor, mat)
			local p = kit:FindFirstChild(nome, true):Clone()
			p:ClearAllChildren()
			p.TextureID, p.Size, p.Color, p.Material = "", Medidas[nome][1], cor, mat
			p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
			return p
		end
		for i = 1, N do
			local antigo = modelo["Anel" .. i]
			local anel = malha("Verme-Anel-1", antigo.Color, M.Slate)
			anel.Name, anel.Size, anel.Position = antigo.Name, antigo.Size, antigo.Position
			anel.Parent = modelo
			local placa = malha("Verme-Placa-1", SULCO:Lerp(AREIA, 0.25), M.Sandstone)
			placa.Name, placa.Position = "Placa" .. i, antigo.Position
			placa.Parent = modelo
			antigo:Destroy()
		end
		for _, p in boca:GetChildren() do
			if p ~= centro then p:Destroy() end
		end
		centro.Transparency = 1
		for nome, cor in { ["Verme-Labio-1"] = COURO, ["Verme-Dentes-1"] = C(228, 212, 176),
			["Verme-Goela-1"] = C(70, 16, 12), ["Verme-Goela-2"] = C(120, 34, 24), ["Verme-Capuz-1"] = COURO } do
			local p = malha(nome, cor, M.SmoothPlastic)
			p.CFrame = centro.CFrame * CFrame.new(Medidas[nome][2]) * CFrame.Angles(0, math.rad(GIRO), 0)
			p.Parent = boca
		end
	end

	-- erupção: poeira e pedras voando
	modelo:SetAttribute("Inicio", workspace:GetServerTimeNow())
	modelo:SetAttribute("Tremor", workspace:GetServerTimeNow())
	for _ = 1, 45 do
		local p = pedra(1 + math.random() * 2, 0.3 + math.random() * 0.8)
		p.Anchored = false
		p.AssemblyLinearVelocity = V(math.random(-22, 22), math.random(30, 55), math.random(-22, 22))
		Debris:AddItem(p, 3)
	end
	local poeira = Instance.new("ParticleEmitter")
	poeira.Color = ColorSequence.new(AREIA)
	poeira.Size = NumberSequence.new(1.5, 5)
	poeira.Transparency = NumberSequence.new(0.4, 1)
	poeira.Lifetime, poeira.Speed = NumberRange.new(1.5, 3), NumberRange.new(2, 7)
	poeira.SpreadAngle, poeira.Rate, poeira.EmissionDirection = Vector2.new(70, 70), 25, Enum.NormalId.Right
	poeira.Parent = areia
	poeira:Emit(80)
	sala.animacao = "Infectado"
end

return Verme
