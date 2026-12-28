-- LocalScript: flexiona as pernas e abaixa a câmera ao cair no chão
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local player = Players.LocalPlayer

local function ligar(personagem)
	local humanoide = personagem:WaitForChild("Humanoid")
	local inicio = -1
	humanoide.StateChanged:Connect(function(_, novo)
		if novo == Enum.HumanoidStateType.Landed then inicio = os.clock() end
	end)
	local conexao
	conexao = RunService.Stepped:Connect(function()
		if not personagem.Parent then conexao:Disconnect() return end
		local k = (os.clock() - inicio) / 0.35
		local f = k < 1 and math.sin(k * math.pi) or 0
		humanoide.CameraOffset = Vector3.new(0, -0.6 * f, 0)
		if f == 0 then return end
		for _, m in personagem:GetDescendants() do
			if m:IsA("Motor6D") or m:IsA("AnimationConstraint") then
				local n = m.Name
				local angulo = n:find("Knee") and -50 or n:find("Hip") and 30 or n == "Waist" and -12
				if angulo then m.Transform *= CFrame.Angles(math.rad(angulo * f), 0, 0) end
			end
		end
	end)
end

player.CharacterAdded:Connect(ligar)
if player.Character then ligar(player.Character) end
