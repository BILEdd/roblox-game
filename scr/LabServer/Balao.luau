-- ModuleScript: balões de fala. Uso: Balao.Falar(parte, "texto", cor, segundos)
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local remoto = Instance.new("RemoteEvent")
remoto.Name = "FalarRemote"
remoto.Parent = ReplicatedStorage

local Balao = {}

-- adicione falas novas aqui
Balao.Falas = {
	dummy = { "Isso faz parte do teste?", "Me sinto... diferente.", "Pode continuar.", "Alguém anotou isso?" },
	rato = { "Squik!", "Cadê o queijo?", "Guabiru na área!" },
	tartaruga = { "BOMBOCLAT" },
	medo = { "Não, a agulha não!", "Por favor, para!", "O que é isso?!", "Eu quero sair daqui!" },
	fuga = { "Fica longe!", "Não chega perto!", "Socorro!" },
	transformado = { "O que fizeram comigo?!", "Minhas mãos...", "AAAAH!", "Me tira daqui!" },
}

function Balao.Falar(parte, texto, cor, segundos)
	if true then return end -- balões desligados
	if parte and parte.Parent then
		remoto:FireAllClients(parte, texto, cor, segundos or 2.5)
	end
end

function Balao.Aleatorio(parte, quem, cor)
	local lista = Balao.Falas[quem]
	Balao.Falar(parte, lista[math.random(#lista)], cor)
end

return Balao
