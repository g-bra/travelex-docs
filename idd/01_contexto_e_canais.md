# IDD, Arquivo 1: Contexto e canais

**Integration Design Document**
**Projeto de Onboarding Travelex Bank sobre plataforma Guardline**

## Controle do documento

| Campo | Valor |
|---|---|
| Versão | 0.5 |
| Data | 2026-04-17 |
| Status | Em elaboração |
| Autoria | Guardline |
| Destinatário | Travelex e equipes técnicas da Guardline |

## Histórico de alterações

| Versão | Data | Autor | Alterações |
|---|---|---|---|
| 0.5 | 2026-04-17 | Guardline | Inclusão de §3.10 Particularidades por canal, com ponteiros para `drnf/secao_11_canais.md` e `canais/<canal>/`, e relação das sequências `S_PAR_*` adicionadas ao Arquivo 3. |
| 0.4 | 2026-04-17 | Guardline | Centralização de pendências, contradições, incertezas e aprofundamentos em `registros/` na raiz do repositório. Tabelas "Pontos de detalhamento" em §2.5 e §3.9 substituídas por ponteiros. Notas de leitura de §2.1 e §2.2 atualizadas para refletir as decisões D-001 (orquestração Travelex), D-002 (BC Protege+ via intermediação Travelex) e D-003 (Receita Federal direta pela Guardline). |
| 0.3 | 2026-04-17 | Guardline | Revisão da tabela §2.3.1 de atores humanos: linha de Cliente final PJ atualizada de 11 para 12 segmentos (PJ Comum e 11 específicos), conforme Resumo Executivo do DRF (15 jornadas totais, 4 tipos); linha de Representante legal do menor preservada e marcada como incerta quanto ao escopo operacional de MVP; inclusão da linha Analista N2 Cadastro como incerto por ausência no DRF, com referências cruzadas a DRNF Anexo H e Anexo I. |
| 0.2 | 2026-04-17 | Guardline | Revisão do diagrama C4 nível 1 em §2.1: seta Guardline → Travelex unidirecional; novo box Portal Parceiro separado, consumindo API Guardline; remoção do box Representante legal; rótulo do cliente simplificado para PF/PJ; arco do cliente atualizado para acesso via site Travelex; canais de comunicação da Travelex passam a atingir três destinos (Cliente, Fernanda, Portal Parceiro). Notas de leitura revisadas. |
| 0.1 | 2026-04-17 | Guardline | Versão inicial. Capítulos 1 e 2. |

---

## 1. Apresentação

### 1.1 Objetivo

Este Integration Design Document, doravante **IDD**, descreve como os sistemas da Guardline e da Travelex se comunicam ao longo do ciclo de vida do onboarding. É o artefato narrativo que instancia os fluxos funcionais do DRF em termos concretos de chamadas, eventos, responsabilidades e ordem, sob as restrições não funcionais estabelecidas no DRNF.

O IDD responde a três perguntas específicas:

1. Quem chama quem, em que ordem: dadas as funcionalidades do DRF e os contratos de API, qual é a sequência concreta de chamadas em cada cenário operacional.
2. Quem orquestra o quê: para cada passo de um fluxo, qual domínio (Guardline, Travelex, bureau externo) detém a responsabilidade de coordenação, e qual passa a reagir a eventos.
3. O que construir, com que prioridade: dados os fluxos e as dependências entre eles, qual ordem de implementação é necessária para viabilizar o primeiro go-live e os incrementos subsequentes.

O IDD NÃO é um documento funcional (função do DRF), NÃO é documento de atributos de qualidade (função do DRNF) e NÃO substitui a especificação formal de cada endpoint (que é materializada em OpenAPI). É o traço que conecta os três.

### 1.2 Relação com DRF, DRNF e contratos OpenAPI

O projeto opera com quatro artefatos complementares:

| Artefato | Pergunta que responde | Nível |
|---|---|---|
| DRF | O que o sistema faz | Funcional, de negócio |
| DRNF | Como o sistema se comporta | Atributos de qualidade |
| IDD (este documento) | Quem fala com quem, em que ordem, com que responsabilidade | Integrativo, narrativo |
| Contratos OpenAPI | Qual a sintaxe exata de cada endpoint | Técnico, declarativo |

O IDD **consome** o DRF (cujas jornadas ele instancia em sequências), **respeita** o DRNF (cujos requisitos não funcionais aplica em cada fronteira) e **referencia** os contratos OpenAPI (que ainda estão sendo formalizados). As dependências são unidirecionais no nível do documento, com realimentação de gaps via ciclos de revisão.

### 1.3 Convenções

O IDD adota as convenções do DRNF sem divergência:

