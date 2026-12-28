--[[
    RATO DO LABORATORIO
    Arquivo: RatoLaboratorio.server.lua

    INSTALACAO:
    1. No Roblox Studio, crie um Script dentro de ServerScriptService.
    2. Cole o conteudo deste arquivo nesse Script.
    3. Confira se existe um SpawnLocation dentro de Workspace > Laboratory.
       Se nao existir, o script procura um SpawnLocation em todo o Workspace.
    4. Inicie o jogo usando Play.

    O rato aparece sobre o SpawnLocation, fica grande e anda ao redor dele.
]]

local RunService = game:GetService("RunService")

print("[RATO] Script iniciado.")

-- CONFIGURACOES
local NOME_LABORATORIO = "Laboratory"
local NOME_DO_RATO = "Rato"
local ESCALA = 3
local VELOCIDADE = 4
local RAIO_DE_CAMINHADA = 18 -- distancia maxima do spawn
local INTERVALO_DIRECAO = 2.5

local PELO = Color3.fromRGB(120, 115, 112)
local ROSA = Color3.fromRGB(235, 160, 165)
local PRETO = Color3.fromRGB(20, 18, 18)

-- LOCALIZA O LABORATORIO
local laboratorio = workspace:WaitForChild(NOME_LABORATORIO, 15)

if not laboratorio then
    warn("[RATO] ERRO: nao encontrei Workspace." .. NOME_LABORATORIO)
    return
end

print("[RATO] Laboratorio encontrado:", laboratorio:GetFullName())

-- PROCURA PRIMEIRO UM SPAWN DENTRO DO LABORATORIO
local spawn = laboratorio:FindFirstChildWhichIsA("SpawnLocation", true)

-- SE NAO EXISTIR, PROCURA NO WORKSPACE INTEIRO
if not spawn then
    spawn = workspace:FindFirstChildWhichIsA("SpawnLocation", true)
end

if not spawn then
    warn("[RATO] ERRO: nenhum SpawnLocation foi encontrado.")
    warn("[RATO] Crie um SpawnLocation dentro de Workspace > Laboratory.")
    return
end

print("[RATO] Spawn encontrado:", spawn:GetFullName())

-- REMOVE UMA VERSAO ANTERIOR
local ratoAntigo = laboratorio:FindFirstChild(NOME_DO_RATO)
if ratoAntigo then
    ratoAntigo:Destroy()
end

-- MODELO DO RATO
local rato = Instance.new("Model")
rato.Name = NOME_DO_RATO

local function criarPeca(nome, tamanho, cframeLocal, cor, formaEsferica)
    local parte = Instance.new("Part")
    parte.Name = nome
    parte.Size = tamanho * ESCALA
    parte.CFrame = cframeLocal.Rotation + cframeLocal.Position * ESCALA
    parte.Color = cor
    parte.Material = Enum.Material.SmoothPlastic
    parte.Anchored = true
    parte.CanCollide = false
    parte.CanTouch = false
    parte.CanQuery = true
    parte.CastShadow = true

    if formaEsferica then
        local malha = Instance.new("SpecialMesh")
        malha.MeshType = Enum.MeshType.Sphere
        malha.Parent = parte
    end

    parte.Parent = rato
    return parte
end

-- Corpo, cabeca e focinho
criarPeca(
    "Corpo",
    Vector3.new(0.9, 0.75, 1.6),
    CFrame.new(0, 0.5, 0),
    PELO,
    true
)

criarPeca(
    "Cabeca",
    Vector3.new(0.6, 0.55, 0.8),
    CFrame.new(0, 0.65, -0.9),
    PELO,
    true
)

criarPeca(
    "Focinho",
    Vector3.new(0.2, 0.2, 0.2),
    CFrame.new(0, 0.52, -1.32),
    ROSA,
    true
)

-- Orelhas, olhos e patas
for _, lado in ipairs({-1, 1}) do
    criarPeca(
        "Orelha",
        Vector3.new(0.35, 0.35, 0.12),
        CFrame.new(0.24 * lado, 0.95, -0.8),
        ROSA,
        true
    )

    criarPeca(
        "Olho",
        Vector3.new(0.1, 0.1, 0.1),
        CFrame.new(0.2 * lado, 0.7, -1.17),
        PRETO,
        true
    )

    for _, z in ipairs({-0.45, 0.45}) do
        criarPeca(
            "Pata",
            Vector3.new(0.18, 0.22, 0.3),
            CFrame.new(0.3 * lado, 0.11, z),
            ROSA,
            false
        )
    end
