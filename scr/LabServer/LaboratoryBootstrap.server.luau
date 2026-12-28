-- LaboratoryBootstrap
-- Inicializa o laboratorio V3 somente quando a revisao correta ainda nao existe.
local ServerScriptService = game:GetService("ServerScriptService")
local labServer = ServerScriptService:WaitForChild("LabServer", 15)

if not labServer then
	warn("[LaboratoryBootstrap] ServerScriptService.LabServer nao foi encontrado.")
	return
end

local REVISION = 4
local lab = workspace:FindFirstChild("Laboratory")

local function isCurrentLaboratory(candidate)
	if not candidate or not candidate:IsA("Model") then
		return false
	end

	local testRooms = candidate:FindFirstChild("TestRooms")
	return candidate:GetAttribute("ConstrutorOficial") == "LaboratoryBuilderV3"
		and candidate:GetAttribute("BuildRevision") == REVISION
		and candidate:FindFirstChild("Structure") ~= nil
		and testRooms ~= nil
		and testRooms:FindFirstChild("SalasFundo") ~= nil
end

if isCurrentLaboratory(lab) then
	print("[LaboratoryBootstrap] Laboratorio V3 revision 4 ja existe.")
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
