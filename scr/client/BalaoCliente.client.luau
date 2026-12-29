-- LocalScript: fala da cobaia, escrita letra por letra
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ativos = {}

ReplicatedStorage:WaitForChild("FalarRemote").OnClientEvent:Connect(function(parte, texto, _, segundos)
	if not parte then return end
	if ativos[parte] then ativos[parte]:Destroy() end
	local gui = Instance.new("BillboardGui")
	gui.Size, gui.StudsOffsetWorldSpace, gui.MaxDistance = UDim2.fromScale(9, 1.4), Vector3.new(0, 2.6, 0), 70
	local t = Instance.new("TextLabel")
	t.Size, t.BackgroundTransparency = UDim2.fromScale(1, 1), 1
	t.Font, t.TextScaled, t.Text = Enum.Font.GothamMedium, true, texto
	t.TextColor3, t.TextStrokeTransparency = Color3.fromRGB(240, 244, 244), 0.2
	t.MaxVisibleGraphemes, t.Parent = 0, gui
	gui.Parent, ativos[parte] = parte, gui
	for i = 1, utf8.len(texto) do
		if not gui.Parent then return end
		t.MaxVisibleGraphemes = i
		task.wait(0.035)
	end
	task.wait(segundos or 3)
	gui:Destroy()
end)