- Verbos normativos em caixa alta: DEVE, NÃO DEVE, DEVERIA, NÃO DEVERIA, PODE, nos termos definidos no DRNF §1.4.1. Neste IDD os verbos normativos aparecem quando o documento prescreve ordem ou responsabilidade de integração (por exemplo, quando registro no SOCC DEVE preceder abertura no Matera em cenário específico).
- Identificação de requisitos: padrão `AREA-SUBTEMA-NUM`, com prefixos dedicados ao IDD: `IDD-CTX` (contexto), `IDD-CNL` (canais), `IDD-EPT` (endpoints), `IDD-EVT` (eventos), `IDD-SEQ` (sequências), `IDD-ORC` (orquestração), `IDD-ERR` (padrões de erro), `IDD-PRI` (priorização), `IDD-DAT` (dados).
- Unidades, formatos e timestamps: conforme DRNF §1.4.3 (ISO 8601 em UTC com offset explícito e milissegundos, E.164 para telefone, CPF e CNPJ em dígitos).
- Idioma: português brasileiro. Termos técnicos consagrados em inglês permanecem em inglês.
- Cross-references: IDs do DRNF são citados entre crases (por exemplo, `` `SEG-MTLS-001` ``). IDs internos do IDD seguem o mesmo padrão.

### 1.4 Escala de maturidade

O IDD adota uma escala padrão inspirada em Architecture Decision Records (ADR) e nos estados de maturidade do W3C Process Document, adaptada à granularidade deste projeto. A escala tem três estados de ciclo de vida e um indicador ortogonal de impedimento.

#### 1.4.1 Estados do ciclo de vida

| Estado | Significado | Critério de elevação |
|---|---|---|
| Proposto | Item apresentado por uma das partes, ainda não acordado formalmente entre Guardline e Travelex. Sujeito a mudança substancial em revisão bilateral. | Análise conjunta com Travelex e discussão estrutural até aderência. |
| Em Revisão | Item em discussão ativa entre as partes, com estrutura principal estabilizada e pontos específicos em refinamento. | Evidência documental de concordância bilateral em todos os pontos estruturais. |
| Homologado | Item acordado formalmente por Guardline e Travelex, com registro em adendo ou contrato executável. Estado terminal no ciclo; revogação exige nova decisão bilateral. | N/A (terminal). |

#### 1.4.2 Indicador ortogonal

| Indicador | Significado |
|---|---|
| Bloqueado | Impedimento externo impede elevação no ciclo. Aplicado em conjunto com qualquer um dos três estados. O indicador é escrito como marcador adicional ao estado, separado por vírgula (por exemplo, "Proposto, Bloqueado"). |

#### 1.4.3 Política de atribuição do estado inicial

A atribuição de estado segue princípio de ceticismo bilateral. Nenhum item é Homologado na versão 0.1 do IDD; a elevação a esse estado requer evidência documental explícita de acordo bilateral em adendo, ata ou contrato executável.

- Items originados em documentação Guardline (DRNF, especificações internas, contratos em uso do RNF anterior) iniciam em Em Revisão. A estrutura interna é conhecida, mas o acordo bilateral com Travelex para este projeto ainda não foi formalizado.
- Items originados em documentação Travelex (DRF, tickets do épico OPERTVX-1760, RNF anterior em seções sob domínio Travelex) iniciam em Proposto. A documentação Travelex disponível neste momento pode conter erros, ambiguidades ou informações desatualizadas. Os 19 itens catalogados no Anexo I do DRNF evidenciam contradições entre fontes Travelex. Tickets do Jira, em particular, podem estar em rascunho, incompletos ou desatualizados em relação à posição atual da Travelex.
- Items de fronteira integrativa (webhooks, iframe, API entre as partes) iniciam em Em Revisão quando a Guardline detém autoridade estrutural sobre o artefato (formato de payload, protocolo, assinatura, semântica de evento) e em Proposto quando dependem de decisão Travelex (endpoint de destino, política de ack, conteúdo de canal cliente, cadeia interna pós-aprovação).
- Items cuja maturidade depende de ambos os lados simultaneamente iniciam em Proposto, pela presença de incerteza bilateral.

#### 1.4.4 Política de atribuição do indicador Bloqueado

O indicador Bloqueado é aplicado quando há impedimento externo identificado que impede a elevação do estado de ciclo de vida. Motivos típicos:

- Ticket Jira vazio, ausente no lote ou em estado de rascunho não suficientemente definido (casos OPERTVX-1771, OPERTVX-1772 fora do lote, Raiz CNPJ sem story criada).
- Endpoint sem contrato formalizado em nenhum dos lados (por exemplo, RF-API-005 SOCC registro e RF-API-006 Matera abertura).
- Integração sem story criada na ferramenta de trabalho.
- Decisão pendente de aprovação regulatória ou hierárquica (por exemplo, alçadas de reclassificação a serem definidas pela Diretoria PLD da Travelex).
- Informação numérica ainda não fornecida pela Travelex (volumetria, tabelas de risco, prazos configuráveis, limites).

Um item marcado como Bloqueado permanece no seu estado de ciclo de vida (tipicamente Proposto) até que o impedimento seja removido.

