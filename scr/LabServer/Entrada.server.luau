-- Script de servidor: faz o jogador nascer dentro do laboratório
local Players = game:GetService("Players")
local piso = workspace:WaitForChild("Laboratory"):WaitForChild("Structure"):WaitForChild("Floor"):WaitForChild("Piso")
local origem = piso.Position + Vector3.new(piso.Size.X / 2 - (piso.Size.X > 60 and 19 or 18), 0.2, -95)

local function levar(personagem)
	personagem:WaitForChild("HumanoidRootPart")
	task.wait()
	local posicao = workspace.Laboratory:GetAttribute("Entrada") or origem + Vector3.new(9, 4, 8) -- entrada do corredor
	personagem:PivotTo(CFrame.lookAt(posicao, posicao + Vector3.zAxis))
end

local function ligar(player)
	player.CharacterAdded:Connect(levar)
	if player.Character then task.spawn(levar, player.Character) end
end

Players.PlayerAdded:Connect(ligar)
for _, p in Players:GetPlayers() do ligar(p) end
