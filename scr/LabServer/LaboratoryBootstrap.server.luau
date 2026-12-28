-- LaboratoryBootstrap
-- Garante que exista uma construcao V3 atual no Workspace ao iniciar o servidor.
-- Se o laboratorio ja foi construido e salvo no Studio, nao o recria.
local ServerScriptService = game:GetService("ServerScriptService")
local labServer = ServerScriptService:WaitForChild("LabServer", 15)

if not labServer then
	warn("[LaboratoryBootstrap] ServerScriptService.LabServer nao foi encontrado.")
	return
end

local REVISION = 4
local lab = workspace:FindFirstChild("Laboratory")

local function isCurrentLaboratory(candidate)
	return candidate
		and candidate:IsA("Model")
		and candidate:GetAttribute("ConstrutorOficial") == "LaboratoryBuilderV3"
		and candidate:GetAttribute("BuildRevision") == REVISION
		and candidate:FindFirstChild("Structure")
		and candidate:FindFirstChild("TestRooms")
		and candidate.TestRooms:FindFirstChild("SalasFundo")
end

if isCurrentLaboratory(lab) then
	print("[LaboratoryBootstrap] Laboratorio V3 revision 4 ja existe. Nenhuma reconstrucao necessaria.")
	return
end

local module = labServer:WaitForChild("LaboratoryBuilderV3", 15)
if not module or not module:IsA("ModuleScript") then
	warn("[LaboratoryBootstrap] ModuleScript LaboratoryBuilderV3 nao foi encontrado.")
	return
end

local ok, result = pcall(function()
	return require(module).Build()
end)

if not ok then
	warn("[LaboratoryBootstrap] Falha ao construir laboratorio: " .. tostring(result))
	return
end

print("[LaboratoryBootstrap] Laboratorio V3 revision 4 inicializado.")
