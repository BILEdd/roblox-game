-- LocalScript: primeira pessoa com os braços visíveis
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local player = Players.LocalPlayer
player.CameraMode = Enum.CameraMode.LockFirstPerson

RunService:BindToRenderStep("BracosVisiveis", Enum.RenderPriority.Camera.Value + 1, function()
	local personagem = player.Character
	if not personagem then return end
	for _, p in personagem:GetChildren() do
		if p:IsA("BasePart") and (p.Name:find("Arm") or p.Name:find("Hand")) then
			p.LocalTransparencyModifier = 0
		end
	end
end)
