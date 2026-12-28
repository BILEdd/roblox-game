-- ModuleScript: balança as patas de um modelo 3D (peças com "leg", "paw", "foot", "perna" ou "pata" no nome)
return function(model)
	local patas = {}
	local pivo = model:GetPivot()
	for _, p in model:GetDescendants() do
		local n = string.lower(p.Name)
		if p:IsA("BasePart") and (n:find("leg") or n:find("paw") or n:find("foot") or n:find("perna") or n:find("pata")) then
			table.insert(patas, { p = p, rel = pivo:ToObjectSpace(p.CFrame), fase = #patas % 2 * math.pi })
		end
	end
	return function(t)
		local atual = model:GetPivot()
		for _, pata in patas do
			local s = math.sin(t * 9 + pata.fase)
			pata.p.CFrame = atual * CFrame.new(0, math.max(0, s) * 0.15, s * 0.2) * pata.rel
		end
	end
end
