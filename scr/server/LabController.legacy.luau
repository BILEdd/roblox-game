
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local remote = ReplicatedStorage
	:WaitForChild("Remotes")
	:WaitForChild("LabRemote")

local ObjectSpawner = require(
	ReplicatedStorage.Modules.ObjectSpawner
)

local createdObjects = {}
local lastRequest = {}

local colors = {
	Blue = Color3.fromRGB(0, 170, 255),
	Red = Color3.fromRGB(255, 0, 0),
	Green = Color3.fromRGB(0, 255, 0),
	Yellow = Color3.fromRGB(255, 255, 0)
}

remote.OnServerEvent:Connect(function(player, action, selectedColor)

	local now = os.clock()

	if lastRequest[player] and now - lastRequest[player] < 0.3 then
		return
	end

	lastRequest[player] = now

	if action == "Spawn" then

		if #createdObjects >= 50 then
			return
		end

		local color = colors[selectedColor]

		if not color then
			return
		end

		local position = Vector3.new(
			math.random(-20, 20),
			5,
			math.random(-20, 20)
		)

		local block = ObjectSpawner.CreateBlock(
			"LabBlock",
			Vector3.new(4, 4, 4),
			position,
			color
		)

		table.insert(createdObjects, block)

	elseif action == "Clear" then

		for _, object in ipairs(createdObjects) do
			if object and object.Parent then
				object:Destroy()
			end
		end

		table.clear(createdObjects)

	end
end)

game:GetService("Players").PlayerRemoving:Connect(function(player)
	lastRequest[player] = nil
end)
