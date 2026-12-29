-- ModuleScript: comportamento das cobaias (andar, medo, sustos) e injeção com a seringa
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Balao = require(script.Parent.Parent.Balao)

local Mente = require(script.Parent.Mente)

local Vida = {}
local salas = {}
local V = Vector3.new

local function falar(sala, tipo)
	if os.clock() < (sala.proximaFala or 0) then return end
	sala.proximaFala = os.clock() + 4
	Balao.Aleatorio(sala.dummy:FindFirstChild("Head"), tipo, Color3.fromRGB(255, 240, 200))
end

local function posar(dummy, nome)
	if dummy:GetAttribute("Pose") == nome then return end
	dummy:SetAttribute("PoseInicio", workspace:GetServerTimeNow())
	dummy:SetAttribute("Pose", nome)
end

local function pontoAleatorio(sala)
	return sala.centro + V(math.random(-60, 60) / 10, 0, math.random(-100, 100) / 10)
end

-- anda em direção ao destino e/ou olha para um ponto; devolve a distância que falta
local function mover(sala, destino, olhar, velocidade, dt)
	local d = sala.dummy
	local guardado = d:GetAttribute("Base") -- existe quando há efeito de mutação rodando
	local atual = guardado or d:GetPivot()
	local pos, falta = atual.Position, 0
	if destino then
		local v = V(destino.X - pos.X, 0, destino.Z - pos.Z)
		falta = v.Magnitude
		if falta > 0.1 then
			pos += v.Unit * math.min(velocidade * dt, falta)
			olhar = olhar or pos + v.Unit
		end
	end
	local frente = olhar and V(olhar.X - pos.X, 0, olhar.Z - pos.Z) or V(atual.LookVector.X, 0, atual.LookVector.Z)
	if frente.Magnitude < 0.05 then return falta end
	local direcao = V(atual.LookVector.X, 0, atual.LookVector.Z):Lerp(frente.Unit, math.min(1, dt * 8))
	if direcao.Magnitude < 0.05 then direcao = frente end
	local cf = CFrame.lookAt(pos, pos + direcao.Unit)
	if guardado then d:SetAttribute("Base", cf) else d:PivotTo(cf) end
	return falta
end

-- jogador mais próximo, se está dentro da câmara e se segura a seringa desta sala
local function observar(sala, pos)
	local perto, dist, seringa = nil, math.huge, false
	for _, p in Players:GetPlayers() do
		local c = p.Character
		local r = c and c:FindFirstChild("HumanoidRootPart")
		if r and (r.Position - pos).Magnitude < dist then
			perto, dist = r, (r.Position - pos).Magnitude
			local t = c:FindFirstChild("Seringa")
			seringa = t ~= nil and t:GetAttribute("Sala") == sala.nome
		end
	end
	local dentro = perto ~= nil and perto.Position.X < sala.centro.X + 11 and math.abs(perto.Position.Z - sala.centro.Z) < 20
	return perto, dist, dentro, seringa
end

local function injetar(sala, player)
	local c = player.Character
	local tool = c and c:FindFirstChild("Seringa")
	local ids = tool and sala.seringas[tool]
	if not ids or sala.ocupada then return end
	sala.ocupada = true
	sala.seringas[tool] = nil
	posar(sala.dummy, "Assustado")
	falar(sala, "medo")
	sala.lab:SetAttribute("Fase" .. sala.numero, os.clock())
	task.delay(0.45, function()
		if sala.ocupada and sala.dummy.Parent and sala.dummy:GetAttribute("Pose") == "Assustado" then
			posar(sala.dummy, "Injetado")
		end
	end)

	local liquido = tool:FindFirstChild("Liquido")
	for i = 1, 12 do
		if not liquido then break end
		liquido.Size = V(liquido.Size.X, liquido.Size.Y, math.max(0.05, 1.3 * (1 - i / 12)))
		task.wait(0.1)
	end
	tool:Destroy()

	for _, outra in salas do
		if outra ~= sala then outra.sustoAte = os.clock() + 5 end
	end
	local ok, sucesso, mensagem = pcall(sala.servico.Aplicar, sala, ids)
	sala.ocupada = false
	if not ok or not sucesso then
		warn("[Vida] Injeção falhou: " .. tostring(ok and mensagem or sucesso))
		return
	end
	sala.livreEm = os.clock() + 2.5 -- deixa o rugido terminar
	sala.ofegaAte = os.clock() + 5.5
	sala.sustoAte = os.clock() + 11
	sala.lab:SetAttribute("Estado" .. sala.numero, sala.estado.texto)
