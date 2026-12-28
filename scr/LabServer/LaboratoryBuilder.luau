-- LaboratoryBuilder
-- Compatibilidade com o construtor oficial V3.
-- Mantem o ponto de entrada antigo usado no Roblox Studio.
local BuilderV3 = require(script.Parent:WaitForChild("LaboratoryBuilderV3"))

local Builder = {}

function Builder.Build()
	return BuilderV3.Build()
end

function Builder.GetRevision()
	return 4
end

return Builder
