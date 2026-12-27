local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Servico = require(script.Parent.MutationService)

local function remoto(classe, nome)
	local r = Instance.new(classe)
	r.Name, r.Parent = nome, ReplicatedStorage
	return r
end
local abrir = remoto("RemoteEvent", "ExperimentoAbrir")
local pedido = remoto("RemoteFunction", "ExperimentoPedido")

local salas, ultimo = {}, {}

pedido.OnServerInvoke = function(player, numero, acao, ids)
	local dados = salas[numero]
	local raiz = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if not dados or not raiz or (raiz.Position - dados.mesa.Position).Magnitude > 16 then
		return false, "Aproxime-se do painel"
	end
	if dados.ocupada or os.clock() - (ultimo[player] or 0) < 0.3 then
		return false, "Aguarde um instante"
	end
	if acao ~= "Aplicar" and acao ~= "Limpar" and acao ~= "Animar" then return false, "Ação inválida" end

	ultimo[player], dados.ocupada = os.clock(), true
	local ok, sucesso, mensagem = pcall(Servico[acao], dados, ids)
	dados.ocupada = false
	if not ok then
		warn(sucesso)
		return false, "Falha no experimento (veja a Output)"
	end
	if not sucesso then return false, mensagem end
	return true, dados.estado
end

Players.PlayerRemoving:Connect(function(p) ultimo[p] = nil end)

local testes = workspace:WaitForChild("Laboratory"):WaitForChild("TestRooms")
local fundos = testes:WaitForChild("SalasFundo")

for i = 1, 3 do
	local sala = testes:FindFirstChild("TestRoom" .. i)
	local painel = sala and sala:FindFirstChild("PainelExterno")
	local mesa = painel and painel:FindFirstChild("Mesa")
	local area = fundos:FindFirstChild("Sala0" .. i)
	if not mesa or not area then
		warn("Sala " .. i .. ": falta o painel ou a sala do fundo")
		continue
	end

	-- leva o painel para a frente da janela da cobaia
	local vidro, gabinete = area:FindFirstChild("Vidro"), painel:FindFirstChild("Gabinete")
	if vidro and gabinete then
		painel:PivotTo(painel:GetPivot() + Vector3.new(
			vidro.Position.X + 1.7 - gabinete.Position.X, 0,
			vidro.Position.Z - gabinete.Position.Z))
	end

	local ok, dados = pcall(Servico.NovaSala, area, "Cobaia 0" .. i)
	if not ok then
		warn("Sala " .. i .. ": " .. tostring(dados))
		continue
	end
	dados.mesa = mesa
	salas[i] = dados

	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText, prompt.ObjectText = "Abrir painel", "Experimentos " .. i
	prompt.MaxActivationDistance, prompt.RequiresLineOfSight = 9, false
	prompt.Parent = mesa
	prompt.Triggered:Connect(function(player)
		print("Abrindo painel da sala " .. i)
		abrir:FireClient(player, i, dados.nome, dados.estado)
	end)
	print("Painel da sala " .. i .. " pronto")
end