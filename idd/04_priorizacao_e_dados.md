# IDD, Arquivo 4: Priorização e dados

**Integration Design Document**
**Projeto de Onboarding Travelex Bank sobre plataforma Guardline**

## Controle do documento

| Campo | Valor |
|---|---|
| Versão | 0.4 |
| Data | 2026-04-17 |
| Status | Em elaboração |
| Autoria | Guardline |

## Histórico de alterações

| Versão | Data | Autor | Alterações |
|---|---|---|---|
| 0.4 | 2026-04-17 | Guardline | Inclusão de `IDD-PRI-005` em §12.3 declarando Parceiro como primeiro canal a ser entregue. Nova §12.5 Priorização por canal, listando artefatos exclusivos do canal Parceiro e suas dependências sobre sequências `S_PAR_*`, endpoints `EP-GL-010` a `EP-GL-012`, DRNF Seção 11 e `canais/parceiro/`. |
| 0.3 | 2026-04-17 | Guardline | Atualização da linha de OPERTVX-1761 na tabela §12.3 Fase 2: existência da API sob revisão arquitetural Travelex, referenciando `IDD-EPT-TVX-OPEN-003` em `registros/incertezas.md`. |
| 0.2 | 2026-04-17 | Guardline | Centralização de pendências em `registros/`. Tabelas "Pontos de detalhamento" em §12.4 e §13.6 substituídas por ponteiros. §14 (lista mestre consolidada, subseções 14.1, 14.2, 14.3) foi reduzida a ponteiro à pasta `registros/`, onde o conteúdo vive de forma viva e segmentada. Decisão D-001 em `registros/decisoes.md` fecha `IDD-PRI-OPEN-001` (ordenação Matera/SOCC/IB é decisão interna Travelex). |
| 0.1 | 2026-04-17 | Guardline | Versão inicial. |

---

## 12. Grafo de dependências entre integrações

As integrações do projeto não são independentes. Umas dependem das outras no nível funcional (um fluxo só faz sentido se o outro estiver operando) e no nível de implementação (um endpoint não pode ser usado antes do outro estar pronto). Este capítulo documenta o grafo de dependências e deriva uma ordem sugerida de implementação em fases.

A análise parte dos dez tickets Jira do épico OPERTVX-1760 e das integrações adicionais identificadas no inventário (Capítulo 5 do Arquivo 2). Ordem de implementação é **sugestão conservadora** baseada em dependências funcionais observáveis. A definição final cabe à Travelex em alinhamento conjunto.

### 12.1 Grafo de dependências

```mermaid
flowchart TB
    subgraph FUND[Fundações críticas, Fase 1]
        BCP[OPERTVX-1765<br/>BC Protege+]
        BAD[OPERTVX-1777<br/>BadGuys]
        SOCC_Q[SOCC consulta<br/>EP-TVX-001]
    end

    subgraph ORCH[Orquestração inicial, Fase 2]
        VER[OPERTVX-1762<br/>Verificação inicial de documento]
        CEP[OPERTVX-1763<br/>CEP]
        PAR[OPERTVX-1761<br/>Validação parceiros e comerciais]
        DOC[OPERTVX-1764<br/>Armazenamento de documentos]
    end

    subgraph CORE[Ciclo de vida de conta, Fase 3]
        MAT_Q[OPERTVX-1767<br/>Matera consulta]
        MAT_O[RF-API-006<br/>Matera abertura]
        MAT_E[OPERTVX-1768<br/>Matera encerramento + SOCC + Change]
        SOCC_R[RF-API-005<br/>SOCC registro]
    end

    subgraph SAGA_FASE[VDO e IB, Fase 4]
        SAGA[SAGA GDAE<br/>VDO]
        IB_PF[OPERTVX-1771<br/>IB PF, bloqueado]
        IB_PJ[OPERTVX-1772<br/>IB PJ, fora do lote]
    end

    subgraph ALT[Fluxos alternativos, Fase 5]
        NC[OPERTVX-1769<br/>Não correntista TEDCIP]
        NAT[NAT<br/>procedimento ADM]
    end

    subgraph ABRT[Encerramento e Re-KYC, Fase 6]
        ENC[Encerramento<br/>consolidação]
        REK[Re-KYC<br/>monitoramento e bloqueio]
    end

    subgraph OPEN[Pendentes de priorização, a definir]
        RAIZ[Raiz CNPJ<br/>sem story]
        GG[GoodGuys SOCC<br/>a definir]
        RF[Receita Federal<br/>rota indefinida]
        CH[Canais cliente<br/>política pendente]
        LGPD[API LGPD<br/>detalhamento]
    end

    BCP --> VER
    BAD --> VER
    SOCC_Q --> VER
    VER --> CEP
    VER --> PAR
    VER --> DOC
    MAT_Q --> MAT_E
    SOCC_R --> MAT_O
    MAT_O --> IB_PF
    MAT_O --> IB_PJ
    SAGA --> MAT_O
    NC --> IB_PF
    NAT --> MAT_O
    ENC -.-> MAT_E
    REK -.-> SOCC_R
```

