-- LocalScript: toca as animações do verme feitas no Blender e vira o corpo para o jogador
local RunService = game:GetService("RunService")
local Clips = require(script.Parent:WaitForChild("VermeClips"))
local V = Vector3.new
local CICLO = { "vivo", "bote", "vivo", "rugido" }
local vermes = {}

local function registrar(o)
	if o.Name == "VermeDuna" and o:IsA("Model") then vermes[o] = {} end
end
workspace.DescendantAdded:Connect(registrar)
for _, o in workspace:GetDescendants() do registrar(o) end

local function quadroAtual(t)
	local clip = Clips.emergir
	if t >= clip.dur then
		t -= clip.dur
		local total = 0
		for _, n in CICLO do total += Clips[n].dur end
		t %= total
		for _, n in CICLO do
			clip = Clips[n]
			if t < clip.dur then break end
			t -= clip.dur
		end
	end
	local f = math.min(t, clip.dur) * 20
	local i = math.floor(f)
	local n = #clip.quadros
	return clip.quadros[math.min(i + 1, n)], clip.quadros[math.min(i + 2, n)], f - i
end

RunService.RenderStepped:Connect(function(dt)
	local camera = workspace.CurrentCamera
	local agora = workspace:GetServerTimeNow()
	for m, estado in vermes do
		if not m.Parent then vermes[m] = nil continue end
		local base = m:GetAttribute("Base")
		local tremor = agora - (m:GetAttribute("Tremor") or 0)
		if base and tremor < 2 and (camera.CFrame.Position - base).Magnitude < 60 then
			local f = (2 - tremor) * 0.18
			camera.CFrame *= CFrame.new((math.random() - 0.5) * f, (math.random() - 0.5) * f, 0)
		end
		local inicio, boca = m:GetAttribute("Inicio"), m:FindFirstChild("Boca")
		if not (base and inicio and boca and boca.PrimaryPart) then continue end
		local t = agora - inicio

		-- gira devagar na direção do jogador
		local para = camera.CFrame.Position - base
		local alvo = math.atan2(-para.X, -para.Z)
		estado.giro = estado.giro or alvo
		local erro = (alvo - estado.giro + math.pi) % (2 * math.pi) - math.pi
		estado.giro += erro * math.min(dt * 1.8, 1)
		local quadroBase = CFrame.new(base) * CFrame.Angles(0, estado.giro, 0)

		local a, b, k = quadroAtual(t)
		local function cf(i)
			local p, q = a[i], b[i]
			local pos = V(p[1], p[2], p[3]):Lerp(V(q[1], q[2], q[3]), k)
			local dir = V(p[4], p[5], p[6]):Lerp(V(q[4], q[5], q[6]), k)
			local mundo = quadroBase:PointToWorldSpace(pos)
			return CFrame.lookAt(mundo, mundo + quadroBase:VectorToWorldSpace(dir))
		end
		boca:PivotTo(cf(1))
		local N = m:GetAttribute("Aneis")
		for i = 1, N do -- Anel1 é a base; o último fica junto da boca
			local anel = m:FindFirstChild("Anel" .. i)
			if anel then
				local quadro = cf(2 + N - i)
				local d = (4.5 - i / N * 0.5) * (1 + math.sin(t * 5 - i * 0.7) * 0.03)
				anel.Size = V(0.95, d, d)
				anel.CFrame = quadro * CFrame.Angles(0, math.rad(90), 0)
				local placa = m:FindFirstChild("Placa" .. i)
				if placa then
					placa.Size = V(1.05, d * 1.08, d * 1.08)
					placa.CFrame = anel.CFrame * CFrame.Angles(i * 0.7, 0, 0)
				end
			end
		end
	end
end)
