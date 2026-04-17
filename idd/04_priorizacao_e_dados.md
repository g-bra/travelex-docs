# IDD, Arquivo 4: Priorização e dados

**Integration Design Document**
**Projeto de Onboarding Travelex Bank sobre plataforma Guardline**

## Controle do documento

| Campo | Valor |
|---|---|
| Versão | 0.1 |
| Data | 2026-04-17 |
| Status | Em elaboração |
| Autoria | Guardline |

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
| API de validação de parceiros e comerciais | OPERTVX-1761 | Em Revisão | Nenhuma |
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

### 12.4 Pontos de detalhamento em priorização

| ID | Descrição | Natureza | Referência |
|---|---|---|---|
| IDD-PRI-OPEN-001 | Ordenação exata entre Matera abertura, SOCC registro e IB liberação na cadeia pós-aprovação. Afeta implementação da Travelex mais do que da Guardline, mas precisa estar acordada. | Proposto | `IDD-CTX-OPEN-001`, `IDD-ORC-OPEN-001` |
| IDD-PRI-OPEN-002 | Critério de go-live: quais fases DEVEM estar completas para primeiro cliente em produção. Proposta conservadora: Fases 1, 2, 3 completas; Fase 4 suficiente para um perfil (PF ou PJ) em pelo menos um tipo de conta; Fases 5 e 6 podem seguir posteriormente com clientes existentes não afetados. | Proposto | Decisão conjunta |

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

| ID | Descrição | Natureza | Referência |
|---|---|---|---|
| IDD-DAT-OPEN-001 | Esquema detalhado dos campos `data` de cada evento de webhook. Formalização em OpenAPI. | Em Revisão | `IDD-EVT-OPEN-001` |
| IDD-DAT-OPEN-002 | Regras de mascaramento por tipo de campo em logs e relatórios. | Proposto | DRNF Anexo K, Anexo H-27, J-05 |
| IDD-DAT-OPEN-003 | Política de exportação de Dossiê para a Travelex: sob demanda, em lote, em eventos específicos. | Proposto | DRNF `LGP-DOS-002`, `LGP-DOS-003` |
| IDD-DAT-OPEN-004 | Estrutura JSON estruturada que acompanha o Dossiê PDF, com os mesmos dados em formato consumível. | Proposto | DRNF `LGP-DOS-002` |

---

## 14. Lista mestre consolidada de pontos de detalhamento

Este capítulo consolida, em único lugar, todos os pontos de detalhamento levantados ao longo dos quatro arquivos do IDD. Serve de checklist de trabalho conjunto entre Guardline e Travelex. Cada entrada referencia o ponto no arquivo de origem e cita os anexos relevantes do DRNF.

### 14.1 Tabela consolidada