Leitura do grafo:

- Setas sólidas indicam dependência funcional direta.
- Setas tracejadas indicam dependência operacional (o fluxo requer que os endpoints já existam).
- Grupos representam fases de implementação sugeridas (12.2).

### 12.2 Fases sugeridas de implementação

A ordem abaixo é a proposta conservadora da Guardline, válida para discussão conjunta. Cada fase tem um conjunto mínimo viável que permite ativação do conjunto seguinte.

#### Fase 1: Fundações críticas

Sem essas três, o Step 2 de KYC Básico não opera e nenhum fluxo de onboarding é possível.

| Item | Ticket | Maturidade | Dependências |
|---|---|---|---|
| Integração Guardline ↔ BC Protege+ via Travelex JD | OPERTVX-1765 | Proposto (rota em I-02) | Nenhuma |
| API Blacklist BadGuys | OPERTVX-1777 | Em Revisão | Nenhuma |
| SOCC consulta | derivada | Proposto | Nenhuma |

#### Fase 2: Orquestração do onboarding inicial

Com as fundações, a verificação inicial orquestra as chamadas e o fluxo do cliente no iframe se viabiliza. Os endpoints de CEP, documentos e parceiros aparecem aqui porque o cliente preenche formulários que os utilizam.

| Item | Ticket | Maturidade | Dependências |
|---|---|---|---|
| API de verificação inicial de documento | OPERTVX-1762 | Proposto (timeout total em I-19) | Fase 1 |
| API de consulta CEP | OPERTVX-1763 | Proposto (escolha entre ViaCEP e Correios pendente) | Nenhuma |
| API de validação de parceiros e comerciais | OPERTVX-1761 | Em Revisão (existência da API sob revisão arquitetural Travelex, `registros/incertezas.md` IDD-EPT-TVX-OPEN-003) | Nenhuma |
| API de armazenamento de documentos | OPERTVX-1764 | Em Revisão | Nenhuma |

#### Fase 3: Ciclo de vida de conta

Com a decisão do motor funcionando, é necessário executar a cadeia pós-aprovação. Registro no SOCC, abertura de conta Matera e encerramento são o núcleo dessa cadeia.

| Item | Ticket | Maturidade | Dependências |
|---|---|---|---|
| SOCC registro (RF-API-005) | sem ticket | Proposto | Fase 2 |
| Matera consulta | OPERTVX-1767 | Em Revisão | Nenhuma |
| Matera abertura (RF-API-006) | sem ticket | Proposto | SOCC registro |
| Matera encerramento + sincronização SOCC e Change | OPERTVX-1768 | Em Revisão | Matera consulta |

#### Fase 4: VDO e IB

VDO é pré-requisito de ativação de conta. IB é pós-abertura. Em rigor, SAGA/GDAE para VDO é pré-requisito de Matera abertura no caminho padrão. No grafo, SAGA aparece alimentando Matera abertura.

| Item | Ticket | Maturidade | Dependências |
|---|---|---|---|
| Cálculo de VDO via SAGA/GDAE | sem ticket | Proposto | Fase 3 |
| Liberação de IB Reais PF | OPERTVX-1771 | Proposto, Bloqueado (ticket vazio) | Matera abertura |
| Liberação de IB Reais PJ | OPERTVX-1772 | Proposto, Bloqueado (fora do lote) | Matera abertura |

#### Fase 5: Fluxos alternativos

Não correntistas seguem rota distinta (TEDCIP em Change, sem Matera). Contas ADM envolvem procedimento NAT.

| Item | Ticket | Maturidade | Dependências |
|---|---|---|---|
| Onboarding para cliente não correntista (TEDCIP) | OPERTVX-1769 | Em Revisão | SOCC registro |
| Procedimento NAT para conta ADM | sem ticket | Proposto | SOCC registro |

#### Fase 6: Encerramento e Re-KYC

Com onboarding funcionando, o ciclo de vida completa-se com o tratamento dos fluxos de saída e de renovação.

