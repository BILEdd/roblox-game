# Contexto do projeto — Roblox Laboratory

Este arquivo deve ser lido antes de alterar o projeto. O dono do projeto trabalha no Roblox Studio + VS Code + Rojo e usa o Claude para continuar o desenvolvimento. Explique mudanças em português brasileiro, com instruções operacionais curtas e caminhos exatos.

## Regra principal: estrutura correta do Rojo

O caminho oficial do servidor é `scr/LabServer`, mapeado para `ServerScriptService.LabServer`.

O arquivo `default.project.json` deve manter:

```json
"LabServer": {
  "$path": "scr/LabServer"
}
```

**Nunca altere para `scr/server`** e não crie uma segunda pasta de servidor. O nome `LabServer` no Explorer do Studio é o nome do objeto Roblox; a pasta física no repositório é `scr/LabServer`.

Mapeamentos atuais:
- `scr/LabServer` → `ServerScriptService/LabServer`
- `scr/client` → `StarterPlayer/StarterPlayerScripts/LabClient`
- `scr/modules/MutationConfig.luau` → `ReplicatedStorage/MutationConfig`

Não mude esses caminhos sem necessidade comprovada e sem explicar o impacto.

## Estado atual da versão do laboratório

- Construtor atual: `scr/LabServer/LaboratoryBuilderV3.luau`.
- Revisão atual declarada pelo construtor: `BuildRevision = 4`.
- A função de entrada é `require(game.ServerScriptService.LabServer.LaboratoryBuilderV3).Build()`.
- O construtor monta a geometria no `Workspace.Laboratory`.
- O construtor V3 cria recepção, corredor, três salas de testes, três câmaras de contenção, vidros, portas, consoles, bancadas, sinalização e iluminação.
- A revisão 4 foi criada para corrigir paredes que bloqueavam as salas e adicionar vãos de acesso às salas e câmaras.
- A geometria é gerada por código. O modelo físico instanciado em `Workspace` **não é sincronizado para o GitHub pelo mapeamento Rojo atual**. O script que gera o cenário é versionado; o modelo instanciado precisa ser salvo no arquivo de place do Roblox Studio.

Antes de mudar coordenadas, colisões ou nomes de peças, leia o construtor inteiro e verifique as dependências abaixo. Nunca diga que uma construção foi testada no Studio sem um teste real.

## Scripts incorporados ao repositório

### Arquivos de servidor em `scr/LabServer`
- `LaboratoryBuilderV3.luau`: construtor físico principal.
- `LaboratoryBuilder.luau`: compatibilidade com o nome antigo; delega para V3.
- `LaboratoryBootstrap.server.luau`: verifica se o Workspace já tem a revisão 4 e só chama o construtor quando não tem.
- `LabDoors.server.luau`: controla portas em `Workspace.Laboratory.Structure.Doors`.
- `LabV2.luau`, `LabSalaFundo.luau`, `LabAcabamentoV2.luau`: construtores e acabamento antigos. São referências/legado; não os execute como pipeline principal sem uma razão explícita.
- `LabPainel.luau`, `LabArsenal.luau`: módulos auxiliares existentes. Não presuma que são chamados pelo V3.
- `ArsenalServer.server.luau`, `Balao.luau`, `Entrada.server.luau`, `ObjectSpawner.luau`, `RatoLaboratorio.server.lua`, `Tartaruga.server.luau`, `Decoracao.server.luau`, `Patas.luau`: scripts adicionais já versionados; leia antes de alterar ou remover.
- `mutacoes/LaboratoryController.server.luau`: cria e conecta os painéis de experimento, os remotos e as três cobaias.
- `mutacoes/MutationService.luau`: cria os dummies R15 e aplica/limpa mutações.
- Demais módulos em `mutacoes/`: efeitos, combinações, animações, aranha e híbridos.

### Cliente
- `scr/client/LaboratoryUI.client.luau`: interface principal de experimentos.
- Os outros arquivos em `scr/client` dão suporte a visuais, arsenal, aterrissagem, balões e primeira pessoa.

### Configuração
- `scr/modules/MutationConfig.luau`: catálogo e parâmetros das mutações.
- `default.project.json`: fonte dos mapeamentos de Rojo.

## Hierarquia física exigida pelos sistemas

Os nomes abaixo são contratos entre construtor e scripts. Não renomeie sem atualizar todas as referências:

