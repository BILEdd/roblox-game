-- ModuleScript em ReplicatedStorage: dados das modificações (adicione novas só aqui)
local C = Color3.fromRGB
local M = Enum.Material
local Config = { MaxSelecao = 4, Lista = {}, PorId = {}, Receitas = {} }

-- particula: textura ("brilho", "fumaca" ou "fogo"), cor, quantidade, subida
local function P(tex, cor, rate, subida)
	return { tex = tex, cor = cor, rate = rate, subida = subida }
end

local function add(id, nome, icone, descricao, dados)
	dados.id, dados.nome, dados.icone, dados.descricao = id, nome, icone, descricao
	table.insert(Config.Lista, dados)
	Config.PorId[id] = dados
end

add("veneno", "Veneno", "☠️", "Toxinas verdes borbulham pela pele.",
	{ cor = C(90,170,50), material = M.Slate, particulas = { P("fumaca", C(110,220,60), 8, 2) }, extras = {"bolhas"}, acoes = {"tremer"} })
add("gelo", "Gelo", "❄️", "Congela o corpo e solta cristais de neve.",
	{ cor = C(170,225,255), material = M.Ice, transparencia = 0.15, particulas = { P("brilho", C(220,245,255), 14, -2) }, extras = {"cristais","contorno"}, acoes = {} })
add("fogo", "Fogo", "🔥", "Chamas vivas com luz alaranjada.",
	{ cor = C(255,110,30), material = M.Neon, particulas = { P("fogo", C(255,140,30), 30, 5) }, extras = {}, acoes = {"pulsar"} })
add("eletricidade", "Eletricidade", "⚡", "Descargas saltam entre os membros.",
	{ cor = C(255,230,70), material = M.SmoothPlastic, particulas = { P("brilho", C(255,240,120), 18, 0) }, extras = {"arcos"}, acoes = {"tremer"} })
add("cristal", "Cristal", "💎", "Cristais brotam do corpo.",
	{ cor = C(120,210,235), material = M.Glass, transparencia = 0.25, particulas = { P("brilho", C(200,250,255), 5, 1) }, extras = {"cristais"}, acoes = {} })
add("lava", "Lava", "🌋", "Rocha vulcânica incandescente.",
	{ cor = C(190,65,25), material = M.CrackedLava, particulas = { P("fumaca", C(60,50,45), 6, 4), P("brilho", C(255,120,30), 10, 3) }, extras = {"placas"}, acoes = {"pulsar"} })
add("sombra", "Sombra", "🌑", "Uma escuridão viva envolve a cobaia.",
	{ cor = C(22,16,32), material = M.SmoothPlastic, particulas = { P("fumaca", C(25,10,40), 16, 1) }, extras = {"contorno"}, acoes = {"flutuar"} })
add("radiacao", "Radiação", "☢️", "Brilho verde radioativo.",
	{ cor = C(150,255,60), material = M.Neon, particulas = { P("brilho", C(160,255,70), 12, 1) }, extras = {"anel"}, acoes = {"pulsar"} })
add("plasma", "Plasma", "🟣", "Energia colorida orbita o corpo.",
	{ cor = C(220,70,255), material = M.ForceField, particulas = { P("brilho", C(90,180,255), 16, 2) }, extras = {"orbitas"}, acoes = {"pulsar"} })
add("pedra", "Pedra", "🪨", "Pele rochosa e pesada.",
	{ cor = C(115,110,105), material = M.Rock, escala = 1.1, particulas = { P("fumaca", C(140,130,120), 3, -1) }, extras = {"placas"}, acoes = {} })
add("metal", "Metal", "⚙️", "Blindagem metálica reflexiva.",
	{ cor = C(175,182,195), material = M.Metal, reflexo = 0.45, particulas = {}, extras = {"placas"}, acoes = {} })
add("mutacao", "Mutação", "🧬", "Crescimentos e deformações físicas.",
	{ cor = C(185,100,140), material = M.Fabric, particulas = { P("brilho", C(255,120,180), 4, 1) }, extras = {"bolhas","espinhos"}, acoes = {"tremer"} })
add("invisibilidade", "Invisibilidade", "👻", "O corpo quase desaparece.",
	{ cor = C(200,235,255), material = M.Glass, transparencia = 0.75, particulas = { P("brilho", C(220,240,255), 3, 0) }, extras = {}, acoes = {"piscar"} })
add("gigantismo", "Gigantismo", "🦣", "A cobaia cresce.",
	{ escala = 1.7, particulas = { P("fumaca", C(200,190,170), 3, -2) }, extras = {}, acoes = {} })
add("miniatura", "Miniaturização", "🐜", "A cobaia encolhe.",
	{ escala = 0.5, particulas = { P("brilho", C(255,200,240), 8, 2) }, extras = {}, acoes = {} })