#### 1.4.5 Referências

As referências ao DRNF seguem a numeração já consolidada lá (`§1.3`, `§3.2`, `SEG-MTLS-001`, etc.). Pontos abertos deste IDD apontam diretamente às entradas dos Anexos H (Pendências Travelex), I (Contradições), J (Incertezas) e K (Aprofundamentos) do DRNF, sem recriação.

### 1.5 Como usar este documento

O IDD é composto de quatro arquivos encadeados:

1. Arquivo 1 (este): contexto, atores e canais.
2. Arquivo 2: inventários de endpoints API Guardline, endpoints API Travelex, webhooks, eventos PostMessage e consultas a bureaux.
3. Arquivo 3: sequências canônicas (fluxos end-to-end por cenário), matriz de orquestração e padrões de tratamento de erro.
4. Arquivo 4: dependências entre integrações, priorização de implementação por fases, fluxos de dados principais e lista consolidada de pontos de detalhamento.

Recomenda-se leitura sequencial dos arquivos na primeira passada. Em consultas subsequentes, o leitor pode ir direto ao capítulo pertinente, usando as cross-references para navegar.

### 1.6 Glossário específico do IDD

Todos os termos de domínio (ONP, FPP, CMP, Kevin IA, OCR IA, SOCC, Matera, Change, IB Reais, SAGA/GDAE, NAT, TEDCIP, bureaux, four-eyes, VDO, VOSTRO, ABR, PLD, PSAV, Re-KYC, Re-KYB, Dossiê, `execution_id`, `trace_id`, `request_id`, HMAC-SHA256, mTLS, MFA, RBAC) estão definidos no Glossário do DRNF (§1.6) e não são redefinidos aqui.

Este IDD adiciona apenas os seguintes termos, específicos à lente integrativa:

| Termo | Definição |
|---|---|
| Orquestração | Modo de coordenação em que um componente central dirige a sequência de operações em outros componentes. Tipicamente implementado por chamadas síncronas encadeadas emitidas pelo orquestrador. |
| Coreografia | Modo de coordenação em que componentes reagem autonomamente a eventos, sem maestro central. Tipicamente implementado por eventos publicados e consumidos de forma assíncrona. |
| Cenário canônico | Fluxo end-to-end nominal, identificado e nomeado, que representa um caminho padrão através das jornadas do DRF. Corresponde a um diagrama de sequência no Arquivo 3. |
| Maturidade (da integração) | Grau de definição de um item do IDD (cristalino, sólido, parcial, bloqueado), conforme §1.4 deste arquivo. |
| Contraparte | Relação de simetria entre Guardline e Travelex em uma obrigação integrativa. Uma obrigação da Guardline tem contraparte na Travelex quando requer ação simétrica ou recíproca (por exemplo, a Guardline propaga `trace_id` e a Travelex ecoa o mesmo identificador na resposta). |

---

## 2. Contexto de sistemas

### 2.1 Diagrama de contexto (C4 nível 1)

O diagrama abaixo apresenta os sistemas externos à plataforma Guardline e os atores humanos envolvidos no onboarding. A plataforma Guardline é representada como bloco único; os detalhes internos aparecem no diagrama de containers em 2.2.

```mermaid
flowchart LR
    Cliente[Cliente final PF/PJ]
    Fernanda[Fernanda<br/>Comercial Travelex]
    Parceiro[Parceiro<br/>Cambista credenciado]

    PortalParceiro[Portal Parceiro<br/>sistema para acompanhamento<br/>de casos pelo parceiro]

    subgraph GL[Plataforma Guardline]
        GLBlock[Guardline<br/>Onboarding, decisão, mesa]
    end

    subgraph TVX[Sistemas Travelex]
        TVXBlock[Travelex<br/>SOCC, Matera, Change, IB, SAGA/GDAE, NAT, TEDCIP]
    end

    subgraph BUR[Bureaux e provedores externos]
        BC[BC Protege+ / SRC]
        RF[Receita Federal]
        BIG[BigData Corp]
        PH3A[PH3A]
        DR[DataRuder]
        NET[Nethone]
        VIA[Correios / ViaCEP]
        SNC[Listas de sanções internacionais]
    end

    subgraph CMN[Canais cliente operados pela Travelex]
        EMAIL[E-mail]
        SMS[SMS]
        WPP[WhatsApp]
    end

    Cliente -->|Acessa iframe ONP via site Travelex| GLBlock
    Fernanda -->|Opera CMP direto| GLBlock
    Parceiro -->|Opera| PortalParceiro
    PortalParceiro -->|Consome API Guardline| GLBlock

    GLBlock -->|API REST + webhooks| TVXBlock
    TVXBlock -->|E-mail, SMS, WhatsApp| CMN
    CMN --> Cliente
    CMN --> Fernanda
    CMN --> PortalParceiro

    GLBlock --> BC
    GLBlock --> RF
    GLBlock --> BIG
    GLBlock --> PH3A
    GLBlock --> DR
    GLBlock --> NET
    GLBlock --> VIA
    GLBlock --> SNC

    TVXBlock -.->|Intermediação a bureau<br/>em endpoints acordados| BC
```

