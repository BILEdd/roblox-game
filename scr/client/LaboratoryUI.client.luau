-- LocalScript: sem janela na tela; só mostra o nome do que você está apontando
local function preparar(obj)
	if not obj:IsA("ClickDetector") then return end
	local parte = obj.Parent
	local rotulo
	obj.MouseHoverEnter:Connect(function()
		if rotulo then rotulo:Destroy() end
		rotulo = Instance.new("BillboardGui")
		rotulo.Size, rotulo.AlwaysOnTop = UDim2.fromScale(3.5, 0.45), true
		rotulo.StudsOffsetWorldSpace = Vector3.new(0, 1.2, 0)
		local t = Instance.new("TextLabel")
		t.Size, t.BackgroundTransparency = UDim2.fromScale(1, 1), 1
		t.Text = parte:GetAttribute("Rotulo") or ""
		t.TextColor3, t.TextStrokeTransparency = Color3.new(1, 1, 1), 0.3
		t.TextScaled, t.Font, t.Parent = true, Enum.Font.GothamBold, rotulo
		rotulo.Parent = parte
	end)
	obj.MouseHoverLeave:Connect(function()
		if rotulo then rotulo:Destroy() rotulo = nil end
	end)
end
workspace.DescendantAdded:Connect(preparar)
for _, d in workspace:GetDescendants() do preparar(d) end