```text
Workspace
└── Laboratory
    ├── Structure
    │   └── Doors
    │       └── cada porta
    │           ├── Folha
    │           ├── Luz
    │           ├── BotaoFora
    │           │   └── ProximityPrompt
    │           └── BotaoDentro
    │               └── ProximityPrompt
    └── TestRooms
        ├── TestRoom1
        │   └── PainelExterno
        │       ├── Gabinete
        │       └── Mesa
        ├── TestRoom2
        ├── TestRoom3
        └── SalasFundo
            ├── Sala01
            │   ├── Vidro
            │   └── Plataforma
            ├── Sala02
            └── Sala03
```

O controlador espera `TestRoom1`, `TestRoom2`, `TestRoom3`, `SalasFundo/Sala01..Sala03`, `PainelExterno/Mesa`, `PainelExterno/Gabinete`, `Vidro` e `Plataforma`.

A interface cliente usa `ReplicatedStorage.ExperimentoAbrir` (RemoteEvent) e `ExperimentoPedido` (RemoteFunction). O controlador cria/reutiliza esses objetos. Não crie remotos duplicados com os mesmos nomes.

O construtor cria as portas com `Folha`, `Luz`, `BotaoFora`, `BotaoDentro` e `ProximityPrompt`, que são exigidos por `LabDoors.server.luau`.

## Objetos que existiam diretamente no Studio

O histórico do projeto registra:
- Um ModuleScript antigo chamado `LaboratoryBuilder` em `ServerScriptService.LabServer`.
- Um Script antigo chamado `LaboratoryBootstrap` no mesmo contexto.
- Modelos e peças do laboratório instanciados em `Workspace` através da Command Bar.
- Cópias/estruturas legadas `Server` e `StarterPlayerScripts.Client` no Studio, além de referências antigas a `Systems` e `Shared` no estado do plugin Rojo.

Para versionamento, foram adicionados ao GitHub:
- `scr/LabServer/LaboratoryBuilder.luau`: substituto compatível que delega para V3. **Não é uma cópia byte a byte do ModuleScript antigo do Studio.**
- `scr/LabServer/LaboratoryBootstrap.server.luau`: bootstrap novo que respeita `BuildRevision = 4). **Não é uma cópia byte a byte do Script antigo do Studio.**

As pastas antigas `Server` e `Client`, bem como referências `Systems` e `Shared`, não foram importadas para o projeto Rojo, porque foram identificadas como estruturas duplicadas/legadas e não foram auditadas como sistemas oficiais. Não as reative nem as copie sem verificar cada script e suas conexões.

O modelo físico de `Workspace.Laboratory` não é arquivo independente no GitHub. Ele é reproduzido por `LaboratoryBuilderV3.luau`. Não afirme que o place inteiro está armazenado no GitHub.

## Fluxo de trabalho

1. Fazer `git pull --ff-only origin main` antes de editar.
2. Editar arquivos existentes nas pastas mapeadas; manter `scr/LabServer` como caminho.
3. Rodar `rojo serve` na raiz do repositório e conectar o plugin no Studio.
4. Conferir Output e Explorer. Rojo sincroniza scripts mapeados, não a geometria arbitrária do Workspace.
5. Para reconstruir o cenário em modo Edit, parar o Play e executar:
   `require(game.ServerScriptService.LabServer.LaboratoryBuilderV3).Build()`
6. Salvar o place no Studio após a construção.
7. Testar Play e conferir Output, portas, prompts, cobaias e painel de experimentos.
8. Fazer commit das alterações locais e push para `main) seguindo a convenção do repositório.

**Atenção:** `Builder.Build()` remove o `Workspace.Laboratory` existente e cria outro. Só executar quando realmente desejar reconstruir o laboratório. Não executar repetidamente durante testes sem necessidade.

## Regras para o Claude ao continuar

- Não reverter o mapeamento `scr/LabServer`.
- Não criar outra pasta `scr/server`.
- Não criar novos controladores, painéis ou remotos paralelos antes de ler os oficiais.
- Não substituir scripts inteiros sem entender dependências e preservar funcionalidades.
- Não remover scripts animais/arsenal/mutações só por parecerem não relacionados.
- Ao mexer no laboratório, preservar os contratos de hierarquia e nomes acima.
- Projetar as áreas para circulação real do personagem: vãos dimensionados, portas alinhadas aos vãos, colisões testadas e rotas sem móveis bloqueando passagens.
- Preferir mudanças pequenas, verificáveis e organizadas; não alterar simultaneamente sistema visual, lógica e arquitetura sem necessidade.
- Incluir no resumo de cada tarefa: arquivos alterados, motivo, teste executado e o que ainda não foi testado.
- Distinguir sempre teste estático de teste real no Roblox Studio.
- Não inventar assets IDs. Quando usar assets, confirmar que existem e que são apropriados para o jogo.