add("cosmico", "Energia Cósmica", "🌌", "Estrelas giram ao redor do corpo.",
	{ cor = C(45,40,120), material = M.Neon, transparencia = 0.2, particulas = { P("brilho", C(255,255,255), 22, 1) }, extras = {"orbitas"}, acoes = {"flutuar"} })
add("vapor", "Vapor", "💨", "Jatos de fumaça quente.",
	{ cor = C(190,195,205), material = M.Metal, particulas = { P("fumaca", C(235,235,240), 22, 6) }, extras = {}, acoes = {} })
add("acido", "Ácido", "🧪", "Superfície corrosiva que goteja.",
	{ cor = C(185,230,30), material = M.CorrodedMetal, particulas = { P("brilho", C(200,255,40), 16, -5), P("fumaca", C(150,190,60), 4, 2) }, extras = {"bolhas"}, acoes = {} })
add("luz", "Luz", "☀️", "Brilho intenso e partículas luminosas.",
	{ cor = C(255,245,200), material = M.Neon, particulas = { P("brilho", C(255,250,210), 28, 3) }, extras = {"anel","contorno"}, acoes = {"flutuar"} })
add("monstro", "Monstro", "👹", "Vira uma criatura com chifres e espinhos.",
	{ cor = C(85,115,60), material = M.Slate, escala = 1.35, particulas = { P("fumaca", C(90,20,20), 5, 1) }, extras = {"chifres","espinhos","contorno"}, acoes = {"tremer"} })

add("soro_golias", "Soro Golias", "🕷️", "Injeta o soro numa aranha-golias. Use sozinho.",
	{ particulas = {}, extras = {}, acoes = {} })

add("parasita", "Parasita", "🪱", "Um parasita toma o corpo. Use sozinho.",
	{ particulas = {}, extras = {}, acoes = {} })

add("verme", "Verme das Areias", "🪱", "A cobaia vira um verme colossal. Use sozinho.",
	{ particulas = {}, extras = {}, acoes = {} })

local function receita(a, b, nome, descricao, dados)
	dados.ingredientes, dados.nome, dados.descricao = { a, b }, nome, descricao
	table.insert(Config.Receitas, dados)
end

receita("fogo", "gelo", "Criogênico Instável", "Metade congela enquanto a outra queima.",
	{ cores = { C(120,220,255), C(255,100,40) }, materiais = { M.Ice, M.Neon }, particulas = { P("fogo", C(80,190,255), 22, 5), P("fumaca", C(235,245,255), 12, 3) }, extras = {"cristais","arcos"}, acoes = {"tremer","piscar"} })
receita("veneno", "eletricidade", "Toxina Elétrica", "Veneno eletrificado em surtos.",
	{ cores = { C(60,110,30), C(210,255,40) }, materiais = { M.Slate, M.Neon }, particulas = { P("fumaca", C(150,255,30), 12, 2), P("brilho", C(255,255,90), 30, 0) }, extras = {"arcos","bolhas","contorno"}, acoes = {"tremer"} })
receita("lava", "cristal", "Cristal Vulcânico", "Cristais incandescentes rompem a rocha.",
	{ cores = { C(45,30,35), C(255,80,60) }, materiais = { M.Basalt, M.Neon }, escala = 1.15, particulas = { P("brilho", C(255,100,60), 14, 3) }, extras = {"cristais","placas","espinhos"}, acoes = {"pulsar"} })
receita("sombra", "cosmico", "Entidade do Vazio", "Um buraco no espaço com forma humana.",
	{ cores = { C(5,0,15), C(75,30,150) }, materiais = { M.Neon, M.ForceField }, escala = 1.25, particulas = { P("fumaca", C(30,0,60), 18, 1), P("brilho", C(190,150,255), 30, 0) }, extras = {"anel","orbitas","nucleo","contorno"}, acoes = {"flutuar","girar"} })
receita("metal", "eletricidade", "Organismo Tecnológico", "Chassi metálico com circuitos vivos.",
	{ cores = { C(100,110,125), C(0,230,255) }, materiais = { M.DiamondPlate, M.Neon }, particulas = { P("brilho", C(0,230,255), 10, 0) }, extras = {"circuitos","arcos","nucleo"}, acoes = {} })
receita("radiacao", "mutacao", "Mutante Radioativo", "Tumores luminosos e instáveis.",
	{ cores = { C(90,120,40), C(170,255,0) }, materiais = { M.Slate, M.Neon }, escala = 1.4, particulas = { P("fumaca", C(130,255,0), 10, 2) }, extras = {"bolhas","espinhos","chifres","anel"}, acoes = {"pulsar","tremer"} })
receita("plasma", "fogo", "Núcleo Estelar", "Uma estrela acesa dentro do peito.",
	{ cores = { C(255,235,150), C(255,90,200) }, materiais = { M.Neon, M.ForceField }, particulas = { P("fogo", C(255,210,90), 35, 6), P("brilho", C(255,120,220), 20, 2) }, extras = {"nucleo","orbitas","anel","contorno"}, acoes = {"flutuar","pulsar"} })

return Config
