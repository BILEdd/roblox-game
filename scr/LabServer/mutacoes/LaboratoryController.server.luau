-- Controlador oficial do laboratório: painéis, remotos e cobaias.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Reutiliza os remotos existentes para cliente e servidor nunca ficarem
-- conectados a objetos diferentes com o mesmo nome.
local function obterRemoto(classe, nome)
	local escolhido
	for _, objeto in ipairs(ReplicatedStorage:GetChildren()) do
		if objeto.Name == nome then
			if not escolhido and objeto.ClassName == classe then
				escolhido = objeto
			else
				objeto:Destroy()
			end
		end
	end

	if not escolhido then
		escolhido = Instance.new(classe)
		escolhido.Name = nome
		escolhido.Parent = ReplicatedStorage
	end
	return escolhido
end

local abrir = obterRemoto("RemoteEvent", "ExperimentoAbrir")
local pedido = obterRemoto("RemoteFunction", "ExperimentoPedido")

local okRequire, Servico = pcall(function()
	return require(script.Parent:WaitForChild("MutationService", 15))
end)
if not okRequire then
	warn("[LaboratoryController] MutationService não iniciou: " .. tostring(Servico))
	return
end

local lab = workspace:WaitForChild("Laboratory", 30)
if not lab then
	warn("[LaboratoryController] Workspace.Laboratory não existe. Execute LaboratoryBuilderV3.Build() no Studio.")
	return
end

local testes = lab:WaitForChild("TestRooms", 15)
local fundos = testes and testes:WaitForChild("SalasFundo", 15)
if not testes or not fundos then
	warn("[LaboratoryController] Estrutura TestRooms/SalasFundo ausente.")
	return
end

local salas, ultimo = {}, {}

pedido.OnServerInvoke = function(player, numero, acao, entrada)
	local dados = type(numero) == "number" and salas[numero] or nil
	local personagem = player.Character
	local raiz = personagem and personagem:FindFirstChild("HumanoidRootPart")

	if not dados or not raiz or not dados.mesa or not dados.mesa:IsDescendantOf(workspace) then
		return false, "Painel indisponível"
	end
	if (raiz.Position - dados.mesa.Position).Magnitude > 22 then
		return false, "Aproxime-se do painel"
	end
	if dados.ocupada or os.clock() - (ultimo[player] or 0) < 0.3 then
		return false, "Aguarde um instante"
	end

	-- o painel só enche a seringa: quem aplica é a injeção na cobaia
	local permitidas = { Encher = true, Limpar = true, Animar = true }
	local funcao = type(acao) == "string" and permitidas[acao] and Servico[acao] or nil
	if type(funcao) ~= "function" then
		return false, "Ação inválida"
	end
	if acao == "Animar" then
		if type(entrada) ~= "string" then return false, "Animação inválida" end
	elseif type(entrada) ~= "table" then
		return false, "Seleção inválida"
	end

	ultimo[player] = os.clock()
	dados.ocupada = true

	local ok, sucesso, resposta = pcall(funcao, dados, entrada, player)
	dados.ocupada = false

	if not ok then
		warn("[LaboratoryController] Falha na sala " .. tostring(numero) .. ": " .. tostring(sucesso))
		return false, "Falha no experimento. Confira a Output."
	end
	if not sucesso then
		return false, resposta or "Não foi possível concluir o experimento"
	end

	if acao ~= "Encher" then lab:SetAttribute("Estado" .. numero, dados.estado.texto) end
	return true, dados.estado
end

Players.PlayerRemoving:Connect(function(player)
	ultimo[player] = nil
end)

for i = 1, 3 do
	local numero = i
	local salaTeste = testes:FindFirstChild("TestRoom" .. numero)
	local painel = salaTeste and salaTeste:FindFirstChild("PainelExterno")
	local mesa = painel and painel:FindFirstChild("Mesa")
	local area = fundos:FindFirstChild("Sala0" .. numero)

	if not painel or not mesa or not mesa:IsA("BasePart") or not area then
		warn("[LaboratoryController] Sala 0" .. numero .. ": falta PainelExterno/Mesa ou Sala0" .. numero)
		continue
	end

	-- Mantém o gabinete e a mesa alinhados na frente do vidro.
	local vidro = area:FindFirstChild("Vidro")
	local gabinete = painel:FindFirstChild("Gabinete")
	if lab:GetAttribute("Versao") == 2 and vidro and gabinete and gabinete:IsA("BasePart") then
		local destino = Vector3.new(vidro.Position.X + 1.7, gabinete.Position.Y, vidro.Position.Z)
		local deslocamento = destino - gabinete.Position
		if deslocamento.Magnitude > 0.05 then
			painel:PivotTo(painel:GetPivot() + Vector3.new(deslocamento.X, 0, deslocamento.Z))
		end
	end

	local ok, dados = pcall(Servico.NovaSala, area, "Cobaia 0" .. numero)
	if not ok then
		warn("[LaboratoryController] Não foi possível criar a cobaia da sala 0" .. numero .. ": " .. tostring(dados))
		continue
	end

	dados.mesa = mesa
	dados.painel = painel
	salas[numero] = dados
	require(script.Parent:WaitForChild("Vida")).Iniciar(numero, dados, Servico, lab)

	-- Reutiliza o prompt criado pelo construtor e elimina qualquer duplicata.
	local prompt = mesa:FindFirstChild("ExperimentoPrompt")
	if prompt and not prompt:IsA("ProximityPrompt") then
		prompt:Destroy()
		prompt = nil
	end
	if not prompt then
		prompt = Instance.new("ProximityPrompt")
		prompt.Name = "ExperimentoPrompt"
		prompt.Parent = mesa
	end
	for _, filho in ipairs(mesa:GetChildren()) do
		if filho:IsA("ProximityPrompt") and filho ~= prompt then
			filho:Destroy()
		end
	end

	prompt.ActionText = "Abrir painel"
	prompt.ObjectText = "Experimentos 0" .. numero
	prompt.KeyboardKeyCode = Enum.KeyCode.E
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = 12
	prompt.RequiresLineOfSight = false
	prompt.Enabled = true

	prompt.Triggered:Connect(function(player)
		abrir:FireClient(player, numero, dados.nome, dados.estado)
		print("[LaboratoryController] Painel 0" .. numero .. " aberto por " .. player.Name)
	end)

	print("[LaboratoryController] Sala 0" .. numero .. " pronta | Dummy: " .. dados.dummy.Name .. " | Painel: OK")
end

print("[LaboratoryController] Inicialização concluída. Salas funcionais: " .. tostring(#salas))
