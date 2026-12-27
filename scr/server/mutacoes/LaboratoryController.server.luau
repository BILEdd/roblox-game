-- Script de servidor: liga os painéis existentes às salas e valida os pedidos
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

local function registrar(lab)
	local testes = lab:FindFirstChild("TestRooms")
	if not testes then return end
	local fundos = testes:FindFirstChild("SalasFundo")

	for i = 1, 20 do
		local sala = testes:FindFirstChild("TestRoom" .. i)
		if not sala then continue end
		local painel = sala:FindFirstChild("PainelExterno") or sala:FindFirstChild("PainelSorria")
		local mesa = painel and painel:FindFirstChild("Mesa")
		if not mesa then
			warn("Sala " .. i .. " sem painel: rode o LabAcabamentoV2")
			continue
		end
		local area = fundos and fundos:FindFirstChild("Sala0" .. i) or sala
		local ok, dados = pcall(Servico.NovaSala, area, "Cobaia 0" .. i)
		if not ok then
			warn("Sala " .. i .. ": " .. tostring(dados))
			continue
		end
		dados.mesa = mesa
		salas[sala] = dados

		local prompt = Instance.new("ProximityPrompt")
		prompt.Name = "PromptExperimento"
		prompt.ActionText, prompt.ObjectText = "Abrir painel", "Experimentos " .. i
		prompt.MaxActivationDistance, prompt.RequiresLineOfSight = 9, false
		prompt.Parent = mesa
		prompt.Triggered:Connect(function(player)
			abrir:FireClient(player, sala, dados.nome, dados.estado)
		end)
	end
end

pedido.OnServerInvoke = function(player, sala, acao, ids)
	local dados = typeof(sala) == "Instance" and salas[sala]
	local raiz = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if not dados or not raiz or (raiz.Position - dados.mesa.Position).Magnitude > 16 then
		return false, "Aproxime-se do painel"
	end
	if dados.ocupada or os.clock() - (ultimo[player] or 0) < 1 then
		return false, "Aguarde o experimento terminar"
	end
	if acao ~= "Aplicar" and acao ~= "Limpar" then return false, "Ação inválida" end

	ultimo[player], dados.ocupada = os.clock(), true
	local ok, sucesso, mensagem = pcall(Servico[acao], dados, ids)
	dados.ocupada = false
	if not ok then
		warn(sucesso)
		return false, "Falha no experimento (veja a Saída)"
	end
	if not sucesso then return false, mensagem end
	return true, dados.estado
end

Players.PlayerRemoving:Connect(function(p) ultimo[p] = nil end)

for _, filho in workspace:GetChildren() do
	if filho:IsA("Model") and filho:FindFirstChild("TestRooms") then
		registrar(filho)
	end
end