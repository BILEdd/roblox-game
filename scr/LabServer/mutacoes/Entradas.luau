-- ModuleScript: entrada de cada mutação (animação própria + efeitos do seu tipo)
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local Config = require(game:GetService("ReplicatedStorage"):WaitForChild("MutationConfig"))
local Entradas = {}
local V, C, M = Vector3.new, Color3.fromRGB, Enum.Material

local function peca(sala, tam, cf, cor, mat, forma, vida)
	local p = Instance.new("Part")
	p.Size, p.CFrame, p.Color, p.Material = tam, cf, cor, mat or M.Neon
	p.Shape = forma or Enum.PartType.Block
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	p.Parent = sala.area
	Debris:AddItem(p, vida or 3)
	return p
end
local function ir(p, tempo, props, estilo)
	TweenService:Create(p, TweenInfo.new(tempo, estilo or Enum.EasingStyle.Quad), props):Play()
end
local function anelCF(a, r, y) return V(math.cos(a) * r, y, math.sin(a) * r) end

-- efeitos básicos; c = centro no chão da cobaia
local FX = {}
function FX.chuva(sala, c, cor, mat)
	for _ = 1, 5 do
		local ini = c + V(math.random(-30, 30) / 10, 12, math.random(-30, 30) / 10)
		local p = peca(sala, V(0.25, 0.9, 0.25), CFrame.new(ini), cor, mat, nil, 0.8)
		ir(p, 0.7, { Position = ini - V(0, 12, 0) }, Enum.EasingStyle.Linear)
	end
end
function FX.subir(sala, c, cor, mat)
	for _ = 1, 5 do
		local ini = c + anelCF(math.random() * 6.28, math.random(5, 30) / 10, 0.2)
		local p = peca(sala, V(0.5, 0.5, 0.5), CFrame.new(ini), cor, mat, Enum.PartType.Ball, 1.4)
		ir(p, 1.3, { Position = ini + V(0, 7, 0), Size = V(0.05, 0.05, 0.05), Transparency = 1 })
	end
end
function FX.estacas(sala, c, cor, mat, i)
	local a = i * 1.1
	local raio = 6 - (i % 5)
	local base = c + anelCF(a, raio, -1)
	local alto = 2 + math.random() * 3
	local p = peca(sala, V(0.3, 0.3, 0.3), CFrame.new(base, c + V(0, 4, 0)), cor, mat)
	ir(p, 0.25, { Size = V(0.8, 0.8, alto), CFrame = CFrame.new(base + V(0, alto / 2, 0), c + V(0, 5, 0)) }, Enum.EasingStyle.Back)
end
function FX.orbita(sala, c, cor, mat, i)
	for k = 0, 2 do
		local a = i * 0.6 + k * 2.09
		local p = peca(sala, V(0.6, 0.6, 0.6), CFrame.new(c + anelCF(a, 3.2, 1 + (i % 12) * 0.5)), cor, mat, Enum.PartType.Ball, 0.7)
		ir(p, 0.6, { Size = V(0.05, 0.05, 0.05), Transparency = 1 })
	end
end
function FX.raios(sala, c, cor)
	local a = c + V(math.random(-6, 6), 13, math.random(-6, 6))
	local fim = c + V(0, math.random(1, 5), 0)
	for k = 1, 5 do
		local b = k == 5 and fim or a:Lerp(fim, 1 / (6 - k)) + V(math.random(-10, 10) / 10, 0, math.random(-10, 10) / 10)
		peca(sala, V(0.18, 0.18, (b - a).Magnitude), CFrame.lookAt((a + b) / 2, b), cor, M.Neon, nil, 0.14)
		a = b
	end
end
function FX.onda(sala, c, cor, mat)
	local p = peca(sala, V(0.2, 1, 1), CFrame.new(c + V(0, 0.3, 0)) * CFrame.Angles(0, 0, math.rad(90)), cor, mat, Enum.PartType.Cylinder, 0.9)
	p.Transparency = 0.3
	ir(p, 0.8, { Size = V(0.2, 22, 22), Transparency = 1 })
end
function FX.poca(sala, c, cor, mat, i)
	local pos = c + anelCF(i * 2.4, (i % 7) * 0.7, 0.07 + (i % 5) * 0.004)
	local p = peca(sala, V(0.08, 0.2, 0.2), CFrame.new(pos) * CFrame.Angles(0, 0, math.rad(90)), cor, mat, Enum.PartType.Cylinder, 9)
	ir(p, 1.2, { Size = V(0.08, 2.6, 2.6) })
end
function FX.casulo(sala, c, cor, mat, i)
	local a = i * 0.9
	local p = peca(sala, V(1.6, 0.9, 0.3), CFrame.lookAt(c + anelCF(a, 7, 1 + (i % 10) * 0.6), c + V(0, 3, 0)), cor, mat, nil, 1.3)
	ir(p, 0.9, { CFrame = CFrame.lookAt(c + anelCF(a + 1.5, 1.2, 1 + (i % 10) * 0.5), c + V(0, 3, 0)) }, Enum.EasingStyle.Back)