Notas de leitura:

- As flechas com linha sólida representam interações previstas e com contrato estável estrutural.
- A seta `Guardline → Travelex` é unidirecional por convenção de iniciativa: a Guardline chama a API Travelex e emite webhooks; a Travelex apenas recebe e responde, sem iniciar tráfego próprio em direção à Guardline.
- O `Portal Parceiro` é sistema dedicado ao parceiro correspondente cambial, mantido como box separado. Consome a API Guardline para listagem de casos, acompanhamento de fluxos em andamento e operações de gestão pelo parceiro.
- Os canais de comunicação operados pela Travelex (e-mail, SMS, WhatsApp) atingem os três canais de entrada: cliente final PF/PJ, Fernanda no papel de comercial e Portal Parceiro, garantindo notificação ao ator apropriado conforme o caso.
- A linha tracejada para BC Protege+ indica intermediação via Travelex, conforme decisão `D-002` em [`registros/decisoes.md`](../registros/decisoes.md). A consulta à Receita Federal, decisão `D-003`, é feita diretamente pela Guardline.
- Bureaux agrupados em "Listas de sanções internacionais" cobrem CSNU, OFAC, HMT, OFSI, UN, UE, conforme DRF Step 4 e Seção 8.6 do DRNF.

### 2.2 Diagrama de containers (C4 nível 2)

A plataforma Guardline decomposta em seus cinco componentes principais, os sistemas Travelex relevantes e a interface de webhook. Para legibilidade, bureaux e canais cliente estão omitidos deste diagrama e permanecem no C4 L1 acima.

```mermaid
flowchart TB
    subgraph GLSYS[Plataforma Guardline]
        ONP[ONP<br/>Onboarding Platform<br/>iframe do cliente]
        API[API Guardline<br/>REST, consumida pela Travelex]
        FPP[FPP<br/>Fraud Prevention Platform<br/>motor de decisão]
        CMP[CMP<br/>Case Manager Platform<br/>mesa operacional]
        KVN[Kevin IA<br/>narrativa]
        OCR[OCR IA<br/>tipificação de docs]
        STR[Armazenamento<br/>documentos cifrados]
        WHK[Emissor de webhooks]
    end

    subgraph TVXSYS[Sistemas Travelex]
        TVXAPI[API Travelex<br/>REST, consumida pela Guardline]
        TVXWHK[Endpoints de webhook<br/>consumidores da Guardline]
        SOCC[SOCC<br/>golden record]
        MTR[Matera<br/>core bancário]
        CHG[Change<br/>TEDCIP]
        IB[IB Reais]
        SAGA[SAGA/GDAE<br/>cálculo VDO]
        NAT[NAT<br/>procedimento]
    end

    Cliente[Cliente final] --> ONP
    TvxBack[Backend Travelex] -->|POST /onboarding/sessions| API
    API --> FPP
    ONP -.->|PostMessage| TvxBack
    ONP -->|Captura dados, biometria| API
    FPP --> STR
    FPP --> OCR
    FPP --> CMP
    FPP --> KVN
    CMP --> WHK
    FPP --> WHK
    WHK -->|POST assinado HMAC sobre mTLS| TVXWHK

    API -.->|Consulta dados pré-preenchimento| TVXAPI
    WHK -->|Decisão, pendência, Re-KYC| TVXWHK
    TVXWHK --> SOCC
    TVXWHK --> MTR
    TVXWHK --> CHG
    TVXWHK --> IB
    TVXWHK --> NAT
    API -.->|Cálculo VDO não VOSTRO| SAGA
    TvxBack -->|Operadores humanos| CMP
```

Notas de leitura:

- O "Backend Travelex" na ilustração é o ponto lógico único por onde a Travelex interage com a API Guardline. Internamente pode corresponder a mais de um componente, mas a fronteira visível para o IDD é unitária.
- A relação entre `TVXWHK` (receptores de webhook) e os sistemas Travelex (SOCC, Matera, Change, IB, NAT) segue o fluxo pós-aprovação sob orquestração interna da Travelex, conforme decisão `D-001` em [`registros/decisoes.md`](../registros/decisoes.md). A Guardline emite o webhook e a Travelex coordena internamente a cadeia, sem chamadas sequenciais emitidas pela Guardline. A ordem específica dentro da Travelex (por exemplo, registro SOCC antes da abertura Matera) é decisão interna da contraparte.
- Flechas tracejadas indicam fluxos ainda por contratualizar (os casos citados no Anexo H do DRNF).

### 2.3 Atores

#### 2.3.1 Atores humanos

