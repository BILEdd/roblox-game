-- ModuleScript: sintetizador 3D de ampolas (substitui a tela de experimentos)
local TweenService = game:GetService("TweenService")
local ServerStorage = game:GetService("ServerStorage")
local Config = require(game:GetService("ReplicatedStorage"):WaitForChild("MutationConfig"))
local Medidas = require(script.Parent.SintMedidas)
local Mente = require(script.Parent.mutacoes.Mente)

local Painel = {}
local V, C, M = Vector3.new, Color3.fromRGB, Enum.Material
local AMBAR, TURQUESA = C(255, 180, 50), C(120, 245, 230)
local COMPORTAMENTOS = { "Parado", "Andar", "Correr", "Acenar", "Dançar", "Zumbi", "Luta", "Desmaio", "Flutuar" }

function Painel.Montar(numero, dados, servico, lab)
	local mesa = dados.mesa
	local origem = V(mesa.Position.X, mesa.Position.Y - 3.3, mesa.Position.Z)

	-- esconde o console antigo
	for _, p in dados.painel:GetDescendants() do
		if p:IsA("BasePart") then
			p.Transparency, p.CanCollide, p.CanQuery = 1, false, false
		elseif p:IsA("SurfaceGui") or p:IsA("Light") or p:IsA("ProximityPrompt") then
			p:Destroy()
		end
	end
	local kitAntigo = lab:FindFirstChild("Kit")
	if kitAntigo then
		for _, p in kitAntigo:GetChildren() do
			if p.Name:match("^Console_") and math.abs(p.Position.Z - origem.Z) < 9 then p:Destroy() end
		end
	end

	local modelo = Instance.new("Model")
	modelo.Name, modelo.Parent = "Sintetizador", dados.painel
	local assets = ServerStorage:FindFirstChild("LabAssets")
	local kit = assets and assets:FindFirstChild("SintKit")

	-- usa a malha do Blender; sem o SintKit importado, usa um bloco do mesmo tamanho
	local function parte(nome, base, cor, material, transp)
		local tam, centro = table.unpack(Medidas[nome])
		local malha = kit and kit:FindFirstChild(nome, true)
		local p = malha and malha:Clone() or Instance.new("Part")
		p:ClearAllChildren()
		if malha then p.TextureID = "" end
		p.Name, p.Size, p.Color, p.Material, p.Transparency = nome, tam, cor, material, transp or 0
		p.CFrame = CFrame.new(origem + base + centro)
		p.Anchored, p.CanCollide, p.CanQuery = true, nome == "Sint_Base" or nome == "Sint_Metal", false
		if p.CanCollide then p.CanQuery = true end
		p.Parent = modelo
		return p
	end

	-- área invisível clicável com o nome que aparece ao apontar
	local function alvo(nome, pos, tam, aoClicar)
		local p = Instance.new("Part")
		p.Name, p.Size, p.Position, p.Transparency = "Alvo", tam, origem + pos, 1
		p.Anchored, p.CanCollide = true, false
		p:SetAttribute("Rotulo", nome)
		local clique = Instance.new("ClickDetector")
		clique.MaxActivationDistance, clique.Parent = 12, p
		clique.MouseClick:Connect(aoClicar)
		p.Parent = modelo
		return p
	end

	parte("Sint_Base", V(0, 0, 0), C(30, 36, 42), M.Metal)
	parte("Sint_Metal", V(0, 0, 0), C(92, 102, 110), M.Metal)
	parte("Sint_Luz", V(0, 0, 0), TURQUESA, M.Neon)

	local reator = V(-0.4, 2.85, 4.2)
	parte("Reator_Metal", reator, C(60, 68, 76), M.DiamondPlate)
	parte("Reator_Vidro", reator, C(190, 235, 240), M.Glass, 0.75)
	local mistura = Instance.new("Part")
	mistura.Name, mistura.Shape, mistura.Material = "Mistura", Enum.PartType.Cylinder, M.Neon
	mistura.Anchored, mistura.CanCollide, mistura.CanQuery, mistura.Transparency = true, false, false, 1
	mistura.Parent = modelo

	local function avisar(texto)
		local antigo = modelo:FindFirstChild("Aviso", true)
		if antigo then antigo:Destroy() end
		local g = Instance.new("BillboardGui")
		g.Name, g.Size, g.StudsOffsetWorldSpace = "Aviso", UDim2.fromScale(6, 0.8), V(0, 2.2, 0)
		local t = Instance.new("TextLabel")
		t.Size, t.BackgroundTransparency, t.Text = UDim2.fromScale(1, 1), 1, texto
		t.TextColor3, t.TextStrokeTransparency, t.TextScaled, t.Font = TURQUESA, 0.3, true, Enum.Font.GothamBold
		t.Parent, g.Parent = g, modelo.Reator_Vidro
		game:GetService("Debris"):AddItem(g, 2.5)
	end

	-- iluminação da bancada: foco de cima e preenchimento na frente
	local function foco(pos, brilho)
		local p = Instance.new("Part")
		p.Name, p.Size, p.Position, p.Transparency = "Foco", V(0.4, 0.4, 0.4), origem + pos, 1
		p.Anchored, p.CanCollide, p.CanQuery = true, false, false
		local l = Instance.new("SpotLight")
		l.Face, l.Angle, l.Range, l.Brightness = Enum.NormalId.Bottom, 110, 16, brilho
		l.Color, l.Parent = C(255, 244, 225), p
		p.Parent = modelo
	end
	for _, z in { -4, 0, 4 } do foco(V(1.8, 9, z), 2.2) end
	if numero == 1 then -- bancada de operações do outro lado do salão
		local tampo = lab:FindFirstChild("Mobilia") and lab.Mobilia:FindFirstChild("Tampo")
		if tampo then
			for _, z in { -6, 0, 6 } do
				foco(tampo.Position - V(2.5, 0, 0) + V(0, 7, z) - origem, 2)
			end
		end
	end

	local selecao, ampolas = {}, {}

	local function atualizar()
		local r, g, b = 0, 0, 0
		for _, id in selecao do
			local cor = Config.PorId[id].cor or AMBAR
			r, g, b = r + cor.R, g + cor.G, b + cor.B
		end
		local n = #selecao
		local altura = math.max(0.05, 1.7 * n / Config.MaxSelecao)
		if n > 0 then mistura.Color = Color3.new(r / n, g / n, b / n) end
		mistura.Transparency = n > 0 and 0.15 or 1
		mistura.Size = V(altura, 0.85, 0.85)
		mistura.CFrame = CFrame.new(origem + reator + V(0, 0.32 + altura / 2, 0)) * CFrame.Angles(0, 0, math.rad(90))
		for id, a in ampolas do
			local sobe = table.find(selecao, id) and 0.45 or 0
			for _, item in a do
				TweenService:Create(item.parte, TweenInfo.new(0.2, Enum.EasingStyle.Back), { CFrame = item.base + V(0, sobe, 0) }):Play()
			end
		end
	end

	for i, m in Config.Lista do
		local frente = i <= 12
		local coluna = (i - 1) % 12
		local pos = V(frente and 0.65 or -0.55, frente and 2.85 or 3.55, -5.4 + coluna * 0.74 + (frente and 0 or 0.37))
		local lista = {
			parte("Ampola_Metal", pos, C(55, 62, 70), M.Metal),
			parte("Ampola_Vidro", pos, C(210, 240, 245), M.Glass, 0.7),
			parte("Ampola_Liquido", pos, m.cor or AMBAR, M.Neon),
		}
		ampolas[m.id] = {}
		for _, p in lista do table.insert(ampolas[m.id], { parte = p, base = p.CFrame }) end
		alvo(m.nome, pos + V(0, 0.65, 0), V(0.62, 1.4, 0.62), function()
			local j = table.find(selecao, m.id)
			if j then
				table.remove(selecao, j)
			elseif #selecao < Config.MaxSelecao then
				table.insert(selecao, m.id)
			else
				avisar("Máximo de " .. Config.MaxSelecao)
			end
			atualizar()
		end)
	end

	local function executar(funcao, ...)
		if dados.ocupada then avisar("Aguarde") return false end
		dados.ocupada = true
		local ok, sucesso, resposta = pcall(funcao, dados, ...)
		dados.ocupada = false
		if not ok then warn("[PainelFisico] " .. tostring(sucesso)) end
		if not ok or not sucesso then avisar(ok and resposta or "Falha") return false end
		return true
	end

	local function botao(nome, pos, cor, acao)
		parte("Botao_Metal", pos, C(30, 36, 42), M.Metal)
		local topo = parte("Botao_Topo", pos, cor, M.Neon)
		local base = topo.CFrame
		alvo(nome, pos + V(0, 0.3, 0), V(1.2, 0.8, 1.2), function(player)
			topo.CFrame = base - V(0, 0.14, 0)
			task.delay(0.15, function() topo.CFrame = base end)
			acao(player)
		end)
	end

	botao("SINTETIZAR", V(0.6, 2.85, 5.4), AMBAR, function(player)
		if executar(servico.Encher, table.clone(selecao), player) then
			table.clear(selecao)
			atualizar()
			avisar("Injetor pronto")
		end
	end)
	botao("PURGAR COBAIA", V(0.75, 2.85, 3.9), C(230, 60, 60), function()
		table.clear(selecao)
		atualizar()
		if executar(servico.Limpar) then lab:SetAttribute("Estado" .. numero, dados.estado.texto) end
	end)
	botao("INTERFONE", V(-0.8, 2.85, 3.5), C(90, 150, 255), function()
		local mutado = #dados.estado.ids > 0
		local falas = mutado
			and { "Desliga essa voz.", "Eu lembro de você. Você apertou o botão.", "Chega mais perto do vidro..." }
			or { "Alô? Tem alguém aí?", "Meu nome é Elias. Não é cobaia.", "Que dia é hoje?", "Você pode me tirar daqui?" }
		Mente.Falar(dados, falas[math.random(#falas)])
	end)
	botao("SEDAR", V(-0.8, 2.85, 4.5), C(170, 110, 255), function()
		if dados.ocupada then avisar("Aguarde") return end
		dados.sedadoAte = os.clock() + 12
		dados.mania, dados.destino, dados.maniaAte = nil, nil, 0
		Mente.Falar(dados, "Não... de novo esse gás...")
		dados.dummy:SetAttribute("PoseInicio", workspace:GetServerTimeNow())
		dados.dummy:SetAttribute("Pose", "Dormir")
		avisar("Sedativo liberado")
	end)

	-- monitor cardíaco físico: acelera conforme o estado da cobaia
	local tela = Instance.new("Part")
	tela.Name, tela.Size, tela.Position = "Monitor", V(0.15, 1.3, 3.4), origem + V(-1.25, 4.6, 4.3)
	tela.Color, tela.Material, tela.Anchored, tela.CanCollide, tela.CanQuery = C(8, 16, 18), M.Glass, true, false, false
	tela.Parent = modelo
	local barras = {}
	for i = 1, 24 do
		local b = tela:Clone()
		b.Name, b.Size, b.Material, b.Color = "Batida", V(0.04, 0.05, 0.11), M.Neon, TURQUESA
		b.Position = tela.Position + V(0.1, 0, -1.6 + (i - 1) * 0.139)
		b.Parent = modelo
		barras[i] = b
	end
	task.spawn(function()
		local historico, fase = table.create(24, 0), 0
		while modelo.Parent do
			local sedado = os.clock() < (dados.sedadoAte or 0)
			local agitado = dados.ocupada or #dados.estado.ids > 0
			fase += sedado and 0.08 or agitado and 0.34 or 0.16
			local pico = 0
			if fase >= 1 then fase, pico = 0, 1 end
			table.remove(historico, 1)
			table.insert(historico, pico)
			for i, b in barras do
				b.Color = dados.ocupada and C(255, 70, 60) or agitado and AMBAR or TURQUESA
				b.Size = V(0.04, 0.05 + historico[i] * 0.9, 0.11)
			end
			task.wait(0.1)
		end
	end)

	local indice = 1
	botao("COMPORTAMENTO", V(-0.8, 2.85, 5.5), TURQUESA, function()
		indice = indice % #COMPORTAMENTOS + 1
		if executar(servico.Animar, COMPORTAMENTOS[indice]) then avisar(COMPORTAMENTOS[indice]) end
	end)
end

return Painel