| ID | Arquivo | Descrição curta | Natureza | Referência DRNF |
|---|---|---|---|---|
| IDD-CTX-OPEN-001 | 1 | Orquestração da cadeia pós-aprovação Travelex | Proposto | Anexo H-01 |
| IDD-CTX-OPEN-002 | 1 | Rota do BC Protege+ (via Travelex JD ou direta) | Proposto | Anexo I-02, H-09 |
| IDD-CTX-OPEN-003 | 1 | Rota da Receita Federal | Proposto | Anexo H-04 |
| IDD-CTX-OPEN-004 | 1 | Integração Raiz CNPJ sem story criada | Proposto, Bloqueado | Anexo H-13 |
| IDD-CTX-OPEN-005 | 1 | Gateway único versus múltiplos endpoints de webhook na Travelex | Proposto | Anexo H-25 |
| IDD-CNL-OPEN-001 | 1 | Camada adicional de autenticação na API Travelex | Proposto | Anexo H-09, J-08 |
| IDD-CNL-OPEN-002 | 1 | Arquitetura de endpoints de webhook na Travelex | Proposto | Anexo H-25 |
| IDD-CNL-OPEN-003 | 1 | Mecanismo do endpoint de ack | Em Revisão | `INT-WHK-010`, `DEP-WHK-003` |
| IDD-CNL-OPEN-004 | 1 | Política de disparo de canais cliente por evento | Proposto | Anexo H-17, `DEP-OPR-005` |
| IDD-CNL-OPEN-005 | 1 | Redação de mensagens genéricas anti tipping-off | Proposto | Anexo H-17 |
| IDD-EPT-GL-OPEN-001 | 2 | Payload completo da API LGPD | Em Revisão | Anexo H-19, `LGP-DIR-001..008` |
| IDD-EPT-GL-OPEN-002 | 2 | Endpoints administrativos adicionais Guardline | Fora de escopo | Documento operacional separado |
| IDD-EPT-TVX-OPEN-001 | 2 | Contratos completos dos 9 endpoints Travelex em parcial | Proposto | Anexo H-01, H-06, H-07, H-09, J-07, J-08 |
| IDD-EPT-TVX-OPEN-002 | 2 | Desbloqueio dos 3 endpoints em estado Proposto, Bloqueado (IB PF, IB PJ, Raiz CNPJ) | Proposto, Bloqueado | Anexo H-10, H-11, H-13 |
| IDD-EPT-TVX-OPEN-003 | 2 | Natureza do procedimento NAT | Proposto | Anexo H-07 |
| IDD-EPT-TVX-OPEN-004 | 2 | Rota do BC Protege+ | Proposto | Anexo I-02 |
| IDD-EPT-TVX-OPEN-005 | 2 | Rota da Receita Federal | Proposto | Anexo H-04 |
| IDD-EPT-TVX-OPEN-006 | 2 | Compensação em falha de cadeia pós-aprovação | Em Revisão | `DEP-FBK-007` |
| IDD-EPT-TVX-OPEN-007 | 2 | Política de disparo de canais cliente | Proposto | `IDD-CNL-OPEN-004` |
| IDD-EVT-OPEN-001 | 2 | Esquemas exatos do campo `data` por evento | Em Revisão | Formalização em OpenAPI |
| IDD-EVT-OPEN-002 | 2 | Eventos adicionais potencialmente necessários | Proposto | Decisão conjunta |
| IDD-EVT-OPEN-003 | 2 | Semântica de `onboarding.completed` | Em Revisão | `INT-IFR-003`, `INT-WHK-004` |
| IDD-EVT-OPEN-004 | 2 | `secure_link_url` em `onboarding.pending` | Proposto | Anexo H-25 |
| IDD-EVT-OPEN-005 | 2 | Evento dedicado por motivo de encerramento | Proposto | DRF Encerramento |
| IDD-EVT-PM-OPEN-001 | 2 | Evento PostMessage `language-changed` | Proposto | `CLI-INT-003` |
| IDD-EVT-PM-OPEN-002 | 2 | Política em eventos PostMessage duplicados | Em Revisão | Guia de integração futuro |
| IDD-BUR-OPEN-001 | 2 | Rotas exatas de BC Protege+ e Receita Federal | Proposto | `IDD-CTX-OPEN-002`, `IDD-CTX-OPEN-003` |
| IDD-BUR-OPEN-002 | 2 | Valores numéricos de timeout, retries e backoff por bureau | Em Revisão | `DEP-FBK-001`, Anexo J-09 |
| IDD-BUR-OPEN-003 | 2 | Ativação e critérios do workflow permissivo GoodGuys | Proposto | Anexo H-12 |
| IDD-BUR-OPEN-004 | 2 | Cadência de refresh de listas restritivas | Proposto | Anexo H-14 |
| IDD-SEQ-S1-OPEN-001 | 3 | Ordem exata da cadeia pós-aprovação Travelex | Proposto | `IDD-CTX-OPEN-001` |
| IDD-SEQ-S1-OPEN-002 | 3 | Rota do BC Protege+ | Proposto | `IDD-CTX-OPEN-002` |
| IDD-SEQ-S1-OPEN-003 | 3 | Rota da Receita Federal | Proposto | `IDD-CTX-OPEN-003` |
| IDD-SEQ-S1-OPEN-004 | 3 | Tratamento de ABA FATCA em cliente estrangeiro | Proposto | DRF Step 5 |
| IDD-SEQ-S1-OPEN-005 | 3 | Tratamento de falha em cadeia pós-aprovação | Proposto | `DEP-FBK-007` |
| IDD-SEQ-S2-OPEN-001 | 3 | Critério de `onboarding.blocked` versus `onboarding.rejected` | Proposto | `IDD-EVT-OPEN-002` |
| IDD-SEQ-S2-OPEN-002 | 3 | Período de carência após BLOCK | Proposto | Anexo H-17 |
| IDD-SEQ-S2-OPEN-003 | 3 | Conteúdo da mensagem genérica em BLOCK | Proposto | `IDD-CNL-OPEN-005` |
| IDD-SEQ-S3-OPEN-001 | 3 | Protocolo de decisão em múltiplas filas simultâneas | Em Revisão | DRF Step 6 |
| IDD-SEQ-S3-OPEN-002 | 3 | Webhooks intermediários em reclassificações | Proposto | `AUD-LOG-003` |
| IDD-SEQ-S3-OPEN-003 | 3 | Alertas proativos por SLA de mesa | Proposto | Anexo G |
| IDD-SEQ-S4-OPEN-001 | 3 | Geração do `secure_link_url` | Proposto | `IDD-EVT-OPEN-004` |
| IDD-SEQ-S4-OPEN-002 | 3 | Prazos default por tipo de pendência | Proposto | Anexo H-15 |
| IDD-SEQ-S4-OPEN-003 | 3 | Arquivamento automático em não resposta | Proposto | `IDD-EVT-OPEN-002` |
| IDD-SEQ-S5-OPEN-001 | 3 | Semântica de `actionType: UPDATE` | Proposto | `EP-GL-002` |
| IDD-SEQ-S5-OPEN-002 | 3 | Escalonamento de canal por nível de alerta | Proposto | `IDD-CNL-OPEN-004` |
| IDD-SEQ-S5-OPEN-003 | 3 | Comunicação a parceiro ou comercial em ausência de Re-KYC | Proposto | DRF Step 8 |
| IDD-SEQ-S6-OPEN-001 | 3 | Endpoint Guardline para registro de bloqueio por Diretoria | Proposto | DRF Step 8 |
| IDD-SEQ-S6-OPEN-002 | 3 | SLA de aprovação da Diretoria Travelex | Proposto | `DEP-OPR-002` |
| IDD-SEQ-S6-OPEN-003 | 3 | Mecânica de desbloqueio pós-Re-KYC | Proposto | `INT-WHK-004` |
| IDD-SEQ-S6-OPEN-004 | 3 | Política em caso de bloqueio prolongado | Proposto | DRF Encerramento |
| IDD-SEQ-S7-OPEN-001 | 3 | Endpoint Guardline para encerramento voluntário | Proposto | DRF Encerramento |
| IDD-SEQ-S7-OPEN-002 | 3 | Propagação interna Travelex em encerramento | Proposto | OPERTVX-1768 |
| IDD-SEQ-S7-OPEN-003 | 3 | Pendência identificada por N1 em encerramento | Proposto | DRF Encerramento |
| IDD-SEQ-S8-OPEN-001 | 3 | Gatilhos automáticos do motor para encerramento compulsório | Proposto | `DSP-REF-002` |
| IDD-SEQ-S8-OPEN-002 | 3 | Evento dedicado para abertura de caso compulsório | Proposto | `IDD-EVT-OPEN-002` |
| IDD-SEQ-S8-OPEN-003 | 3 | Redação da mensagem genérica em compulsório | Proposto | `IDD-CNL-OPEN-005` |
| IDD-SEQ-S9-OPEN-001 | 3 | Critério de inatividade para desinteresse comercial | Proposto | Anexo H-08 |
| IDD-SEQ-S9-OPEN-002 | 3 | Fluxo de UI na CMP para solicitação | Em Revisão | DRF Encerramento |
| IDD-SEQ-S9-OPEN-003 | 3 | Conteúdo da mensagem em desinteresse | Proposto | `IDD-CNL-OPEN-005` |
| IDD-ORC-OPEN-001 | 3 | Formalização da orquestração pós-aprovação | Proposto | `IDD-CTX-OPEN-001` |
| IDD-ORC-OPEN-002 | 3 | Evento dedicado `onboarding.closure_initiated` | Proposto | `IDD-SEQ-S8-OPEN-002` |
| IDD-ERR-OPEN-001 | 3 | Parâmetros numéricos de retry e circuit breaker | Em Revisão | `DEP-FBK-001`, Anexo J-09 |
| IDD-ERR-OPEN-002 | 3 | Compensação em falha de cadeia pós-aprovação | Proposto | `IDD-SEQ-S1-OPEN-005` |
| IDD-ERR-OPEN-003 | 3 | Interface de reprocessamento de DLQ | Em Revisão | `INT-WHK-009` |
| IDD-PRI-OPEN-001 | 4 | Ordenação exata entre Matera abertura, SOCC registro e IB | Proposto | `IDD-CTX-OPEN-001` |
| IDD-PRI-OPEN-002 | 4 | Critério de go-live por fase | Proposto | Decisão conjunta |
| IDD-DAT-OPEN-001 | 4 | Esquemas detalhados de `data` por webhook | Em Revisão | `IDD-EVT-OPEN-001` |
| IDD-DAT-OPEN-002 | 4 | Regras de mascaramento por tipo de campo | Proposto | Anexo H-27, J-05 |
| IDD-DAT-OPEN-003 | 4 | Política de exportação de Dossiê | Proposto | `LGP-DOS-002`, `LGP-DOS-003` |
| IDD-DAT-OPEN-004 | 4 | JSON estruturado acompanhando Dossiê PDF | Proposto | `LGP-DOS-002` |

