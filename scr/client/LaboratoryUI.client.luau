-- LocalScript: interface do painel de experimentos
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Config = require(ReplicatedStorage:WaitForChild("MutationConfig"))
local abrir = ReplicatedStorage:WaitForChild("ExperimentoAbrir")
local pedido = ReplicatedStorage:WaitForChild("ExperimentoPedido")

local FUNDO, CARD = Color3.fromRGB(18, 22, 30), Color3.fromRGB(32, 39, 52)
local AZUL, BRANCO = Color3.fromRGB(40, 140, 255), Color3.fromRGB(235, 240, 250)

local function novo(classe, pai, props)
	local o = Instance.new(classe)
	for k, v in props do o[k] = v end
	o.Parent = pai
	return o
end
local function canto(o) novo("UICorner", o, { CornerRadius = UDim.new(0, 0) }) return o end
local function texto(pai, x, y, w, h, t, tam)
	return novo("TextLabel", pai, { Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h),
		BackgroundTransparency = 1, Text = t, TextColor3 = BRANCO, TextSize = tam or 14, TextWrapped = true,
		Font = Enum.Font.Arcade, TextXAlignment = Enum.TextXAlignment.Left })
end
local function botao(pai, x, y, w, h, t, cor)
	return canto(novo("TextButton", pai, { Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h),
		Text = t, BackgroundColor3 = cor, TextColor3 = BRANCO, TextSize = 14, Font = Enum.Font.Arcade }))
end

local gui = novo("ScreenGui", Players.LocalPlayer:WaitForChild("PlayerGui"),
	{ Name = "ExperimentoUI", ResetOnSpawn = false, Enabled = false, DisplayOrder = 5 })
local janela = canto(novo("Frame", gui, { AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(700, 532), BackgroundColor3 = FUNDO }))
novo("UIStroke", janela, { Color = AZUL, Thickness = 2 })
local escala = novo("UIScale", janela, {})

local titulo = texto(janela, 16, 8, 600, 32, "", 20)
local fechar = botao(janela, 656, 8, 32, 32, "X", CARD)
local grade = novo("ScrollingFrame", janela, { Position = UDim2.fromOffset(16, 48), Size = UDim2.fromOffset(430, 376),
	BackgroundTransparency = 1, BorderSizePixel = 0, CanvasSize = UDim2.new(),
	AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 5 })
novo("UIGridLayout", grade, { CellSize = UDim2.fromOffset(100, 86), CellPadding = UDim2.fromOffset(6, 6),
	SortOrder = Enum.SortOrder.LayoutOrder })

local descricao = texto(janela, 462, 48, 222, 80, "Toque em uma modificação.")
local lista = texto(janela, 462, 134, 222, 90, "")
local estado = texto(janela, 462, 232, 222, 88, "")
estado.TextColor3 = Color3.fromRGB(120, 220, 255)
local aplicar = botao(janela, 462, 328, 222, 44, "ENCHER SERINGA 💉", AZUL)
local remover = botao(janela, 462, 380, 222, 44, "REMOVER MODIFICAÇÕES", Color3.fromRGB(180, 55, 60))

fechar.Modal = true -- libera o mouse em primeira pessoa

local selecao, cards, salaAtual, ocupado = {}, {}, nil, false

local function atualizar()
	local nomes = {}
	for _, id in selecao do table.insert(nomes, "• " .. Config.PorId[id].nome) end
	lista.Text = "SELECIONADAS (" .. #selecao .. "/" .. Config.MaxSelecao .. ")\n" .. table.concat(nomes, "\n")
	for id, card in cards do
		local marcado = table.find(selecao, id) ~= nil
		card.borda.Enabled = marcado
		TweenService:Create(card.botao, TweenInfo.new(0.15),
			{ BackgroundColor3 = marcado and Color3.fromRGB(35, 75, 130) or CARD }):Play()
	end
end

for ordem, m in Config.Lista do
	local b = botao(grade, 0, 0, 100, 86, m.icone .. "\n" .. m.nome, CARD)
	b.LayoutOrder, b.TextSize, b.TextWrapped = ordem, 13, true
	local borda = novo("UIStroke", b, { Color = m.cor or AZUL, Thickness = 3, Enabled = false,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
	cards[m.id] = { botao = b, borda = borda }
	b.MouseEnter:Connect(function() descricao.Text = m.nome .. "\n" .. m.descricao end)
	b.Activated:Connect(function()
		descricao.Text = m.nome .. "\n" .. m.descricao
		local i = table.find(selecao, m.id)
		if i then
			table.remove(selecao, i)
		elseif #selecao < Config.MaxSelecao then
			table.insert(selecao, m.id)
		else
			estado.Text = "Máximo de " .. Config.MaxSelecao .. " modificações"
		end
		atualizar()
	end)
end

local function mostrar(e)
	estado.Text = "ESTADO\n" .. e.texto .. (e.detalhe and ("\n" .. e.detalhe) or "")
end

local function enviar(acao, dado)
	if ocupado then return end
	ocupado = true
	estado.Text = "Processando experimento..."
	local ok, sucesso, resposta = pcall(pedido.InvokeServer, pedido, salaAtual, acao, dado or selecao)
	ocupado = false
	if ok and sucesso then
		if acao == "Limpar" then table.clear(selecao) atualizar() end
		if acao == "Encher" then
			estado.Text = "Seringa pronta! Entre na câmara e injete a cobaia."
			task.delay(1.2, function() gui.Enabled = false end)
		else
			mostrar(resposta)
		end
	else
		estado.Text = ok and resposta or "Falha de comunicação"
	end
end

for i, nome in { "Parado", "Andar", "Correr", "Pular", "Cair", "Acenar", "Apontar", "Dançar" } do
	local b = botao(janela, 16 + (i - 1) * 84, 434, 80, 40, nome, CARD)
	b.Activated:Connect(function() enviar("Animar", nome) end)
end

for i, nome in { "Zumbi", "Robô", "Vitória", "Polichinelo", "Luta", "Desmaio", "Flutuar", "Rugido" } do
	local b = botao(janela, 16 + (i - 1) * 84, 480, 80, 40, nome, Color3.fromRGB(55, 45, 90))
	b.TextSize = 12
	b.Activated:Connect(function() enviar("Animar", nome) end)
end

aplicar.Activated:Connect(function() enviar("Encher") end)
remover.Activated:Connect(function() enviar("Limpar") end)
fechar.Activated:Connect(function() gui.Enabled = false end)

abrir.OnClientEvent:Connect(function(sala, nome, e)
	salaAtual = sala
	selecao = table.clone(e.ids)
	titulo.Text = "🧬 CONSOLE DE EXPERIMENTOS | " .. nome
	mostrar(e)
	atualizar()
	local tela = workspace.CurrentCamera.ViewportSize
	local alvo = math.min(1, (tela.X - 20) / 700, (tela.Y - 80) / 532)
	gui.Enabled = true
	escala.Scale = alvo * 0.85
	TweenService:Create(escala, TweenInfo.new(0.25, Enum.EasingStyle.Back), { Scale = alvo }):Play()
end)