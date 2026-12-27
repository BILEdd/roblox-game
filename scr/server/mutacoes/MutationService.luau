-- ModuleScript: estado de cada sala (Dummy, aplicar e limpar)
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage:WaitForChild("MutationConfig"))
local Combinacao = require(script.Parent.CombinationService)
local Efeitos = require(script.Parent.MutationEffects)
local Aranha = require(script.Parent.AranhaService)

local MutationService = {}

local function dentro(area, ponto)
	local cf, tam = area:GetBoundingBox()
	local l = cf:PointToObjectSpace(ponto)
	return math.abs(l.X) <= tam.X / 2 and math.abs(l.Y) <= tam.Y / 2 and math.abs(l.Z) <= tam.Z / 2
end

local function procurarDummy(area)
	for _, d in workspace:GetDescendants() do
		if d:IsA("Humanoid") then
			local m = d.Parent
			if m:IsA("Model") and m:FindFirstChild("HumanoidRootPart")
				and not Players:GetPlayerFromCharacter(m) and dentro(area, m:GetPivot().Position) then
				return m
			end
		end
	end
	return nil
end

-- area: modelo da sala de contenção
function MutationService.NovaSala(area, nome)
	local plataforma = area:FindFirstChild("Plataforma")
	local centro = plataforma and plataforma.Position + Vector3.new(3, plataforma.Size.Y / 2, 0)
	if not centro then
		local cf, tam = area:GetBoundingBox()
		centro = cf.Position - Vector3.new(0, tam.Y / 2 - 0.5, 0)
	end

	local dummy = procurarDummy(area)
	if not dummy then
		dummy = Players:CreateHumanoidModelFromDescription(
			Instance.new("HumanoidDescription"), Enum.HumanoidRigType.R15)
		dummy.Name = "Dummy"
		dummy.Parent = area
		Efeitos.Apoiar(dummy, CFrame.lookAt(centro, centro + Vector3.xAxis))
	end

	dummy.Archivable = true
	dummy.HumanoidRootPart.Anchored = true
	local humanoide = dummy:FindFirstChildOfClass("Humanoid")
	humanoide.BreakJointsOnDeath = false

	local cf, tam = dummy:GetBoundingBox()
	local pivo = dummy:GetPivot()
	local pe = Vector3.new(pivo.X, cf.Y - tam.Y / 2, pivo.Z)

	return {
		nome = nome,
		area = area,
		dummy = dummy,
		molde = dummy:Clone(),
		pasta = dummy.Parent,
		chao = pivo.Rotation + pe,
		ocupada = false,
		estado = { texto = "Cobaia estável", ids = {} },
	}
end

local function restaurar(sala)
	Aranha.Remover(sala)
	if sala.dummy then sala.dummy:Destroy() end
	sala.dummy = sala.molde:Clone()
	sala.dummy.Parent = sala.pasta
end

function MutationService.Limpar(sala)
	restaurar(sala)
	sala.estado = { texto = "Cobaia restaurada", ids = {} }
	return true
end

function MutationService.Aplicar(sala, ids)
	if type(ids) ~= "table" or #ids < 1 or #ids > Config.MaxSelecao then
		return false, "Selecione de 1 a " .. Config.MaxSelecao .. " modificações"
	end
	local limpos = {}
	for i = 1, #ids do
		local id = ids[i]
		if type(id) ~= "string" or not Config.PorId[id] or table.find(limpos, id) then
			return false, "Seleção inválida"
		end
		table.insert(limpos, id)
	end

	if table.find(limpos, "soro_golias") then
		if #limpos > 1 then return false, "O Soro Golias deve ser aplicado sozinho" end
		restaurar(sala)
		sala.dummy:Destroy() -- a aranha ocupa o lugar da cobaia
		Aranha.Iniciar(sala)
		sala.estado = { texto = "Soro injetado: Theraphosa mutante", detalhe = "Contenha a criatura!", ids = limpos }
		return true
	end

	local res = Combinacao.Resolver(Config, limpos)
	restaurar(sala) -- sempre parte do Dummy original
	Efeitos.Aplicar(sala.dummy, res, sala.chao)
	sala.estado = { texto = res.tipo .. ": " .. res.nome, detalhe = res.descricao, ids = limpos }
	return true
end

return MutationService
