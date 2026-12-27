-- ModuleScript: transforma a seleção em um único resultado
local CombinationService = {}

local function unir(destino, origem)
	for _, v in origem or {} do
		if not table.find(destino, v) then table.insert(destino, v) end
	end
end

function CombinationService.Resolver(Config, ids)
	local restantes = {}
	unir(restantes, ids)
	table.sort(restantes) -- a ordem do clique não muda o resultado

	local partes, especiais = {}, 0
	for _, r in Config.Receitas do
		local a, b = table.find(restantes, r.ingredientes[1]), table.find(restantes, r.ingredientes[2])
		if a and b then
			table.remove(restantes, math.max(a, b))
			table.remove(restantes, math.min(a, b))
			table.insert(partes, r)
			especiais += 1
		end
	end
	for _, id in restantes do
		table.insert(partes, Config.PorId[id])
	end

	local res = { cores = {}, materiais = {}, particulas = {}, extras = {}, acoes = {},
		escala = 1, transparencia = 0, reflexo = 0 }
	local nomes = {}
	for _, p in partes do
		table.insert(nomes, p.nome)
		-- cor e material andam em pares, para alternar entre as partes do corpo
		for n, cor in p.cores or { p.cor } do
			table.insert(res.cores, cor)
			table.insert(res.materiais, p.materiais and p.materiais[n] or p.material)
		end
		for _, q in p.particulas do table.insert(res.particulas, q) end
		unir(res.extras, p.extras)
		unir(res.acoes, p.acoes)
		res.escala *= p.escala or 1
		res.transparencia = math.max(res.transparencia, p.transparencia or 0)
		res.reflexo = math.max(res.reflexo, p.reflexo or 0)
	end
	res.escala = math.clamp(res.escala, 0.45, 2)

	if #partes == 1 then
		res.nome, res.descricao = partes[1].nome, partes[1].descricao
		res.tipo = especiais == 1 and "Combinação especial" or "Modificação simples"
	else
		res.nome = "Híbrido " .. table.concat(nomes, " + ")
		res.descricao = "Fusão instável: os materiais se alternam pelo corpo."
		res.tipo = especiais > 0 and "Híbrido com combinação especial" or "Composição experimental"
		unir(res.extras, { "fusao" })
	end
	return res
end

return CombinationService