| Ator | Papel no fluxo | Canal de acesso | Referência DRF |
|---|---|---|---|
| Cliente final PF Brasileiro | Titular do onboarding no canal B2C | iframe ONP via site Travelex ou link whitelabel | Jornada B2C |
| Cliente final PF Estrangeiro | Titular do onboarding no canal B2C com fluxo FATCA/CRS | iframe ONP | Jornada B2C |
| Cliente final PF Menor (14-17) | Titular do onboarding com representante obrigatório | iframe ONP com biometria dupla | Jornada B2C |
| Representante legal do menor | Coautor do fluxo kyc_minor. Escopo operacional de MVP em incerteza; ver DRNF Anexo J. | Link próprio enviado por SMS ou WhatsApp pela Travelex | DRF Step 3 |
| Cliente final PJ (12 segmentos: PJ Comum e 11 específicos) | Titular do onboarding nos três canais. A semântica exata de "PJ Comum" em relação aos 11 segmentos específicos (CNR-Comum, Fundo de Investimento, CNR-IF, Correspondente, Corretora de Câmbio, Trading, Agência de Turismo, Remessadora, Facilitadora, Fundos Ativos Virtuais, Bets) pende de confirmação; ver DRNF Anexo H. | Depende do canal | Jornadas Comercial e Parceiro |
| Fernanda (comercial Travelex) | Abre e acompanha casos de 47 parceiros via CMP direto | CMP web | Jornada Comercial |
| Parceiro credenciado | Abre casos via Portal Travelex, recebe webhooks do back Travelex | Portal Travelex + link whitelabel ao cliente final | Jornada Parceiro |
| Analista N1 Cadastro | Trata casos em fila de mesa da CMP | CMP web | DRF Step 6 |
| Gerente de Cadastro | Four-eyes com analista N1 Cadastro | CMP web | DRF Step 6 |
| Analista N2 Cadastro | Incerto, a confirmar com Travelex. Potencial análise aprofundada em fila Cadastro, em simetria à dupla N1/N2 existente em PLD. O DRF, ao longo de todas as referências a mesa e reclassificação, menciona apenas N1 Cadastro; não há registro de N2 Cadastro. Pode tratar-se de gap de escopo do DRF a confirmar. Ver DRNF Anexo H (pendência) e Anexo I (contradição ou ausência). | CMP web (presumido) | Não referenciado no DRF |
| Analista N1 PLD | Triagem inicial em fila PLD | CMP web | DRF Step 6 |
| Analista N2 PLD | Análise aprofundada em fila PLD | CMP web | DRF Step 6 |
| Supervisor PLD | Four-eyes com N2 PLD, enforced em BD (`SEG-RBAC-005`) | CMP web | DRF Step 6 |
| Analista Fraude | Fila Fraude (R6, biometria comportamental, fraude documental) | CMP web | DRF Step 6 |
| Gerente Fraude | Four-eyes com analista Fraude | CMP web | DRF Step 6 |
| Diretoria PLD | Aprovações de alçada em reclassificação, PEP, ABR | CMP web | DRF e DRNF §10 |
| Diretoria Travelex | Aprovação de bloqueio por KYC vencido | CMP web + processo operacional Travelex | DRF Step 8 |
| Administrador Guardline | Parametriza motor FPP conforme aprovação em três níveis | CMP web (interface administrativa) | DRNF §10 |
| Auditor | Leitura abrangente sobre trilhas e Dossiês | CMP web (modo auditoria) | DRNF §9 |

#### 2.3.2 Atores sistêmicos

| Ator | Papel | Natureza |
|---|---|---|
| Backend da Travelex (API client) | Cria sessões, consulta execuções, registra decisões pós-aprovação | Cliente da API Guardline |
| Backend da Travelex (webhook receiver) | Recebe eventos e aciona cadeia pós-aprovação interna | Receptor da Guardline |
| Backend da Travelex (canais cliente) | Dispara e-mail, SMS, WhatsApp com base em eventos recebidos | Ator interno da Travelex |
| Motor FPP | Orquestra pipeline de decisão (três stages) | Interno Guardline |
| CMP | Orquestra mesa operacional com four-eyes | Interno Guardline |
| OCR IA | Tipifica e extrai dados de documentos | Interno Guardline, chamado pelo FPP |
| Kevin IA | Gera narrativa automática para N2 PLD | Interno Guardline, chamado pelo FPP ou pela CMP |
| Scheduler de Re-KYC | Monitora prazos e dispara alertas | Interno Guardline |

### 2.4 Zonas de confiança

O IDD mantém as três zonas de confiança definidas em DRNF §2.5 (`ARQ-ZON-001`):

- Zona pública: navegador do cliente (B2C), dispositivo do operador (Comercial, Parceiro), integrando-se ao ONP via iframe.
- Zona de plataforma Guardline: backend, bases, armazenamento, motor FPP, CMP, Kevin IA, OCR IA.
- Zona de integração Travelex: API Travelex, endpoints de webhook, sistemas Travelex internos.