end
function FX.portal(sala, c, cor, mat, i)
	for k = 0, 7 do
		local a = k * 0.785 + i * 0.25
		peca(sala, V(1.3, 0.25, 0.25), CFrame.new(c + anelCF(a, 1 + (i % 6) * 0.6, 8 - (i % 6))) * CFrame.Angles(0, -a + 1.57, 0), cor, mat, nil, 0.25)
	end
end
function FX.feixe(sala, c, cor)
	local p = peca(sala, V(14, 0.5, 0.5), CFrame.new(c + V(0, 7, 0)) * CFrame.Angles(0, 0, math.rad(90)), cor, M.Neon, Enum.PartType.Cylinder, 0.6)
	p.Transparency = 0.5
	ir(p, 0.55, { Size = V(14, 6, 6), Transparency = 1 })
end

-- tipo de cada mutação: { efeitos, cor, material, intervalo, abalo }
local TIPOS = {
	veneno = { { "poca", "subir" }, C(110, 220, 50), M.Neon, 0.14 },
	gelo = { { "estacas", "chuva" }, C(175, 230, 255), M.Ice, 0.13 },
	fogo = { { "subir", "onda" }, C(255, 110, 20), M.Neon, 0.16 },
	eletricidade = { { "raios", "onda" }, C(140, 215, 255), M.Neon, 0.09, true },
	cristal = { { "estacas" }, C(195, 120, 255), M.Glass, 0.1, true },
	lava = { { "poca", "estacas" }, C(255, 75, 10), M.Neon, 0.17, true },
	sombra = { { "casulo", "portal" }, C(30, 8, 50), M.SmoothPlastic, 0.1 },
	radiacao = { { "onda", "orbita" }, C(160, 255, 40), M.Neon, 0.17 },
	plasma = { { "orbita", "raios" }, C(255, 80, 220), M.Neon, 0.1 },
	pedra = { { "casulo" }, C(105, 100, 95), M.Slate, 0.09, true },
	metal = { { "casulo", "onda" }, C(165, 175, 190), M.DiamondPlate, 0.14, true },
	mutacao = { { "poca", "casulo" }, C(170, 60, 110), M.Fabric, 0.16 },
	invisibilidade = { { "portal" }, C(210, 245, 255), M.Glass, 0.08 },
	gigantismo = { { "onda", "estacas" }, C(120, 105, 90), M.Slate, 0.22, true },
	miniatura = { { "portal", "subir" }, C(255, 190, 230), M.Neon, 0.1 },
	cosmico = { { "orbita", "portal", "chuva" }, C(110, 90, 255), M.Neon, 0.13 },
	vapor = { { "subir", "subir", "onda" }, C(230, 235, 240), M.ForceField, 0.12 },
	acido = { { "chuva", "poca" }, C(200, 255, 30), M.Neon, 0.11 },
	luz = { { "feixe", "orbita" }, C(255, 240, 180), M.Neon, 0.2 },
	monstro = { { "poca", "raios", "onda" }, C(150, 15, 20), M.Neon, 0.15, true },
}

-- toca a entrada; devolve só depois que a animação termina
function Entradas.Tocar(sala, ids)
	local dummy = sala.dummy
	local c = V(dummy:GetPivot().X, sala.chao.Position.Y, dummy:GetPivot().Z)
	local nome, lista = nil, {}
	for _, id in ids do
		if TIPOS[id] then table.insert(lista, TIPOS[id]) end
	end
	for _, r in Config.Receitas do
		local a, b = r.ingredientes[1], r.ingredientes[2]
		if table.find(ids, a) and table.find(ids, b) then nome = "E_r_" .. a .. "_" .. b break end
	end
	nome = nome or "E_" .. (ids[1] or "mutacao")
	if not TIPOS[ids[1]] and #lista == 0 then lista = { TIPOS.mutacao } end
	local duracao = 4

	local animator = dummy:FindFirstChildWhichIsA("Animator", true)
	if animator then
		for _, faixa in animator:GetPlayingAnimationTracks() do faixa:Stop(0) end
	end
	dummy:SetAttribute("PoseInicio", workspace:GetServerTimeNow())
	dummy:SetAttribute("Pose", nome)
	for _, tipo in lista do
		task.spawn(function()
			local fim, i = os.clock() + duracao - 0.6, 0
			while os.clock() < fim and dummy.Parent do
				i += 1
				for _, efeito in tipo[1] do
					-- ondas e feixes são fortes: saem com menos frequência
					if (efeito ~= "onda" and efeito ~= "feixe") or i % 5 == 1 then
						FX[efeito](sala, c, tipo[2], tipo[3], i)
					end
				end
				if tipo[5] and i % 8 == 1 then dummy:SetAttribute("FxTremor", workspace:GetServerTimeNow()) end
				task.wait(tipo[4] * #lista)
			end
		end)
	end
	task.wait(duracao)
	for _, tipo in lista do FX.onda(sala, c, tipo[2], tipo[3]) end
end

return Entradas
