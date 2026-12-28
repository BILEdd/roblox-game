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
}

function Balao.Falar(parte, texto, cor, segundos)
	if parte and parte.Parent then
		remoto:FireAllClients(parte, texto, cor, segundos or 2.5)
	end
end

function Balao.Aleatorio(parte, quem, cor)
	local lista = Balao.Falas[quem]
	Balao.Falar(parte, lista[math.random(#lista)], cor)
end

return Balao