Todo trânsito entre zonas DEVE respeitar as regras de autenticação e criptografia do DRNF §3 (`SEG-TLS-001`, `SEG-MTLS-001`, `SEG-IFR-001` a `SEG-IFR-006`). O IDD não acrescenta regra; apenas reafirma como coordenada para os diagramas de sequência nos arquivos subsequentes.

### 2.5 Pontos de detalhamento neste capítulo

Itens em aberto originados neste capítulo estão consolidados em [`registros/`](../registros/), segmentados por tipo (pendências, contradições, incertezas, aprofundamentos). IDs `IDD-CTX-OPEN-*` permanecem endereçáveis.

Decisões tomadas que fecham itens originalmente listados aqui estão em [`registros/decisoes.md`](../registros/decisoes.md). Em 2026-04-17 foram fechados quatro itens (`IDD-CTX-OPEN-001` a `IDD-CTX-OPEN-004`), refletidos nas demais subseções deste capítulo. O item `IDD-CTX-OPEN-005` (gateway único versus múltiplos endpoints de webhook) permanece em `registros/incertezas.md`.

---

## 3. Canais de comunicação

### 3.1 Taxonomia dos canais

Seis canais de comunicação são usados no projeto. Cada um tem protocolo, direção, síncronia e regime de segurança próprios. Os detalhes estão nas subseções 3.2 a 3.7.

| # | Canal | Protocolo | Direção | Síncrono? | Segurança |
|---|---|---|---|---|---|
| 1 | API REST Guardline | HTTPS, JSON | Travelex chama Guardline | Síncrono | mTLS + API Key (`SEG-AUT-001`) |
| 2 | API REST Travelex | HTTPS, JSON | Guardline chama Travelex | Síncrono | mTLS (`SEG-MTLS-001`); camada adicional a acordar (`DEP-API-006`) |
| 3 | Webhook Guardline → Travelex | HTTPS, JSON | Guardline notifica Travelex | Assíncrono, at-least-once | mTLS + HMAC-SHA256 (`SEG-HMC-001`) |
| 4 | Iframe ONP com PostMessage | PostMessage W3C | ONP ↔ container Travelex (browser) | Síncrono do lado do browser | CSP, frame-ancestors, validação de origem (`SEG-IFR-001` a `SEG-IFR-006`) |
| 5 | Canais cliente (e-mail, SMS, WhatsApp) | Operados pela Travelex | Travelex → cliente final | Assíncrono | Responsabilidade Travelex; Guardline emite evento, Travelex entrega |
| 6 | Interfaces web humanas (CMP, Portal Travelex) | HTTPS, HTML | Operadores acessam via browser | Síncrono | MFA + RBAC + step-up (`SEG-MFA-001` a `SEG-SES-003`) |

Canais 1 a 4 são programáticos. Canais 5 e 6 são operados por humano ou por sistemas da Travelex e aparecem neste IDD quando participam de uma sequência (por exemplo, entrega de mensagem genérica ao cliente em decisão BLOCK).

### 3.2 API REST síncrona Guardline consumida pela Travelex

A API Guardline é o ponto de entrada da Travelex na plataforma. Cobre criação de sessão de onboarding, consulta de execuções, reenvio de link ao representante, consulta de notificações em polling e ack idempotente. O inventário completo de endpoints está no Arquivo 2, Capítulo 4.

| Propriedade | Valor |
|---|---|
| Protocolo | HTTP/1.1 ou HTTP/2 sobre TLS 1.3 ou superior (`SEG-TLS-001`) |
| Formato | JSON em `application/json; charset=utf-8` |
| Versionamento | Caminho versionado `/api/v{N}/` (`INT-API-003`) |
| Autenticação | API Key no header `X-API-Key` combinada com certificado mTLS (`SEG-AUT-001`, `INT-API-011`) |
| Headers padronizados em resposta | `X-Guardline-Request-Id`, `X-Guardline-Trace-Id` (quando aplicável), `X-Guardline-Api-Version` (`INT-API-010`) |
| Idempotência | `Idempotency-Key` em toda escrita com efeito externo (`INT-IDM-001..007`) |
| Rate limiting | Por API Key e por endpoint (`INT-API-008`); excesso retorna HTTP 429 com `Retry-After` |
| Erros | Envelope canônico `{error, message, code, request_id}` (`INT-ERR-003`) |
| Timestamps | ISO 8601 com offset explícito e milissegundos (`§1.4.3`) |

Pontos de detalhamento neste canal estão em `IDD-CNL-OPEN-001` a `IDD-CNL-OPEN-003` ao final deste capítulo.

### 3.3 API REST síncrona Travelex consumida pela Guardline