| Item | Ticket | Maturidade | Dependências |
|---|---|---|---|
| Consolidação do fluxo de encerramento | OPERTVX-1768 + logic Guardline | Em Revisão | Fase 3 |
| Re-KYC monitoramento e bloqueio por expiração | sem ticket dedicado | Proposto | Fase 3 |

#### Pendentes de priorização

Os itens abaixo não entraram nas seis fases por falta de definição. Entram na priorização quando houver formalização.

| Item | Referência | Ação esperada |
|---|---|---|
| Raiz CNPJ (verificação matriz versus filial) | DRNF Anexo H-13 | Travelex criar story Jira |
| GoodGuys SOCC | DRNF Anexo H-12 | Travelex formalizar integração e critério de ativação |
| Rota exata Receita Federal | DRNF Anexo H-04 | Guardline e Travelex alinhar em adendo |
| Política de canais cliente | DRNF Anexo H-17 | Travelex formalizar política por evento e idioma |
| API LGPD dedicada, detalhe | DRNF Anexo H-19, `EP-GL-008` | Guardline formalizar contrato |

### 12.3 Princípios normativos de priorização

| ID | Princípio | Nível |
|---|---|---|
| IDD-PRI-001 | A entrega em produção NÃO DEVE ocorrer antes da conclusão de todas as integrações da Fase 1, sem exceção. | MUST |
| IDD-PRI-002 | Itens da Fase 3 (ciclo de vida de conta) que dependem de contratos a definir (RF-API-005, RF-API-006) DEVEM ser formalizados em adendo antes de implementação. | MUST |
| IDD-PRI-003 | Desbloqueio de OPERTVX-1771 e OPERTVX-1772 (IB Reais PF e PJ) é pré-requisito para ativação de Fase 4. Enquanto permanecerem bloqueados, o caminho completo de ativação de cliente correntista NÃO é viável. | MUST |
| IDD-PRI-004 | A ordem das fases pode ser ajustada conjuntamente entre Guardline e Travelex, desde que preservadas as dependências funcionais explícitas no grafo da §12.1. | MAY |
| IDD-PRI-005 | O canal Parceiro é o primeiro canal a ser entregue em produção. As sequências `S_PAR_01` a `S_PAR_07` do Arquivo 3 e os endpoints `EP-GL-010` a `EP-GL-012` do Arquivo 2 DEVEM estar homologados antes do go-live. Canais B2C e Comercial entram em fases subsequentes, reutilizando ≈70% do trabalho produzido para o Parceiro. | MUST |

### 12.5 Priorização por canal

O canal Parceiro é o único canal em preparação para primeira entrega e concentra a maioria dos artefatos específicos. A tabela abaixo mostra os itens exclusivos do canal e suas dependências.

| Item | Arquivo | Dependência |
|---|---|---|
| Sequência `S_PAR_01` (iframe direto) | `idd/03_sequencias_orquestracao_e_erros.md` §9.10 | `EP-GL-002`, `EP-GL-011`, webhook `WH-001` |
| Sequência `S_PAR_02` (link whitelabel) | §9.11 | `EP-GL-010`, `EP-GL-002`, biometria facial iProov, `DEP-PTL-002` |
| Sequência `S_PAR_03` (pendência) | §9.12 | `WH-005`, `EP-GL-012` |
| Sequência `S_PAR_05` (Re-KYC) | §9.13 | `WH-007`, `WH-009`, SOCC Consulta (OPERTVX-1776) |
| Sequência `S_PAR_07` (encerramento) | §9.14 | `OPERTVX-ENC-01` (endpoint único), `WH-010` |
| Endpoints `EP-GL-010` a `EP-GL-012` | `idd/02_endpoints_e_eventos.md` §4.1 | Implementação Guardline |
| Requisitos DRNF §11.2 | `drnf/secao_11_canais.md` | Adendo de homologação |
| Artefatos `canais/parceiro/*` | `canais/parceiro/` | Ciclo de aprovação bilateral |

### 12.4 Pontos de detalhamento em priorização

`IDD-PRI-OPEN-001` foi fechado em 2026-04-17 pela decisão D-001 em [`registros/decisoes.md`](../registros/decisoes.md) (ordenação é decisão interna Travelex). `IDD-PRI-OPEN-002` permanece em [`registros/pendencias.md`](../registros/pendencias.md).

---

## 13. Fluxos de dados principais

Este capítulo rastreia como os identificadores e dados críticos fluem entre os sistemas ao longo do ciclo de vida do onboarding. O foco é nos elementos que atravessam fronteira e precisam de tratamento consistente em todos os pontos.