### 14.2 Agregação por classificação

| Estado | Quantidade |
|---|---|
| Em Revisão | 16 |
| Proposto | 52 |
| Proposto, Bloqueado | 2 |
| Fora de escopo do IDD | 1 |

A soma dá 71 itens, conforme a tabela em 14.1. A distribuição reflete a aplicação da política de atribuição de estado de `§1.4.3` do Arquivo 1: items de origem Guardline e items de fronteira com autoridade estrutural Guardline foram classificados como Em Revisão; todos os demais, como Proposto. Nenhum item foi classificado como Homologado nesta versão.

### 14.3 Próximos passos sugeridos

A partir desta consolidação, a sugestão prática é:

1. Revisar a tabela em reunião conjunta Guardline e Travelex, começando pelos itens marcados Proposto, Bloqueado, que são os de maior risco ao cronograma (OPERTVX-1771, OPERTVX-1772, Raiz CNPJ e derivados).
2. Resolver os itens em Proposto diretamente vinculados à cadeia pós-aprovação (`IDD-CTX-OPEN-001`, `IDD-ORC-OPEN-001`, `IDD-SEQ-S1-OPEN-001`), que são pré-requisito para o go-live conforme `IDD-PRI-002`.
3. Formalizar contratos OpenAPI para os endpoints consolidados no Capítulo 5 do Arquivo 2, começando pela Fase 1 do grafo (§12.2), permitindo a elevação desses itens de Proposto para Em Revisão e subsequentemente a Homologado após adendo.
4. Preencher os endpoints Travelex em Proposto com contratos acordados em adendo, cobrindo minimamente a Fase 3.
5. Revisar este IDD mensalmente em conjunto com DRNF e DRF, promovendo itens de Proposto para Em Revisão conforme discussão bilateral avança, e de Em Revisão para Homologado conforme adendos forem assinados.

Nenhuma medida agregada de "prontidão global" é oferecida nesta versão por princípio de ceticismo: nenhum item está Homologado, e a elevação de estado exige validação bilateral evidente em documento. O progresso é mensurável pela contagem de itens em cada estado, acompanhada em revisão mensal.
