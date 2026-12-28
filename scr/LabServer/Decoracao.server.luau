-- Script de servidor: equipamentos extras no laboratório (não altera nada do que já existe)
local lab = workspace:WaitForChild("Laboratory")
local piso = lab:WaitForChild("Structure"):WaitForChild("Floor"):WaitForChild("Piso")
if lab:GetAttribute("Versao") ~= 2 then return end
local origem = piso.Position + Vector3.new(9, 0.2, -95)
local C, V, M = Color3.fromRGB, Vector3.new, Enum.Material
local pasta = Instance.new("Model")
pasta.Name, pasta.Parent = "DecorExtra", lab

local function peca(nome, tam, pos, cor, material, cilindro)
	local p = Instance.new("Part")
	p.Name, p.Size, p.Color, p.Material, p.Anchored = nome, tam, cor, material or M.SmoothPlastic, true
	p.CFrame = CFrame.new(origem + pos)
	if cilindro then
		p.Shape = Enum.PartType.Cylinder
		p.Size = V(tam.Y, tam.X, tam.Z)
		p.CFrame *= CFrame.Angles(0, 0, math.rad(90))
	end
	p.Parent = pasta
	return p
end

local function tanque(x, z, cor)
	peca("Base", V(3.6, 1, 3.6), V(x, 0.5, z), C(40, 45, 55), M.Metal, true)
	peca("Vidro", V(3, 6, 3), V(x, 4, z), C(190, 230, 255), M.Glass, true).Transparency = 0.75
	local liquido = peca("Liquido", V(2.6, 5, 2.6), V(x, 3.6, z), cor, M.Neon, true)
	liquido.Transparency, liquido.CanCollide = 0.6, false
	peca("Tampa", V(3.6, 0.8, 3.6), V(x, 7.4, z), C(40, 45, 55), M.Metal, true)
	peca("Cano", V(0.6, 12.2, 0.6), V(x, 13.9, z), C(120, 130, 145), M.Metal, true)
	local luz = Instance.new("PointLight")
	luz.Color, luz.Range, luz.Brightness, luz.Parent = cor, 10, 0.8, liquido
	local bolhas = Instance.new("ParticleEmitter")
	bolhas.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	bolhas.Color, bolhas.Size = ColorSequence.new(cor), NumberSequence.new(0.3)
	bolhas.Rate, bolhas.Speed, bolhas.Lifetime, bolhas.Parent = 4, NumberRange.new(0.6), NumberRange.new(2), liquido
end

local function bancada(x, z)
	peca("Tampo", V(6, 0.3, 2.6), V(x, 3, z), C(230, 234, 240), M.Marble)
	for _, l in { -2.7, 2.7 } do peca("Pe", V(0.3, 2.85, 2.2), V(x + l, 1.42, z), C(60, 66, 76), M.Metal) end
	peca("Suporte", V(3.4, 0.2, 0.8), V(x, 3.25, z), C(60, 66, 76), M.Metal)
	for i, cor in { C(40, 140, 255), C(70, 220, 110), C(165, 100, 235), C(245, 190, 45), C(230, 55, 55) } do
		local px = x - 1.8 + i * 0.6
		peca("Liquido", V(0.28, 0.7, 0.28), V(px, 3.7, z), cor, M.Neon, true)
		peca("Tubo", V(0.36, 1.3, 0.36), V(px, 4, z), C(220, 240, 255), M.Glass, true).Transparency = 0.7
	end
end

tanque(-11, 155, C(70, 255, 140))
tanque(-6, 155, C(60, 170, 255))
tanque(-1, 155, C(190, 90, 255))
tanque(-27, 4, C(60, 200, 255))
bancada(-18, 185)
bancada(-10, 185)
for i = 0, 2 do -- faixas de segurança nas portas
	local z = 30 + i * 40
	for k = 0, 6 do
		peca("Faixa", V(1.6, 0.04, 0.5), V(1.8, 0.03, z + 30.3 + k), k % 2 == 0 and C(245, 205, 50) or C(25, 25, 30))
	end
end
