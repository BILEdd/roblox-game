
local ObjectSpawner = {}

function ObjectSpawner.CreateBlock(name, size, position, color)
	local part = Instance.new("Part")

	part.Name = name or "TestBlock"
	part.Size = size or Vector3.new(5, 5, 5)
	part.Position = position or Vector3.new(0, 5, 0)
	part.Anchored = true
	part.Color = color or Color3.fromRGB(0, 170, 255)

	part.Parent = workspace

	return part
end

return ObjectSpawner