end

-- Cauda
criarPeca(
    "Cauda",
    Vector3.new(0.12, 0.12, 1.4),
    CFrame.new(0, 0.3, 1.4),
    ROSA,
    true
)

-- O pivot local fica na base do rato.
rato.WorldPivot = CFrame.identity

-- se existir ServerStorage.LabAssets.Rato, usa esse modelo 3D no lugar das peças
local assets = game:GetService("ServerStorage"):FindFirstChild("LabAssets")
local modelo3d = assets and assets:FindFirstChild(NOME_DO_RATO)
if modelo3d and modelo3d:IsA("Model") then
    rato:Destroy()
    rato = modelo3d:Clone()
    rato.Name = NOME_DO_RATO
    for _, d in rato:GetDescendants() do
        if d:IsA("LuaSourceContainer") then
            d:Destroy()
        elseif d:IsA("BasePart") then
            d.Anchored, d.CanCollide, d.CanTouch, d.CanQuery = true, false, false, true
        end
    end
    local cf, tam = rato:GetBoundingBox()
    rato.PrimaryPart = nil
    rato.WorldPivot = CFrame.new(cf.Position - Vector3.new(0, tam.Y / 2, 0))
        * CFrame.Angles(0, math.rad(rato:GetAttribute("GiroY") or 0), 0)
end
rato.Parent = laboratorio
local mexerPatas = modelo3d and require(script.Parent.Patas)(rato)

-- POSICAO: exatamente sobre a superficie do SpawnLocation.
local alturaDoPiso = spawn.Position.Y + (spawn.Size.Y / 2)
local posicaoInicial = Vector3.new(
    spawn.Position.X,
    alturaDoPiso,
    spawn.Position.Z
)

local rng = Random.new()
local angulo = rng:NextNumber(0, math.pi * 2)
local anguloVisual = angulo
local posicao = posicaoInicial
local tempoParaNovaDirecao = INTERVALO_DIRECAO

-- Posiciona antes de iniciar a movimentacao.
rato:PivotTo(CFrame.new(posicao) * CFrame.Angles(0, anguloVisual, 0))

print("[RATO] Rato criado com sucesso em:", tostring(posicao))

-- Movimento limitado a uma area circular ao redor do spawn.
local conexao
conexao = RunService.Heartbeat:Connect(function(dt)
    if not rato.Parent then
        if conexao then
            conexao:Disconnect()
        end
        return
    end

    dt = math.min(dt, 0.1)
    tempoParaNovaDirecao -= dt

    if tempoParaNovaDirecao <= 0 then
        tempoParaNovaDirecao = rng:NextNumber(1.5, 3.5)
        angulo += rng:NextNumber(-1.4, 1.4)
    end

    local direcao = CFrame.Angles(0, angulo, 0).LookVector
    local proximaPosicao = posicao + direcao * VELOCIDADE * dt

    local deslocamento = Vector3.new(
        proximaPosicao.X - posicaoInicial.X,
        0,
        proximaPosicao.Z - posicaoInicial.Z
    )

    -- Se chegar ao limite, escolhe uma direcao de volta para o spawn.
    if deslocamento.Magnitude > RAIO_DE_CAMINHADA then
        local direcaoDeVolta = (posicaoInicial - posicao).Unit
        angulo = math.atan2(-direcaoDeVolta.X, -direcaoDeVolta.Z)
    else
        posicao = proximaPosicao
    end

    local diferenca = (angulo - anguloVisual + math.pi) % (2 * math.pi) - math.pi
    anguloVisual += diferenca * math.min(1, dt * 7)

    rato:PivotTo(CFrame.new(posicao) * CFrame.Angles(0, anguloVisual, 0))
    if mexerPatas then mexerPatas(os.clock()) end
end)

print("[RATO] Movimento ativado.")

local Balao = require(script.Parent.Balao)
task.spawn(function()
    while true do
        task.wait(math.random(8, 16))
        if not rato.Parent then break end
        Balao.Aleatorio(rato:FindFirstChild("Cabeca") or rato:FindFirstChildWhichIsA("BasePart", true), "rato",
            Color3.fromRGB(255, 220, 225))
    end
end)