### 13.1 Identificadores universais

Três identificadores são inegociáveis em todo fluxo e aparecem em todas as superfícies (API síncrona, webhook, iframe, logs).

| Identificador | Gerado por | Propagado onde | Referência DRNF |
|---|---|---|---|
| `execution_id` | Guardline, em `POST /api/v1/onboarding/sessions` | Toda chamada à API Guardline, todo webhook, todo evento PostMessage, todo Dossiê, toda trilha de auditoria | `§1.6` glossário, `INT-TRC-002` |
| `trace_id` | Guardline, no momento da criação da execução | Headers de resposta da API Guardline, headers de request da API Travelex, payload de webhook, evento PostMessage, logs estruturados, spans OpenTelemetry | `INT-TRC-002` a `INT-TRC-008`, `DEP-TRC-001` a `DEP-TRC-005` |
| `request_id` | Guardline ou cliente (se o cliente enviar `X-Request-Id`) | Headers de resposta, payload de webhook, logs, spans | `INT-TRC-001`, `DEP-TRC-001` |

### 13.2 Elementos de dado que atravessam fronteira

A tabela abaixo lista os principais elementos de dado e onde aparecem. Serve como insumo à formalização de contratos OpenAPI e ao mapeamento de mascaramento (DRNF `SEG-LOG-001`).

| Elemento | Fonte | Destinos | Sensibilidade | Mascaramento em logs |
|---|---|---|---|---|
| CPF ou CNPJ | Cliente via ONP; Travelex em pré-preenchimento | Motor FPP, bureaux, SOCC, Matera, Dossiê | PII sensível | Obrigatório (`SEG-LOG-001`); padrão em Anexo K |
| Nome completo | Cliente ou SERPRO | Motor FPP, Dossiê, canais cliente | PII sensível | Obrigatório |
| Data de nascimento | Cliente ou SERPRO | Motor FPP, Dossiê | PII sensível | Obrigatório |
| Endereço (CEP + completo) | ViaCEP/Correios + cliente | Motor FPP, SOCC | PII sensível | Obrigatório |
| Telefone | Cliente | Motor FPP, canais cliente | PII sensível, formato E.164 em APIs | Obrigatório |
| E-mail | Cliente | Motor FPP, canais cliente | PII sensível | Obrigatório |
| Documento de identidade (RG ou CNH ou Passaporte) | Upload do cliente via ONP | OCR IA, Dossiê, Travelex armazenamento | PII sensível | Imagem cifrada; nunca em log |
| Comprovantes (endereço, renda) | Upload do cliente | OCR IA, Dossiê | PII sensível | Imagem cifrada |
| Documentos societários (contrato social, ata, procuração) | Upload em PJ | OCR IA (tipificação, extração de firmas), Dossiê | PII sensível | Imagem cifrada |
| Biometria capturada (frames de liveness e facematch) | ONP | Provedor de biometria (processamento), Guardline retém evidência (frames selecionados); templates vivos permanecem no provedor (`LGP-ARM-002`) | Dado sensível LGPD art. 5º II | Nunca em log; acesso restrito |
| Resultado de bureau (PEP, sanções, mídias, R6, Nethone) | Bureaux | Motor FPP, Dossiê | Risco regulatório | Não expor em webhook detalhado; disponível em Dossiê a compliance |
| Score final e scores por stage | Motor FPP | Dossiê, mesa CMP, trilha imutável | Interno; não exposto em webhook cliente | Acessível por papel autorizado |
| Decisão (ALLOW, REVIEW, BLOCK) | Motor FPP ou mesa | Webhook, Dossiê | Pública (para Travelex) | Presente em webhook |
| Motivos de REVIEW ou BLOCK | Motor FPP ou mesa | Dossiê, trilha interna | Interno; NÃO expor ao cliente final | Mensagem genérica ao cliente |
| VDO (limite operacional) | SAGA/GDAE ou N2 PLD manual (VOSTRO) | Matera, IB, Dossiê | Operacional | Acessível a analistas e Travelex |
| `dossier_id` e hash SHA-256 do Dossiê | Guardline | Webhook, trilha imutável | Referência | Presente em webhook |
| Consentimentos (LGPD, PLD, Risco Cambial, FATCA/CRS) | Cliente via opt-in | Dossiê, trilha | Auditável | `LGP-BSL-005`: timestamp + hash + IP + geoloc |

### 13.3 Fluxo canônico do `execution_id` e do `trace_id`

Sequência simplificada para ilustrar propagação.