A API Travelex é consumida pela Guardline para interações com os sistemas internos da Travelex (SOCC, Matera, Change, IB Reais, SAGA/GDAE, NAT, TEDCIP, canais cliente). O inventário completo e a maturidade por família de endpoint estão no Arquivo 2, Capítulo 5.

| Propriedade | Valor |
|---|---|
| Protocolo | HTTP/1.1 ou HTTP/2 sobre TLS 1.3 ou superior (`DEP-TVX-001`, `SEG-TLS-001`) |
| Formato | JSON em `application/json; charset=utf-8` (`DEP-API-001`) |
| Versionamento | Caminho versionado (`DEP-API-001`) |
| Autenticação | mTLS obrigatório (`SEG-MTLS-001`, `DEP-API-006`); camada adicional a acordar em adendo |
| Ecos obrigatórios em resposta | `X-Guardline-Trace-Id`, `X-Guardline-Request-Id` (`DEP-TRC-001`); identificadores próprios da Travelex em campos distintos (`DEP-TRC-004`) |
| Idempotência | `Idempotency-Key` fornecido pela Guardline em escrita com efeito externo (`DEP-API-004`) |
| Rate limiting | Aplicado pela Travelex por credencial (`DEP-API-007`) |
| Erros | Código semântico, mensagem, `request_id` e `trace_id` em payload (`DEP-API-003`) |

Ponto crítico: o contrato completo da API Travelex está em múltiplas fases de maturidade. Os detalhes por família estão no Arquivo 2, Capítulo 5.

### 3.4 Webhooks assíncronos Guardline → Travelex

Webhooks são o canal autoritativo para decisões de ciclo de vida do caso. Toda decisão terminal (ALLOW, REVIEW resolvido, BLOCK) e todo alerta de Re-KYC chega à Travelex por webhook. O inventário completo dos eventos está no Arquivo 2, Capítulo 6.

| Propriedade | Valor |
|---|---|
| Protocolo | HTTPS POST sobre mTLS (`INT-WHK-003`, `SEG-MTLS-001`) |
| Formato | JSON |
| Assinatura | HMAC-SHA256 no header `X-Guardline-Signature` sobre `{timestamp}.{body}` (`SEG-HMC-001`, `SEG-HMC-002`) |
| Timestamp | Header `X-Guardline-Timestamp` (Unix epoch em segundos); janela de tolerância 5 minutos (`SEG-HMC-003`) |
| Campos mínimos do payload | `event`, `execution_id`, `trace_id`, `request_id`, `timestamp`, `data` (`INT-WHK-002`) |
| Garantia de entrega | At-least-once (`INT-WHK-005`) |
| Ordem de entrega | Não garantida; Travelex consolida por estado e `timestamp` (`INT-WHK-006`) |
| Retry | Backoff exponencial com jitter; política padrão backoff inicial 1 minuto, fator 2, jitter até 30%, 12 tentativas ao longo de 24 horas (`INT-WHK-007`) |
| DLQ | Eventos esgotados em retry vão para DLQ com alerta (`INT-WHK-008`) |
| Ack | Travelex responde HTTP 2xx em até 30 segundos (`INT-WHK-010`) |
| Idempotência do receptor | Responsabilidade da Travelex, apoiada em `execution_id` e `request_id` (`DEP-WHK-004`) |

### 3.5 Iframe ONP com PostMessage

O ONP é embedado no frontend da Travelex via iframe, ou acessado por link whitelabel quando aplicável (B2C, Parceiro). A comunicação entre iframe e container usa PostMessage em protocolo documentado. O inventário completo dos eventos está no Arquivo 2, Capítulo 7.

| Propriedade | Valor |
|---|---|
| Protocolo | PostMessage padrão W3C |
| Formato | Objeto JavaScript `{source: "guardline-onboarding", event: string, payload: object}` (`INT-IFR-001`) |
| Validação obrigatória | A Travelex DEVE validar `event.origin` contra `https://{instance}.onp.{env}.guardline.com.br` (`SEG-IFR-005`, `ARQ-ENV-004`) |
| Eventos emitidos pelo ONP | `ready`, `step-changed`, `completed`, `blocked`, `error`, `height-changed` (`INT-IFR-002`) |
| Headers de segurança do ONP | CSP com `frame-ancestors`, Permissions-Policy para câmera e sensores, sem atributo `sandbox` no iframe (`SEG-IFR-001` a `SEG-IFR-004`) |
| Sessão | 24 horas de sessão ativa; 7 dias de validade de link; resumption automático (`SEG-TKN-005` a `SEG-TKN-008`) |
| Inclusão de identificadores | Todo evento DEVE incluir `executionId` e `trace_id` no payload (`INT-IFR-005`) |

### 3.6 Canais cliente operados pela Travelex

E-mail, SMS e WhatsApp são operados pela Travelex, não pela Guardline. O fluxo típico é:

