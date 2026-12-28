-- LaboratoryBuilder
-- Entry point legado mantido para compatibilidade com chamadas antigas no Studio.
-- O construtor oficial e LaboratoryBuilderV3.
local BuilderV3 = require(script.Parent:WaitForChild("LaboratoryBuilderV3"))

local Builder = {}

function Builder.Build()
	return BuilderV3.Build()
end

function Builder.GetRevision()
	return 4
end

return Builder