```mermaid
flowchart LR
    TVX1[Travelex cria sessão]
    GLAPI1[Guardline gera<br/>execution_id + trace_id]
    TVX2[Travelex recebe<br/>execution_id + embed_url]
    ONP1[ONP inclui trace_id<br/>em todo PostMessage]
    GLFPP1[Motor FPP propaga<br/>trace_id em chamada a bureau]
    BUR1[Bureau ecoa em resposta<br/>e em logs]
    WHK1[Webhook inclui<br/>execution_id + trace_id + request_id]
    TVX3[Travelex eco em logs<br/>e em chamadas internas]
    DOS1[Dossiê PDF referencia<br/>execution_id + trace_id]
    LOG1[Logs Guardline<br/>todos correlacionados]
    LOG2[Logs Travelex<br/>todos correlacionados]

    TVX1 --> GLAPI1 --> TVX2
    GLAPI1 --> ONP1
    GLAPI1 --> GLFPP1 --> BUR1
    GLFPP1 --> WHK1 --> TVX3
    GLAPI1 --> DOS1
    GLFPP1 --> LOG1
    TVX3 --> LOG2
```

Qualquer ruptura dessa cadeia (um bureau que não ecoa, a Travelex que não repropaga, um log que não inclui) compromete a observabilidade ponta a ponta. O DRNF e o IDD são explícitos em exigir a propagação simétrica (`INT-TRC-005`, `DEP-TRC-001` a `DEP-TRC-005`).

### 13.4 Ciclo de vida do Dossiê PDF

| Evento | Dossiê | Hash |
|---|---|---|
| Decisão automática ALLOW ou BLOCK do motor | Versão 1 gerada | SHA-256 calculado, registrado em trilha |
| Decisão em mesa (aprovação, reprovação) | Versão 2 gerada, com informações de mesa adicionadas | Novo hash, preserva referência ao hash da versão 1 |
| Re-KYC aprovado | Versão N+1 gerada com dados atualizados | Novo hash, cadeia preservada |
| Reclassificação de score por analista com impacto no Dossiê | Versão N+1 gerada | Novo hash, cadeia preservada |
| Encerramento (qualquer motivo) | Versão final gerada com evidências de encerramento | Novo hash; selada |

Cada versão é imutável após geração (`AUD-DOS-002`). A cadeia de versões permite reconstituição histórica (`GOV-REP-001`).

### 13.5 Princípios normativos em dados

| ID | Princípio | Nível |
|---|---|---|
| IDD-DAT-001 | `execution_id`, `trace_id` e `request_id` DEVEM estar presentes em toda comunicação cross-boundary (API, webhook, iframe) sem exceção. | MUST |
| IDD-DAT-002 | Dados sensíveis LGPD (biometria, CPF, CNPJ, documentos, scores individuais) NÃO DEVEM aparecer em logs sem mascaramento (`SEG-LOG-001`). | MUST |
| IDD-DAT-003 | O `dossier_id` e seu hash DEVEM ser referenciados em toda decisão final (ALLOW, REJECTED, BLOCKED) emitida por webhook. | MUST |
| IDD-DAT-004 | Consultas de leitura a dados cadastrais por parte da Travelex após a aprovação DEVEM usar endpoints dedicados da API Guardline ou consultar o próprio SOCC, sem acessar diretamente bases da Guardline fora do contrato. | MUST |
| IDD-DAT-005 | Mudanças cadastrais após aprovação DEVEM seguir o fluxo de Re-KYC (`LGP-DIR-003`), sem alteração ad-hoc fora do pipeline. | MUST |

### 13.6 Pontos de detalhamento em dados

`IDD-DAT-OPEN-001` (esquemas OpenAPI) em [`registros/aprofundamentos.md`](../registros/aprofundamentos.md); `IDD-DAT-OPEN-002`, `IDD-DAT-OPEN-003` e `IDD-DAT-OPEN-004` em [`registros/pendencias.md`](../registros/pendencias.md).

---

## 14. Lista mestre consolidada de pontos de detalhamento

Este capítulo foi migrado para a pasta [`registros/`](../registros/) na raiz do repositório, onde a consolidação é feita de forma segmentada por tipo (pendências, contradições, incertezas, aprofundamentos) e, dentro de cada tipo, por artefato de origem (DRNF, IDD). Decisões tomadas ficam em [`registros/decisoes.md`](../registros/decisoes.md). Os IDs `IDD-*-OPEN-*` permanecem endereçáveis por busca direta nos arquivos de `registros/`.

Para a convenção completa, consulte [`registros/README.md`](../registros/README.md).