end

local function prompt(sala)
	local raiz = sala.dummy:FindFirstChild("HumanoidRootPart")
	if not raiz or raiz:FindFirstChild("InjetarPrompt") then return end
	local p = Instance.new("ProximityPrompt")
	p.Name, p.ActionText, p.ObjectText = "InjetarPrompt", "Injetar", sala.nome
	p.HoldDuration, p.MaxActivationDistance, p.RequiresLineOfSight = 0.5, 9, false
	p.Parent = raiz
	p.Triggered:Connect(function(player) injetar(sala, player) end)
end

local function pensar(sala, dt)
	local d = sala.dummy
	if not d or not d.Parent then return end
	prompt(sala)
	-- durante experimentos, ou com uma animação escolhida no painel, não interfere
	if sala.ocupada or sala.animacao ~= "Parado" or os.clock() < (math.max(sala.livreEm or 0, sala.sedadoAte or 0)) then return end

	local agora = os.clock()
	local pos = (d:GetAttribute("Base") or d:GetPivot()).Position
	local jogador, dist, dentro, seringa = observar(sala, pos)

	if agora < (sala.ofegaAte or 0) then -- recupera o fôlego
		posar(d, "Ofegante")
	elseif agora < (sala.sustoAte or 0) then -- pânico: corre sem rumo
		posar(d, "Correndo")
		falar(sala, #sala.estado.ids > 0 and "transformado" or "medo")
		sala.destino = sala.destino or pontoAleatorio(sala)
		if mover(sala, sala.destino, nil, 12, dt) < 0.5 then sala.destino = pontoAleatorio(sala) end
	elseif seringa and dist < 16 then -- viu a agulha: encolhe de medo
		posar(d, "Medo")
		falar(sala, "medo")
		mover(sala, nil, jogador.Position, 0, dt)
	elseif dentro and dist < 9 then -- alguém chegou perto: foge para o lado oposto
		local longe = sala.centro + V(jogador.Position.X > pos.X and -6 or 6, 0, jogador.Position.Z > pos.Z and -10 or 10)
		falar(sala, "fuga")
		if mover(sala, longe, nil, 8, dt) < 0.5 then
			posar(d, "Medo")
			mover(sala, nil, jogador.Position, 0, dt)
		else
			posar(d, "Correndo")
		end
	elseif agora < (sala.maniaAte or 0) then -- terminando a mania atual
		return
	elseif sala.mania and sala.destino then -- indo até o vidro
		posar(d, "Andando")
		if mover(sala, sala.destino, nil, 7, dt) < 0.3 then
			mover(sala, nil, sala.destino + V(5, 0, 0), 0, 1)
			sala.destino = nil
		end
	elseif sala.mania then
		posar(d, sala.mania[1])
		Mente.Executar(sala, sala.mania)
		sala.maniaAte, sala.mania = agora + sala.mania[2], nil
	elseif sala.destino then
		posar(d, "Andando")
		if mover(sala, sala.destino, nil, 3.5, dt) < 0.3 then sala.destino = nil end
	else
		sala.mania = Mente.Escolher(sala)
		if sala.mania.vidro then
			sala.destino = V(sala.centro.X + 9, pos.Y, sala.centro.Z + math.random(-5, 5))
		elseif math.random() < 0.3 then
			sala.destino = pontoAleatorio(sala)
		end
	end
end

function Vida.Iniciar(numero, sala, servico, lab)
	local plataforma = sala.area:FindFirstChild("Plataforma")
	sala.centro = plataforma and plataforma.Position or sala.chao.Position
	sala.numero, sala.servico, sala.lab = numero, servico, lab
	salas[numero] = sala
end

local acumulado = 0
RunService.Heartbeat:Connect(function(dt)
	acumulado += dt
	if acumulado < 1 / 20 then return end
	for _, sala in salas do
		local ok, erro = pcall(pensar, sala, acumulado)
		if not ok then warn("[Vida] " .. tostring(erro)) end
	end
	acumulado = 0
end)

return Vida
