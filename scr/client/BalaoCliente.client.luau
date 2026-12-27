-- LocalScript: desenha os balões de fala com animação
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local pasta = Players.LocalPlayer:WaitForChild("PlayerGui")
local ativos = {}

ReplicatedStorage:WaitForChild("FalarRemote").OnClientEvent:Connect(function(parte, texto, cor, segundos)
	if not parte then return end
	if ativos[parte] then ativos[parte]:Destroy() end

	local gui = Instance.new("BillboardGui")
	gui.Adornee = parte
	gui.Size = UDim2.fromOffset(220, 56)
	gui.StudsOffsetWorldSpace = Vector3.new(0, 2.5, 0)
	gui.MaxDistance = 60
	gui.ResetOnSpawn = false
	gui.Parent = pasta
	ativos[parte] = gui

	local t = Instance.new("TextLabel")
	t.AnchorPoint = Vector2.new(0.5, 0.5)
	t.Position = UDim2.fromScale(0.5, 0.5)
	t.Size = UDim2.new(1, -8, 1, -8)
	t.BackgroundColor3 = cor or Color3.fromRGB(245, 248, 255)
	t.TextColor3 = Color3.fromRGB(20, 22, 30)
	t.Font = Enum.Font.GothamBold
	t.TextSize = 16
	t.TextWrapped = true
	t.Text = texto
	t.Parent = gui
	Instance.new("UICorner", t).CornerRadius = UDim.new(0, 14)
	local escala = Instance.new("UIScale", t)
	escala.Scale = 0
	TweenService:Create(escala, TweenInfo.new(0.25, Enum.EasingStyle.Back), { Scale = 1 }):Play()

	task.delay(segundos, function()
		if not gui.Parent then return end
		local saida = TweenService:Create(escala, TweenInfo.new(0.2), { Scale = 0 })
		saida:Play()
		saida.Completed:Wait()
		gui:Destroy()
		if ativos[parte] == gui then ativos[parte] = nil end
	end)
end)
