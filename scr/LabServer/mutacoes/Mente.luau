-- ModuleScript: personalidade da cobaia (falas, manias, surtos e efeitos da mutação)
local Debris = game:GetService("Debris")
local Balao = require(script.Parent.Parent.Balao)
local Mente = {}
local V, C = Vector3.new, Color3.fromRGB

local CALMO = {
	{ "Respirando", 5, { "Há quanto tempo eu estou aqui?", "Vocês ainda estão me olhando?", "" } },
	{ "Olhando", 5, { "Tinha alguém atrás daquele vidro.", "Essa sala não tem relógio.", "" } },
	{ "Cocar", 4, { "Coça por dentro.", "Não para de coçar.", "" } },
	{ "Balancar", 7, { "Meu nome é Elias. Elias. Elias.", "Conta até dez. Um... dois...", "Minha filha gostava dessa música." } },
	{ "Tique", 5, { "Desculpa. Eu não controlo isso.", "De novo não.", "" } },
	{ "Chorar", 6, { "Eu só queria ir pra casa.", "Disseram que era só um exame.", "" } },
	{ "Rir", 4, { "Sabe o que é engraçado? Eu assinei.", "Ha... ha... não tem graça.", "" } },
	{ "BaterVidro", 5, { "ME DEIXA SAIR!", "Eu sei que vocês ouvem!" }, vidro = true },
}
local MUTADO = {
	{ "Tique", 4, { "Tem outra voz aqui dentro.", "Meus ossos estão se mexendo." } },
	{ "Farejar", 6, { "Eu sinto o seu cheiro.", "Fome..." } },
	{ "Surto", 3, { "SAI DE MIM!", "AAAAH!" }, surto = true },
	{ "BaterVidro", 5, { "OLHA O QUE VOCÊS FIZERAM!", "Abre. Abre. ABRE." }, vidro = true, surto = true },
	{ "Rir", 4, { "Eu estou melhor assim.", "Agora VOCÊS têm medo." } },
	{ "Chorar", 5, { "Ainda sou eu... não sou?", "Não olha pra mim." } },
	{ "Convulsao", 3, { "Está mudando de novo!" }, surto = true },
}

local function mancha(sala, pos, cor, material, tam)
	local p = Instance.new("Part")
	p.Shape, p.Size, p.Color, p.Material = Enum.PartType.Cylinder, V(0.08, tam, tam), cor, material
	p.CFrame = CFrame.new(pos.X, sala.chao.Position.Y + 0.08, pos.Z) * CFrame.Angles(0, 0, math.rad(90))
	p.Anchored, p.CanCollide, p.CanQuery, p.Transparency = true, false, false, 0.2
	p.Parent = sala.area
	Debris:AddItem(p, 12)
	return p
end

local function piscar(sala, cor, vezes)
	task.spawn(function()
		local luzes = {}
		for _, d in sala.area:GetDescendants() do
			if d:IsA("PointLight") and d.Parent.Name == "Lampada" then luzes[d] = { d.Color, d.Brightness } end
		end
		for _ = 1, vezes do
			for l in luzes do l.Color, l.Brightness = cor, math.random() * 1.5 end
			task.wait(0.12)
		end
		for l, o in luzes do l.Color, l.Brightness = o[1], o[2] end
	end)
end

-- o que cada mutação faz no ambiente durante um surto
local function efeito(sala)
	local pos = sala.dummy:GetPivot().Position
	local tem = {}
	for _, id in sala.estado.ids do tem[id] = true end
	local function espalhar(cor, material)
		for _ = 1, 5 do
			mancha(sala, pos + V(math.random(-40, 40) / 10, 0, math.random(-40, 40) / 10), cor, material, math.random(10, 30) / 10)
		end
	end
	if tem.fogo or tem.lava or tem.plasma then
		espalhar(C(255, 120, 30), Enum.Material.Neon)
		piscar(sala, C(255, 130, 60), 14)
	end
	if tem.gelo then espalhar(C(200, 240, 255), Enum.Material.Ice) end
	if tem.veneno or tem.acido or tem.radiacao then espalhar(C(130, 230, 60), Enum.Material.Neon) end
	if tem.eletricidade or tem.metal then piscar(sala, C(120, 200, 255), 22) end
	if tem.sombra or tem.cosmico then piscar(sala, C(40, 10, 80), 25) end
	if tem.pedra or tem.gigantismo or tem.monstro or tem.cristal then
		espalhar(C(60, 60, 64), Enum.Material.Slate)
		sala.dummy:SetAttribute("FxTremor", workspace:GetServerTimeNow())
	end
	piscar(sala, C(255, 60, 60), 6)
end

function Mente.Falar(sala, texto)
	if texto ~= "" then
		Balao.Falar(sala.dummy:FindFirstChild("Head"), texto, nil, 3.5)
	end
end

-- escolhe a próxima mania; devolve a animação, a duração e se precisa ir até o vidro
function Mente.Escolher(sala)
	local lista = #sala.estado.ids > 0 and MUTADO or CALMO
	local i
	repeat i = math.random(#lista) until i ~= sala.ultimaMania
	sala.ultimaMania = i
	return lista[i]
end

function Mente.Executar(sala, mania)
	Mente.Falar(sala, mania[3][math.random(#mania[3])])
	if mania.surto then efeito(sala) end
end

return Mente