1. Guardline emite evento de ciclo de vida (por exemplo, `onboarding.approved`, `onboarding.pending`, `onboarding.rekyc_reminder`).
2. Travelex recebe o webhook e, em processamento próprio, aciona o canal cliente apropriado.
3. A mensagem ao cliente é produzida pela Travelex com base no idioma registrado na sessão (`CLI-INT-004`).

A Guardline não dispara e-mail, SMS ou WhatsApp diretamente. A responsabilidade de entrega ao cliente é da Travelex, que decide canal, formatação e template. O IDD registra apenas os eventos que disparam a entrega; o conteúdo e o canal exatos são decisões da Travelex.

Ponto de detalhamento: **mensagens genéricas obrigatórias** em cenário anti tipping-off (por exemplo, em BLOCK) são responsabilidade de redação da Travelex, com ciência do DRF sobre a não exposição de motivos (`SEG-LOG-001` do DRNF por analogia, preservando que tipping-off é regra do DRF original).

### 3.7 Interfaces web humanas

CMP e Portal Travelex são superfícies de operação humana. Aparecem no IDD apenas porque são atores em algumas sequências (por exemplo, uma decisão de mesa é disparada por clique humano na CMP e gera um webhook subsequente).

| Superfície | Operadores | Observação |
|---|---|---|
| CMP (Guardline) | Fernanda (Comercial), analistas N1 Cadastro, analistas N1 e N2 PLD, supervisores, gerentes, auditor, administrador | Acessada sob MFA obrigatório (`SEG-MFA-001`), RBAC com papéis distintos (`SEG-RBAC-001`), step-up em ações sensíveis (`SEG-SES-002`) |
| Portal Travelex | Parceiros credenciados | Responsabilidade Travelex; comunicação com Guardline via API Travelex e webhooks |

O IDD trata CMP e Portal Travelex como atores nas sequências do Arquivo 3, sem exigir especificação técnica de suas interfaces web neste documento.

### 3.8 Canais de observabilidade e alerta

Observabilidade, alertas e telemetria técnica estão fora do escopo deste IDD em profundidade. Referências externas:

- Observabilidade técnica (logs, métricas, traces, APM, alertas): DRNF Anexo A.
- Telemetria de produto (dashboard Travelex): DRNF Anexo B.
- Incidente (severidade, prazos, canais): DRNF Anexo G.
- Relatórios regulatórios: DRNF Anexo C.

O IDD referencia esses canais quando uma sequência envolve alerta operacional (por exemplo, DLQ de webhook dispara alerta conforme `INT-WHK-008`).

### 3.9 Pontos de detalhamento neste capítulo

Itens em aberto originados neste capítulo estão consolidados em [`registros/`](../registros/). Os itens `IDD-CNL-OPEN-001` a `IDD-CNL-OPEN-005` figuram em `registros/pendencias.md`; `IDD-CNL-OPEN-002` é referência cruzada ao item `IDD-CTX-OPEN-005` em `registros/incertezas.md`.

### 3.10 Particularidades por canal

Os canais de atendimento (B2C, Comercial, Parceiro) compartilham o mesmo pipeline universal (Steps 1 a 9 do DRF, sequências S1 a S9 do §9 deste IDD), mas divergem em ponto de entrada, visibilidade ao operador, canais de comunicação, obrigatoriedade de biometria facial e alguns comportamentos operacionais. As diferenças são tratadas em dois lugares complementares:

- Requisitos normativos canal-específicos vivem no DRNF Seção 11 (`drnf/secao_11_canais.md`), organizados por área (segurança, integração, dependências Travelex, auditoria, LGPD).
- Instanciações operacionais canal-específicas (persona, journey map, copy, matriz anti tipping-off, stakeholders, whitelabel quando aplicável) vivem em `canais/<canal>/`.

No §9 deste IDD, sequências universais são prefixadas `S1` a `S9`. Variações canal-específicas usam prefixo `S_PAR_*` para Parceiro, `S_B2C_*` para B2C e `S_COM_*` para Comercial, acompanhando a convenção declarada em MANIFESTO §III.2. A relação completa entre sequências universais e canal-específicas aparece em §9 deste arquivo (quando §9 for atualizado) e em §12 do Arquivo 4 (priorização).

Canal Parceiro é o primeiro canal com instanciação completa:

- Instância documental: `canais/parceiro/`, nove artefatos em versão 0.1.
- Requisitos DRNF canal-específicos: `drnf/secao_11_canais.md` §11.2 (15 requisitos).
- Sequências dedicadas: `S_PAR_01`, `S_PAR_02`, `S_PAR_03`, `S_PAR_05`, `S_PAR_07` no Arquivo 3 do IDD.
- Endpoints exclusivos de integração com o Portal do Parceiro: `RF-PTL-002`, `RF-PTL-003`, `RF-PTL-005` (catalogados como endpoints Guardline no Arquivo 2 §4.1); webhooks `RF-PTL-004`, `RF-PTL-006` (catalogados como webhooks canônicos no Arquivo 2 §6).
