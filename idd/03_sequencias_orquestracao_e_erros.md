# IDD, Arquivo 3: Sequências, orquestração e erros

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

## 9. Sequências canônicas

Cada subseção deste capítulo descreve um cenário end-to-end do sistema, com diagrama Mermaid, passos numerados, atores envolvidos e pontos de detalhamento ainda em aberto. Os diagramas são **conservadores**: onde a ordem interna de um subsistema Travelex não está explicitamente definida, o diagrama mostra um bloco consolidado com anotação `Ordem a confirmar com Travelex` e o ponto é listado como TBD.

Convenções dos diagramas:

- `TVX` representa o backend da Travelex como cliente da API Guardline e receptor de webhook.
- `GLAPI` é a API Guardline.
- `GLFPP` é o motor FPP.
- `GLCMP` é a CMP da Guardline com operadores humanos.
- `GLWHK` é o emissor de webhook Guardline.
- `ONP` é o iframe do ONP.
- `CLI` é o cliente final.
- `BUR` é o agregado de bureaux externos (BigData, PH3A, DataRuder, Nethone, sanções).
- `TVXSYS` é o agregado de sistemas internos Travelex (SOCC, Matera, Change, IB, NAT, TEDCIP, canais cliente).
- `SAGA` é SAGA/GDAE consumido pela Guardline para VDO não VOSTRO.
- `BCP` é BC Protege+, via Travelex JD conforme DRF Step 2.

As subseções seguem a ordem dos nove cenários canônicos identificados na revisão.

### 9.1 Sequência S1, onboarding B2C com decisão ALLOW automática

Cenário: Cliente PF Brasileiro acessa o site da Travelex, inicia onboarding, preenche todas as etapas, biometria passa com score acima do limiar, motor FPP retorna decisão ALLOW automaticamente. A Travelex recebe o webhook de aprovação e aciona sua cadeia interna pós-aprovação.

Pré-condições: Cliente tem CPF regular, sem restrições ativas em BC Protege+, sem hit em BadGuys, com dispositivo em posture válido, em navegador suportado, com conexão de rede dentro dos limites declarados.

Maturidade geral: Em Revisão nos passos 1 a 14 (lado Guardline); Proposto no bloco 15 (cadeia interna Travelex pós-aprovação, ordem a confirmar com Travelex).

```mermaid
sequenceDiagram
    autonumber
    participant CLI as Cliente final
    participant TVX as Backend Travelex
    participant GLAPI as API Guardline
    participant ONP as Iframe ONP
    participant GLFPP as Motor FPP
    participant BUR as Bureaux
    participant SAGA as SAGA/GDAE
    participant BCP as BC Protege+
    participant GLWHK as Webhook Guardline
    participant TVXSYS as Sistemas Travelex<br/>(SOCC, Matera, IB, canal cliente)

    CLI->>TVX: Acessa site Travelex e inicia cadastro
    TVX->>GLAPI: POST /api/v1/onboarding/sessions<br/>flow_type=kyc, pré-preenchimento
    GLAPI-->>TVX: 201 { execution_id, token, embed_url }
    TVX->>CLI: Renderiza iframe ONP<br/>(embed_url com token)
    CLI->>ONP: Abre iframe
    ONP-->>TVX: PostMessage "ready" (executionId, trace_id)

    Note over ONP,CLI: Step 1 entrada<br/>Cliente informa CPF
    ONP->>GLFPP: Dados do Step 1
    GLFPP->>BCP: Consulta restrição (via Travelex JD)
    GLFPP->>BUR: Receita, BadGuys, óbito, Raiz CNPJ
    BCP-->>GLFPP: Resultado
    BUR-->>GLFPP: Resultados paralelos
    GLFPP-->>ONP: Step 2 aprovado, prossegue
    ONP-->>TVX: PostMessage "step-changed" (step 2 to 3)

    Note over ONP,CLI: Step 3 formulário<br/>Cliente preenche dados, anexos
    ONP->>GLFPP: Dados progressivos, biometria, documentos
    GLFPP->>BUR: BigData, PH3A, DataRuder, Nethone
    BUR-->>GLFPP: Resultados paralelos
    GLFPP->>GLFPP: Motor: stages 1, 2, 3 score ALLOW

    ONP-->>TVX: PostMessage "completed" (submissão concluída)
    Note over TVX: Atualiza UI para "Em análise"

    GLFPP->>SAGA: Cálculo VDO não VOSTRO
    SAGA-->>GLFPP: VDO value
    GLFPP->>GLWHK: Emitir onboarding.approved

    GLWHK->>TVX: POST webhook<br/>{event: "onboarding.approved", execution_id, trace_id, data: {...}}
    TVX-->>GLWHK: 200 ack

    Note over TVX,TVXSYS: Cadeia pós-aprovação<br/>(Ordem a confirmar com Travelex)
    TVX->>TVXSYS: Registrar no SOCC
    TVX->>TVXSYS: Abrir conta Matera (se correntista)<br/>ou NAT (se ADM) ou TEDCIP (se não correntista)
    TVX->>TVXSYS: Liberar IB (PF ou PJ conforme aplicável)
    TVX->>TVXSYS: Acionar canal cliente (e-mail ou SMS)
    TVXSYS->>CLI: Notifica aprovação via canal
```

#### Passos detalhados

1. Cliente acessa o site da Travelex e inicia o cadastro. A Travelex coleta o mínimo necessário para decidir qual `flow_type` aplicar (`kyc` para PF Brasileiro, `kyc_minor` para menor, `kyb` para PJ).
2. Backend da Travelex chama `POST /api/v1/onboarding/sessions` (`EP-GL-002`) com `flow_type`, `flow_id` opcional e campos de pré-preenchimento. Autenticação por API Key e mTLS (`SEG-AUT-001`). Request inclui `Idempotency-Key` (`INT-IDM-001`).
3. Guardline cria a execução, gera `execution_id`, `token`, `embed_url` e retorna 201. Resposta inclui headers `X-Guardline-Request-Id`, `X-Guardline-Trace-Id` (já atribuído ao novo fluxo), `X-Guardline-Api-Version`.
4. Travelex renderiza o iframe do ONP no frontend do cliente com `embed_url` (que contém o token).
5. Cliente abre o iframe. ONP autentica o token, carrega o primeiro step e emite PostMessage `ready` com `executionId` e `trace_id` (`PM-001`).
6. Cliente informa CPF e avança. ONP envia o dado ao motor FPP.
7. FPP dispara, em paralelo, consultas do Step 2 de KYC Básico: BC Protege+ (bloqueante), Receita Federal, BadGuys SOCC, verificação de óbito, Raiz CNPJ. Timeout individual por consulta conforme política por bureau.
8. Respostas são consolidadas. Nenhum bloqueio encontrado (pré-condição do cenário).
9. ONP recebe sinal de prosseguimento e avança para o próximo step. Emite `step-changed` (`PM-002`).
10. Cliente preenche Steps 3 (formulário, endereço, documentos, biometria facial). Durante todo o tempo, Nethone coleta biometria comportamental. OCR IA tipifica documentos enviados.
11. Após submissão do último step, motor FPP executa o pipeline completo (stages 1 Blocking, 2 Scoring Cadastro e PLD, 3 Scoring Fraude) consultando BigData, PH3A, DataRuder, Nethone. Aplica as quatro listas (Bloqueio, Permissão, Monitoramento, Revisão). Resultado final: score em faixa ALLOW.
12. ONP emite PostMessage `completed` (`PM-003`). A Travelex atualiza UI do cliente para "Em análise, retornaremos em breve".
13. Guardline calcula VDO. Para cliente não VOSTRO (caso típico B2C PF), chama SAGA/GDAE (`EP-TVX-014`) e recebe o valor.
14. Motor emite webhook `onboarding.approved` (`WH-001`) ao endpoint da Travelex, via mTLS e HMAC. Inclui `execution_id`, `trace_id`, `request_id`, `timestamp`, `data` com `decision`, `decision_path` (`auto`), `risk_level`, `vdo_value`, `dossier_id`.
15. Travelex responde 200 ack em até 30 segundos (`INT-WHK-010`). Ack é idempotente (`DEP-WHK-004`).
16. Bloco pós-aprovação na Travelex, ordem exata a confirmar: a Travelex, ao processar o webhook, aciona sua cadeia interna: registrar no SOCC (`EP-TVX-002`), abrir conta Matera se correntista (`EP-TVX-008`), ou executar NAT (`EP-TVX-015`) se ADM, ou criar TEDCIP em Change (`EP-TVX-010`) se não correntista, liberar IB Reais (`EP-TVX-012` ou `EP-TVX-013`), acionar canal cliente (e-mail, SMS, WhatsApp) para notificar aprovação.
17. Dossiê PDF v1 é gerado pela Guardline com hash SHA-256 (`AUD-DOS-001`) e fica disponível por `execution_id` para consulta pela Travelex.

#### Pontos de detalhamento em S1

| ID | Descrição | Natureza | Referência |
|---|---|---|---|
| IDD-SEQ-S1-OPEN-001 | Ordem exata da cadeia pós-aprovação Travelex (registro SOCC, abertura conta, liberação IB, notificação cliente) e se execução é sequencial ou parcialmente paralela. | Proposto | `IDD-CTX-OPEN-001`, DRNF Anexo H-01 |
| IDD-SEQ-S1-OPEN-002 | Decisão sobre rota do BC Protege+: via Travelex JD ou direta Guardline. | Proposto | `IDD-CTX-OPEN-002` |
| IDD-SEQ-S1-OPEN-003 | Decisão sobre rota da Receita Federal: direta Guardline ou via Travelex. | Proposto | `IDD-CTX-OPEN-003` |
| IDD-SEQ-S1-OPEN-004 | Tratamento de ABA FATCA em cliente estrangeiro: quando (após registro SOCC, em paralelo, ou por evento separado). Para cliente PF Brasileiro (cenário S1 canônico) não se aplica. | Proposto | DRF Step 5 |
| IDD-SEQ-S1-OPEN-005 | Se falha na cadeia pós-aprovação (por exemplo, Matera indisponível), tratamento: rollback completo, flag para análise manual, ou compensação incremental. Relacionado a padrão de erro, ver Capítulo 11. | Proposto | DRNF `DEP-FBK-007`, Capítulo 11 |

### 9.2 Sequência S2, onboarding B2C com decisão BLOCK automática

Cenário: Cliente inicia onboarding, mas durante o pipeline é identificado hit bloqueante: R6 confirmado por DataRuder (stage 1 blocking do FPP) ou score total acima do threshold de BLOCK. Guardline emite webhook de bloqueio; Travelex comunica mensagem genérica ao cliente.

Pré-condições: Cliente inicia fluxo normalmente até o pipeline FPP.

Maturidade geral: Em Revisão nos passos 1 a 14 (lado Guardline); Proposto no bloco 15 (entrega de mensagem genérica e tratamento interno Travelex).

```mermaid
sequenceDiagram
    autonumber
    participant CLI as Cliente final
    participant TVX as Backend Travelex
    participant GLAPI as API Guardline
    participant ONP as Iframe ONP
    participant GLFPP as Motor FPP
    participant BUR as Bureaux
    participant GLWHK as Webhook Guardline
    participant TVXSYS as Sistemas Travelex

    CLI->>TVX: Inicia cadastro
    TVX->>GLAPI: POST /api/v1/onboarding/sessions
    GLAPI-->>TVX: { execution_id, token, embed_url }
    CLI->>ONP: Abre iframe
    ONP-->>TVX: PostMessage "ready"

    Note over ONP,CLI: Cliente preenche steps

    ONP->>GLFPP: Submissão completa
    GLFPP->>BUR: DataRuder
    BUR-->>GLFPP: R6 confirmado

    Note over GLFPP: Stage 1 Blocking<br/>score = 1000<br/>BLOCK imediato

    GLFPP->>GLWHK: Emitir onboarding.blocked
    GLWHK->>TVX: POST webhook onboarding.blocked
    TVX-->>GLWHK: 200 ack

    ONP-->>CLI: Exibe mensagem genérica<br/>(anti tipping-off)

    Note over TVX,TVXSYS: Ação interna Travelex<br/>(Ordem a confirmar)
    TVX->>TVXSYS: Marca caso como "Não Autorizado"
    TVX->>CLI: Envia e-mail ou SMS com mensagem genérica
```

#### Passos detalhados

1 a 6. Idênticos aos passos 1 a 11 de S1.

7. FPP, em stage 1 Blocking, recebe confirmação de R6 pelo DataRuder. Score sobe a 1000 e decisão é BLOCK imediato, com roteamento para fila Fraude internamente (para registro forense) mas sem passar por mesa (cenário automático).
8. Alternativamente, o motor passa pelos três stages sem hit em blocking, mas o score final cruza o threshold de BLOCK (padrão 600 sem GoodGuys, ou 700 com GoodGuys ativo). Resultado: BLOCK.
9. Guardline emite webhook `onboarding.blocked` (`WH-003`) ou `onboarding.rejected` (`WH-002`), dependendo da natureza do bloqueio. Em convenção conservadora, `onboarding.blocked` cobre regra de segurança absoluta (R6); `onboarding.rejected` cobre score alto em cenário normal do motor.
10. Travelex responde 200 ack.
11. ONP exibe ao cliente mensagem genérica ("Não foi possível prosseguir com seu cadastro neste momento"), sem expor motivo (`anti tipping-off` conforme DRF e DRNF).
12. Travelex aciona cadeia interna: marca o caso como "Não Autorizado" em seu back e dispara comunicação ao cliente via canal.
13. Dossiê PDF v1 é gerado com os motivos internos de reprovação (visível apenas a compliance, `AUD-DOS-004`).

#### Pontos de detalhamento em S2

| ID | Descrição | Natureza | Referência |
|---|---|---|---|
| IDD-SEQ-S2-OPEN-001 | Critério exato para emissão de `onboarding.blocked` versus `onboarding.rejected`. Proposta conservadora: `onboarding.blocked` para hits bloqueantes absolutos (R6, sanções confirmadas, ABR proibida); `onboarding.rejected` para score acima do threshold. Decisão a homologar. | Proposto | DRNF `INT-WHK-004`, `IDD-EVT-OPEN-002` |
| IDD-SEQ-S2-OPEN-002 | Período de carência para novo cadastro após BLOCK (DRF menciona carência configurável). | Proposto | DRNF Anexo H-17 (proposta relacionada) |
| IDD-SEQ-S2-OPEN-003 | Conteúdo exato da mensagem genérica ao cliente em BLOCK automático, respeitando tipping-off. | Proposto | `IDD-CNL-OPEN-005` |

### 9.3 Sequência S3, onboarding com decisão REVIEW e roteamento para mesa

Cenário: Score fica em faixa REVIEW (padrão 300-599). Caso é roteado a uma ou mais filas da mesa (N1 Cadastro, N2 PLD, Fraude) conforme tipo de hit. Analista tratará o caso com four-eyes.

Pré-condições: Cliente avança normalmente até o motor FPP; motor retorna REVIEW com hits identificados.

Maturidade geral: Em Revisão nos passos 1 a 10 (roteamento interno Guardline); Em Revisão no bloco 11 (tratamento em mesa, processo interno Guardline e Travelex compartilhado).

```mermaid
sequenceDiagram
    autonumber
    participant CLI as Cliente final
    participant TVX as Backend Travelex
    participant GLAPI as API Guardline
    participant GLFPP as Motor FPP
    participant GLCMP as CMP (mesa)
    participant GLWHK as Webhook Guardline

    CLI->>TVX: Inicia e conclui submissão
    TVX->>GLAPI: POST /api/v1/onboarding/sessions
    GLAPI-->>TVX: { execution_id, ... }
    Note over GLFPP: Pipeline retorna REVIEW<br/>com hits identificados

    GLFPP->>GLCMP: Roteia caso para fila<br/>(N1 Cadastro, N2 PLD, Fraude)<br/>conforme tipo de hit

    Note over GLCMP: Caso pode estar em<br/>múltiplas filas simultaneamente

    GLCMP->>GLWHK: Emitir onboarding.completed<br/>(sinaliza submissão concluída)
    GLWHK->>TVX: POST onboarding.completed
    TVX-->>GLWHK: 200 ack

    Note over GLCMP: Analista N1 ou N2 ou Fraude<br/>trabalha caso; four-eyes obrigatório

    alt Aprovação em mesa
        GLCMP->>GLWHK: Emitir onboarding.approved<br/>decision_path = mesa
        GLWHK->>TVX: POST onboarding.approved
        Note over TVX: Fluxo segue como em S1 passo 16
    else Reprovação em mesa
        GLCMP->>GLWHK: Emitir onboarding.rejected
        GLWHK->>TVX: POST onboarding.rejected
        Note over TVX: Fluxo segue como em S2 passo 11
    else Criação de pendência
        GLCMP->>GLWHK: Emitir onboarding.pending
        Note over GLWHK,TVX: Segue para sequência S4
    end
```

#### Passos detalhados

1 a 6. Idênticos a S1 ou S2 até a submissão do cliente.

7. FPP conclui pipeline com score em faixa REVIEW. Nenhum hit bloqueante absoluto; não é BLOCK automático.
8. FPP analisa os hits e roteia o caso a uma ou mais filas da mesa, conforme DRF Step 6:
   - N1 Cadastro: divergência documental, inconsistências cadastrais, BC Protege hit, empresas SA, PEP com ou sem notoriedade.
   - N2 PLD: sanções, mídias negativas PLD, atividades sensíveis ou especiais (ABR), VDO VOSTRO.
   - Fraude: R6 (quando não BLOCK direto), biometria comportamental suspeita, facematch em zona cinza, fraude documental.
9. Caso pode estar em múltiplas filas simultaneamente, com decisões independentes em cada uma.
10. Guardline emite `onboarding.completed` (`WH-004`) à Travelex para sinalizar que a submissão do cliente foi concluída e processamento está em curso. Não é decisão final.
11. Analista em mesa trabalha o caso. Four-eyes obrigatório em cada decisão (analista + gerente, ou N2 PLD + supervisor enforced em BD, `SEG-RBAC-005`). Kevin IA pode gerar narrativa como insumo ao N2 PLD (`AUD-LOG-004`).
12. Decisão final pode ser: aprovação (cada fila independente; o caso segue para ALLOW se todas aprovarem), reprovação, pendência, escalonamento.
13. Conforme decisão, Guardline emite webhook apropriado (`onboarding.approved`, `onboarding.rejected`, `onboarding.pending`), retomando o fluxo de S1, S2 ou S4.
14. Ao longo do tratamento, alterações de estado relevantes (por exemplo, reclassificação de score) são registradas em trilha imutável (`AUD-LOG-003`).

#### Pontos de detalhamento em S3

| ID | Descrição | Natureza | Referência |
|---|---|---|---|
| IDD-SEQ-S3-OPEN-001 | Protocolo de decisão quando o caso está em múltiplas filas: todas precisam aprovar? uma rejeição basta para reprovação final? ordem de tratamento entre filas. Proposta: todas precisam aprovar para ALLOW final; qualquer rejeição resulta em reprovação; pendência prevalece sobre aprovação parcial. Decisão a homologar. | Em Revisão | DRF Step 6 |
| IDD-SEQ-S3-OPEN-002 | Se a Travelex recebe notificação por webhook adicional em reclassificações intermediárias ou apenas na decisão final. Proposta: apenas decisão final; reclassificações intermediárias ficam em Dossiê e em logs. | Proposto | DRNF `AUD-LOG-003` |
| IDD-SEQ-S3-OPEN-003 | Alertas proativos à Travelex quando caso em REVIEW excede SLA (4h VIP, 24h comum). Proposta: alerta via painel operacional (Anexo B), sem webhook dedicado. | Proposto | DRNF `REP-AUD-002`, Anexo G |

### 9.4 Sequência S4, pendência criada, cliente responde, reanálise

Cenário: Analista cria pendência (tipo DOCUMENTO, INFORMAÇÃO ou ESCLARECIMENTO) a partir da mesa. Cliente B2C ou parceiro recebe o link seguro e responde. O caso retorna à fila de origem para reanálise com four-eyes novamente.

Pré-condições: Caso está em REVIEW, mesa decidiu criar pendência.

Maturidade geral: Em Revisão no lado Guardline; Proposto no bloco de entrega do link seguro ao cliente em B2C (decisão de canal e conteúdo da Travelex).

```mermaid
sequenceDiagram
    autonumber
    participant CLI as Cliente final
    participant TVX as Backend Travelex
    participant TVXCH as Canais Travelex<br/>(e-mail, SMS)
    participant GLAPI as API Guardline
    participant GLCMP as CMP (mesa)
    participant GLWHK as Webhook Guardline

    GLCMP->>GLCMP: Analista cria pendência<br/>(template específico, prazo, tipo)
    GLCMP->>GLWHK: Emitir onboarding.pending
    GLWHK->>TVX: POST onboarding.pending<br/>{pending_id, pending_type, deadline, secure_link_url}
    TVX-->>GLWHK: 200 ack

    TVX->>TVXCH: Disparar e-mail ou SMS com secure_link_url
    TVXCH->>CLI: Entrega mensagem
    CLI->>GLAPI: Clica no link, abre página segura de resposta
    CLI->>GLAPI: Envia texto ou anexo de resposta

    GLAPI->>GLCMP: Registra resposta no caso
    GLAPI->>GLWHK: Emitir onboarding.pending_response_received
    GLWHK->>TVX: POST onboarding.pending_response_received
    TVX-->>GLWHK: 200 ack

    Note over GLCMP: Caso retorna à fila de origem<br/>Analista + supervisor (four-eyes)

    alt Aprovação após reanálise
        GLCMP->>GLWHK: Emitir onboarding.approved
    else Reprovação após reanálise
        GLCMP->>GLWHK: Emitir onboarding.rejected
    else Nova pendência
        GLCMP->>GLWHK: Emitir onboarding.pending<br/>(nova iteração)
    end
```

#### Passos detalhados

1. Analista em mesa (N1 Cadastro, N2 PLD ou Fraude) identifica necessidade de pendência. Escolhe template específico (não genérico, conforme DRF), tipo (`DOCUMENTO`, `INFORMAÇÃO` ou `ESCLARECIMENTO`), prazo associado, observação opcional.
2. CMP cria a pendência e Guardline emite `onboarding.pending` (`WH-005`) à Travelex. Payload inclui `pending_id`, `pending_type`, `template_id`, `deadline` e, quando o canal for B2C, `secure_link_url` para o cliente.
3. Travelex responde 200 ack.
4. Canal de entrega ao cliente depende do canal do caso:
   - B2C: Travelex dispara e-mail ou SMS com o `secure_link_url`. O link é gerado pela Guardline, válido por janela definida, autenticado por token.
   - Parceiro: Travelex roteia ao parceiro via Portal Travelex; parceiro contata cliente e repassa.
   - Comercial: Fernanda vê pendência diretamente na CMP; contato externo com parceiro responsável, resposta registrada na CMP.
5. Cliente (ou parceiro ou Fernanda, conforme canal) acessa o link seguro e envia a resposta: texto explicativo de até 2000 caracteres, anexos em PDF, JPG ou PNG até 8 MB cada.
6. Guardline registra a resposta, associa à pendência e emite `onboarding.pending_response_received` (`WH-006`).
7. Travelex responde 200 ack; atualização interna opcional de status para "Resposta de pendência".
8. Caso retorna à fila de origem na mesa. Analista trabalha o caso novamente com four-eyes.
9. Decisão final de reanálise pode ser: aprovação, reprovação ou nova pendência (recursivo).
10. Prazos de acompanhamento (definidos pela Guardline conforme pendência do Anexo H, proposta default 7 dias primeiro lembrete, 14 dias segundo, 30 dias arquivamento) são monitorados. Não resposta dentro do prazo resulta em arquivamento da pendência (**distinto de** BLOCK: cliente pode reiniciar).

#### Pontos de detalhamento em S4

| ID | Descrição | Natureza | Referência |
|---|---|---|---|
| IDD-SEQ-S4-OPEN-001 | Geração do `secure_link_url`: formato, token, expiração, canal de entrega, template visual da página de resposta. | Proposto | `IDD-EVT-OPEN-004` |
| IDD-SEQ-S4-OPEN-002 | Prazos default por tipo de pendência (DOCUMENTO, INFORMAÇÃO, ESCLARECIMENTO). | Proposto | DRNF Anexo H-15 |
| IDD-SEQ-S4-OPEN-003 | Arquivamento automático em não resposta: gera evento webhook dedicado ou só atualiza Dossiê internamente? Proposta: emitir `onboarding.pending` com status "expired" ou evento específico `onboarding.pending_expired`. A avaliar. | Proposto | `IDD-EVT-OPEN-002` |

### 9.5 Sequência S5, Re-KYC preventivo com alerta escalonado

Cenário: Scheduler da Guardline detecta proximidade de vencimento do ciclo de Re-KYC de um cliente aprovado. Emite alertas com escalonamento (90, 60, 30 dias antes; data de vencimento; após vencimento). Travelex recebe e aciona canais ao cliente.

Pré-condições: Cliente está aprovado, com nível de risco atribuído (Baixo 3a, Médio 2a, Alto 1a, VOSTRO sempre 1a).

Maturidade geral: Em Revisão no lado Guardline (scheduler e emissão de webhook); Proposto na cadência exata dos alertas e no formato de mensagem (decisão Travelex).

```mermaid
sequenceDiagram
    autonumber
    participant SCH as Scheduler Guardline
    participant GLWHK as Webhook Guardline
    participant TVX as Backend Travelex
    participant TVXCH as Canais Travelex
    participant CLI as Cliente final

    Note over SCH: Monitora prazos Re-KYC<br/>conforme nível de risco

    SCH->>GLWHK: Alerta preventivo (90 dias antes)
    GLWHK->>TVX: POST onboarding.rekyc_reminder<br/>warning_level = preventivo
    TVX-->>GLWHK: 200 ack
    TVX->>TVXCH: Enviar lembrete suave ao cliente
    TVXCH->>CLI: E-mail informativo

    SCH->>GLWHK: Alerta intermediário (60 dias antes)
    GLWHK->>TVX: POST onboarding.rekyc_reminder<br/>warning_level = intermediário
    TVX-->>GLWHK: 200 ack
    TVX->>TVXCH: Enviar alerta com urgência
    TVXCH->>CLI: E-mail + SMS

    SCH->>GLWHK: Alerta crítico (30 dias antes)
    GLWHK->>TVX: POST onboarding.rekyc_reminder<br/>warning_level = crítico
    TVX-->>GLWHK: 200 ack
    TVX->>TVXCH: Alerta urgente
    TVXCH->>CLI: E-mail + SMS + WhatsApp

    alt Cliente inicia atualização
        Note over CLI,TVX: Entra em fluxo Re-KYC<br/>(pipeline Steps 2-5 novamente)
    else Cliente não inicia até vencimento
        Note over SCH: Sequência S6
    end
```

#### Passos detalhados

1. Scheduler interno Guardline varre clientes aprovados e identifica os que estão em janela de alerta Re-KYC. O cálculo é baseado em `data_aprovacao` + prazo por nível de risco, com alertas aos 90, 60 e 30 dias antes do vencimento e na data.
2. Para cada alerta devido, Guardline emite `onboarding.rekyc_reminder` (`WH-007`) com `warning_level` distinto (preventivo, intermediário, crítico, vencido).
3. Travelex recebe o webhook, ack, e aciona canal ao cliente conforme política interna. Proposta conservadora: e-mail em preventivo, e-mail + SMS em intermediário, e-mail + SMS + WhatsApp em crítico.
4. Cliente, quando motivado pela comunicação, inicia atualização. Backend Travelex chama `POST /api/v1/onboarding/sessions` com `flow_type` apropriado (por exemplo, `kyc`) e `actionType: UPDATE` (se o contrato vigente oferecer esse modo) ou equivalente.
5. Pipeline reexecuta Steps 2 a 5, com dados pré-preenchidos do cadastro anterior. Motor FPP recalcula score. Pode haver mudança de nível de risco e, consequentemente, novo prazo de Re-KYC.
6. Decisão final do ciclo: `onboarding.rekyc_approved` se aprovado; ou retoma sequências S2, S3, S4 conforme decisão.

#### Pontos de detalhamento em S5

| ID | Descrição | Natureza | Referência |
|---|---|---|---|
| IDD-SEQ-S5-OPEN-001 | Semântica exata do `actionType: UPDATE` no endpoint `POST /api/v1/onboarding/sessions`, ou endpoint dedicado de atualização. | Proposto | DRF Step 8, `EP-GL-002` |
| IDD-SEQ-S5-OPEN-002 | Política de escalonamento do canal cliente por nível de alerta. | Proposto | `IDD-CNL-OPEN-004` |
| IDD-SEQ-S5-OPEN-003 | Comunicação ao parceiro ou comercial quando o cliente não inicia atualização. Webhook dedicado ou apenas painel. | Proposto | DRF Step 8 |

### 9.6 Sequência S6, Re-KYC vencido com bloqueio pela Diretoria

Cenário: Prazo de Re-KYC expira sem atualização. Bloqueio **não é automático**; requer aprovação da Diretoria da Travelex. Após aprovação, conta é bloqueada e evento é emitido.

Pré-condições: Cliente não iniciou Re-KYC dentro do prazo mesmo após os alertas de S5.

Maturidade geral: Em Revisão no lado Guardline (emissão do `onboarding.rekyc_expired` e marcação do caso); Proposto no processo interno Travelex de aprovação da Diretoria e no endpoint de registro de bloqueio.

```mermaid
sequenceDiagram
    autonumber
    participant SCH as Scheduler Guardline
    participant GLWHK as Webhook Guardline
    participant TVX as Backend Travelex
    participant DIR as Diretoria Travelex
    participant TVXSYS as Sistemas Travelex
    participant GLAPI as API Guardline
    participant CLI as Cliente final

    SCH->>GLWHK: Expiração Re-KYC
    GLWHK->>TVX: POST onboarding.rekyc_expired
    TVX-->>GLWHK: 200 ack
    Note over TVX: Não bloqueia automaticamente

    TVX->>DIR: Solicitação de aprovação de bloqueio
    DIR-->>TVX: Aprovação
    Note over TVX: Processo interno Travelex

    TVX->>GLAPI: Chamar endpoint de bloqueio<br/>(endpoint a definir)
    GLAPI-->>TVX: Confirmação

    TVX->>TVXSYS: Atualizar SOCC com motivo "KYC_EXPIRADO"<br/>Suspender operações
    GLAPI->>GLWHK: Emitir onboarding.suspended
    GLWHK->>TVX: POST onboarding.suspended
    TVX->>CLI: Notificar via canal com orientação a atualizar cadastro

    alt Cliente então inicia Re-KYC
        Note over CLI,TVX: Entra em fluxo Re-KYC<br/>(S5 passo 4 em diante)<br/>Aprovação desbloqueia conta<br/>e emite onboarding.rekyc_approved
    end
```

#### Passos detalhados

1. Scheduler identifica expiração do prazo. Guardline emite `onboarding.rekyc_expired` (`WH-008`). Bloqueio não é automático.
2. Travelex recebe o evento. Abre solicitação interna de aprovação da Diretoria (processo operacional Travelex, fora do contrato integrativo).
3. Diretoria aprova o bloqueio.
4. Travelex aciona endpoint Guardline para registrar bloqueio do caso. **Endpoint exato a definir** (não formalizado no inventário atual; candidato: `PATCH /api/v1/onboarding/executions/{id}/suspend`).
5. Guardline atualiza estado do caso e emite `onboarding.suspended` (`WH-010`) com `suspension_reason: "KYC_EXPIRED_DIRECTOR_APPROVED"` e timestamp.
6. Travelex, ao receber o evento, atualiza SOCC com motivo `KYC_EXPIRADO`, desativa operações nos sistemas relevantes (Matera, IB, canais) e envia comunicação ao cliente orientando atualização.
7. Se o cliente então iniciar Re-KYC, o fluxo entra em S5 passo 4 em diante. Aprovação do Re-KYC dispara `onboarding.rekyc_approved` e o estado de bloqueio é revertido (desbloqueio automático).

#### Pontos de detalhamento em S6

| ID | Descrição | Natureza | Referência |
|---|---|---|---|
| IDD-SEQ-S6-OPEN-001 | Endpoint Guardline exato para registrar solicitação de bloqueio após aprovação da Diretoria. Não consta do inventário atual. | Proposto | DRF Step 8, `EP-GL-*` a criar |
| IDD-SEQ-S6-OPEN-002 | SLA de aprovação da Diretoria Travelex. | Proposto | DRNF `DEP-OPR-002` |
| IDD-SEQ-S6-OPEN-003 | Mecânica de desbloqueio automático pós-aprovação de Re-KYC: Guardline emite `onboarding.rekyc_approved` e Travelex reverte bloqueio, ou há evento dedicado `onboarding.unsuspended`. A padronizar. | Proposto | DRNF `INT-WHK-004` |
| IDD-SEQ-S6-OPEN-004 | Política se cliente ficar em estado bloqueado por período prolongado (por exemplo, mais de 6 meses sem atualização): migra para encerramento compulsório ou permanece bloqueado. | Proposto | DRF + Encerramento |

### 9.7 Sequência S7, encerramento voluntário

Cenário: Cliente solicita encerramento do relacionamento via canal de atendimento da Travelex. Passa por análise N1 + N2 na CMP e propagação a SOCC, Matera, Change. Comunicação ao cliente confirmando encerramento.

Pré-condições: Cliente é titular ativo.

Maturidade geral: Em Revisão no fluxo decisório da mesa (processo compartilhado Guardline e Travelex); Proposto na propagação interna Travelex (encerramento Matera, sincronização SOCC e Change, comunicação ao cliente).

```mermaid
sequenceDiagram
    autonumber
    participant CLI as Cliente
    participant TVXATD as Atendimento Travelex
    participant TVX as Backend Travelex
    participant GLAPI as API Guardline
    participant GLCMP as CMP (mesa)
    participant GLWHK as Webhook Guardline
    participant TVXSYS as Sistemas Travelex

    CLI->>TVXATD: Solicita encerramento via telefone ou e-mail
    TVXATD->>TVX: Registra solicitação
    TVX->>GLAPI: Abrir caso de encerramento<br/>(endpoint a definir)
    GLAPI->>GLCMP: Fila de encerramento<br/>status "Encerramento Solicitado"

    Note over GLCMP: N1 Cadastro<br/>valida saldos, contratos, pendências
    GLCMP->>GLCMP: Four-eyes N1
    Note over GLCMP: N2 PLD<br/>valida obrigações regulatórias
    GLCMP->>GLCMP: Four-eyes N2

    alt Aprovado
        GLCMP->>GLWHK: Emitir onboarding.suspended<br/>reason = "Voluntário"
        GLWHK->>TVX: POST onboarding.suspended
        TVX->>TVXSYS: Encerrar Matera (DELETE)
        TVX->>TVXSYS: Sincronizar SOCC<br/>status "Encerrado" motivo "Voluntário"
        TVX->>TVXSYS: Sincronizar Change
        TVX->>CLI: Notificar confirmação
    else Pendência identificada
        Note over GLCMP: Caso pausa até resolução<br/>(pendência de saldo, contrato vigente)
    end
```

#### Passos detalhados

1. Cliente solicita encerramento via canal de atendimento Travelex.
2. Atendimento Travelex registra a solicitação, classifica e envia ao back.
3. Back Travelex aciona endpoint Guardline para abrir caso de encerramento voluntário. **Endpoint a definir** (não consta do inventário atual; candidato: `POST /api/v1/onboarding/closures`).
4. Guardline abre o caso na CMP com status "Encerramento Solicitado" e roteia à fila de encerramento.
5. N1 Cadastro analisa: valida saldos em aberto, contratos vigentes, pendências financeiras. Four-eyes com gerente. Se há pendências, o caso pausa aguardando resolução.
6. Após N1, N2 PLD analisa: valida obrigações regulatórias pendentes, investigações em andamento, bloqueios. Four-eyes com supervisor.
7. Se aprovado por ambas as filas, Guardline emite `onboarding.suspended` (`WH-010`) com `suspension_reason: "voluntary_closure"`.
8. Travelex, ao receber, aciona sua cadeia interna:
   - Encerra conta Matera (`EP-TVX-009`).
   - Sincroniza SOCC com status "Encerrado" e motivo "Voluntário".
   - Sincroniza Change (se aplicável).
9. Travelex comunica o cliente via canal (e-mail ou SMS) confirmando o encerramento.
10. Dados são retidos por 10 anos conforme `LGP-RET-001`. Reativação exige novo onboarding completo.

#### Pontos de detalhamento em S7

| ID | Descrição | Natureza | Referência |
|---|---|---|---|
| IDD-SEQ-S7-OPEN-001 | Endpoint Guardline para abrir caso de encerramento voluntário. Não consta do inventário atual. | Proposto | DRF Encerramento |
| IDD-SEQ-S7-OPEN-002 | Propagação interna Travelex: ordem entre Matera, SOCC, Change; tratamento de falha em algum deles. | Proposto | `IDD-CTX-OPEN-001`, OPERTVX-1768 |
| IDD-SEQ-S7-OPEN-003 | Política em caso de pendência identificada por N1 (saldo em aberto, contrato vigente): suspensão temporária do processo, retomada automática ou manual. | Proposto | DRF Encerramento |

### 9.8 Sequência S8, encerramento compulsório

Cenário: Compliance identifica atividade proibida (ABR), sanção confirmada ou irregularidade grave. Caso é aberto pela Travelex (compliance) ou internamente pela Guardline (em caso detectado em motor), passa por N1 + N2 e encerra compulsoriamente. Mensagem ao cliente é **genérica** (anti tipping-off).

Pré-condições: Evidência de irregularidade identificada.

Maturidade geral: Em Revisão no fluxo decisório da mesa; Proposto nos gatilhos exatos para abertura automática pela Guardline (definição conjunta).

```mermaid
sequenceDiagram
    autonumber
    participant COMP as Compliance Travelex
    participant TVX as Backend Travelex
    participant GLAPI as API Guardline
    participant GLCMP as CMP (mesa)
    participant GLWHK as Webhook Guardline
    participant TVXSYS as Sistemas Travelex
    participant CLI as Cliente

    alt Gatilho compliance Travelex
        COMP->>TVX: Registra irregularidade
        TVX->>GLAPI: Abrir caso de encerramento compulsório
    else Gatilho automático Guardline
        Note over GLAPI: Motor identifica ABR proibida ou sanção<br/>(em Re-KYC ou reprocessamento)
        GLAPI->>GLCMP: Abre caso de encerramento compulsório
    end

    Note over GLCMP: N1 Cadastro documenta evidências<br/>four-eyes
    Note over GLCMP: N2 PLD delibera<br/>four-eyes com supervisor

    alt Aprovado
        GLCMP->>GLWHK: Emitir onboarding.suspended<br/>reason = "Compulsório"
        GLWHK->>TVX: POST onboarding.suspended
        TVX->>TVXSYS: Encerrar contas, sincronizar
        TVX->>CLI: Mensagem genérica (anti tipping-off)
    end
```

#### Passos detalhados

1. Gatilho pode ser externo (compliance Travelex identifica) ou interno (motor identifica em Re-KYC ou reprocessamento de listas).
2. Se externo: Travelex chama endpoint Guardline para abrir caso compulsório (ver S7 passo 3).
3. Se interno: Guardline abre caso automaticamente na CMP e notifica Travelex via webhook dedicado (evento a definir, proposta: `onboarding.compulsory_closure_opened` ou reutilizar `onboarding.suspended` com `suspension_reason` apropriado em fase inicial).
4. N1 Cadastro: documenta evidências, prepara dossiê. Four-eyes.
5. N2 PLD: delibera sobre encerramento, valida evidências e obrigações regulatórias pendentes. Four-eyes enforced em BD com supervisor.
6. Aprovado: Guardline emite `onboarding.suspended` com `suspension_reason: "compulsory_closure"`.
7. Travelex executa cadeia interna (idêntica a S7 passo 8), mas a comunicação ao cliente é **genérica**, respeitando tipping-off. Motivo real não é revelado.
8. Dossiê PDF com evidências, decisões e timeline é gerado e retido por 10 anos.

#### Pontos de detalhamento em S8

| ID | Descrição | Natureza | Referência |
|---|---|---|---|
| IDD-SEQ-S8-OPEN-001 | Gatilhos automáticos do motor: quais condições detectadas em reprocessamento disparam abertura de caso compulsório sem intervenção humana inicial. | Proposto | DRNF `DSP-REF-002` |
| IDD-SEQ-S8-OPEN-002 | Evento dedicado `onboarding.compulsory_closure_opened` ou reutilização de `onboarding.suspended` em estados intermediários. | Proposto | `IDD-EVT-OPEN-002` |
| IDD-SEQ-S8-OPEN-003 | Redação da mensagem genérica ao cliente em encerramento compulsório. | Proposto | `IDD-CNL-OPEN-005` |

### 9.9 Sequência S9, encerramento por desinteresse comercial

Cenário: Parceiro ou comercial identifica cliente inativo ou desalinhado estrategicamente. Inicia solicitação na CMP com justificativa textual obrigatória. Passa por N1 + N2 e encerra.

Pré-condições: Critério de inatividade atendido (proposta: mais de 12 meses sem operação, pendente Travelex).

Maturidade geral: Proposto. Critério exato de inatividade é pendência (DRNF Anexo H-08); fluxo de UI na CMP está em Em Revisão (lado Guardline).

```mermaid
sequenceDiagram
    autonumber
    participant COM as Comercial ou Parceiro
    participant GLCMP as CMP (mesa)
    participant GLAPI as API Guardline
    participant GLWHK as Webhook Guardline
    participant TVX as Backend Travelex
    participant TVXSYS as Sistemas Travelex
    participant CLI as Cliente

    COM->>GLCMP: Inicia solicitação de encerramento<br/>por desinteresse<br/>(justificativa textual obrigatória)
    GLCMP->>GLCMP: Caso em fila "Encerramento por Desinteresse"

    Note over GLCMP: N1 Cadastro<br/>valida período de inatividade, saldos
    Note over GLCMP: N2 PLD<br/>valida obrigações regulatórias

    alt Aprovado
        GLCMP->>GLWHK: Emitir onboarding.suspended<br/>reason = "Desinteresse comercial"
        GLWHK->>TVX: POST onboarding.suspended
        TVX->>TVXSYS: Encerrar contas, sincronizar
        TVX->>CLI: Mensagem orientativa sobre inatividade
    end
```

#### Passos detalhados

1. Parceiro ou Fernanda (comercial) identifica cliente em desinteresse e abre solicitação na CMP, com justificativa textual obrigatória.
2. Caso entra na fila de encerramento por desinteresse.
3. N1 Cadastro: valida período de inatividade conforme critério formalizado, saldos, contratos vigentes. Four-eyes.
4. N2 PLD: valida obrigações regulatórias. Four-eyes.
5. Aprovado: Guardline emite `onboarding.suspended` com `suspension_reason: "commercial_disinterest"`.
6. Travelex executa cadeia interna e comunica cliente com mensagem orientativa (não é genérica anti tipping-off; pode informar inatividade como motivo).

#### Pontos de detalhamento em S9

| ID | Descrição | Natureza | Referência |
|---|---|---|---|
| IDD-SEQ-S9-OPEN-001 | Critério exato de inatividade (quantos meses sem operação qualifica desinteresse comercial). Proposta: 12 meses. | Proposto | DRNF Anexo H-08 |
| IDD-SEQ-S9-OPEN-002 | Endpoint Guardline ou fluxo de UI na CMP para iniciar solicitação de desinteresse. | Em Revisão | DRF Encerramento |
| IDD-SEQ-S9-OPEN-003 | Conteúdo da mensagem ao cliente: informa inatividade como motivo, orienta como reativar (novo onboarding). | Proposto | `IDD-CNL-OPEN-005` |

---

## 10. Matriz de orquestração

A plataforma é híbrida: orquestração dentro de cada domínio (Guardline ou Travelex), coreografia entre domínios. A tabela abaixo documenta responsabilidade por bloco de ação.

### 10.1 Matriz por fase do fluxo

| Fase | Responsável pela orquestração | Modo | Observação |
|---|---|---|---|
| Tipificação antes do iframe | Travelex | Orquestração interna Travelex | Escolhe `flow_type` e campos de pré-preenchimento antes de criar sessão |
| Criação de sessão e carregamento do iframe | Travelex → Guardline | Orquestração pela Travelex | Chamada síncrona à API Guardline |
| Experiência do cliente no iframe | Guardline (ONP + FPP) | Orquestração interna Guardline | Cliente interage com ONP; ONP coordena chamadas ao FPP |
| Step 2 de KYC Básico (6 verificações paralelas) | Guardline | Orquestração interna Guardline | FPP consulta BC Protege, Receita, BadGuys, óbito, Raiz CNPJ, SOCC em paralelo |
| Pipeline Step 4 do motor FPP | Guardline | Orquestração interna Guardline | FPP executa stages 1, 2, 3 e aplica listas |
| Roteamento à mesa (Step 6) | Guardline | Orquestração interna Guardline | FPP roteia por tipo de hit |
| Tratamento em mesa | Guardline (CMP) | Orquestração interna Guardline | Analistas com four-eyes |
| Cálculo de VDO não VOSTRO | Guardline → Travelex (SAGA) | Orquestração pela Guardline | Chamada síncrona à SAGA/GDAE |
| Emissão de decisão | Guardline → Travelex | Coreografia (webhook) | Webhook at-least-once com HMAC |
| Cadeia pós-aprovação (SOCC, Matera, IB, canal) | Travelex | Orquestração interna Travelex | Travelex recebe webhook e coordena cadeia; ordem interna em parcial |
| Comunicação ao cliente final | Travelex | Orquestração interna Travelex | Dispara e-mail, SMS, WhatsApp |
| Monitoramento de Re-KYC | Guardline | Orquestração interna Guardline | Scheduler identifica vencimento e emite webhook |
| Decisão de bloqueio por KYC vencido | Travelex (Diretoria) → Guardline | Orquestração pela Travelex | Travelex aprova e aciona endpoint Guardline |
| Análise em caso de encerramento | Guardline (CMP) | Orquestração interna Guardline | N1 + N2 em mesa |
| Propagação de encerramento | Travelex | Orquestração interna Travelex | Sincroniza Matera, SOCC, Change após webhook |

### 10.2 Princípios normativos de orquestração

| ID | Princípio | Nível |
|---|---|---|
| IDD-ORC-001 | Toda decisão terminal (ALLOW, REJECTED, BLOCKED) DEVE ser autoritativa por webhook emitido pela Guardline; o evento PostMessage `completed` NÃO DEVE ser interpretado como autoridade de decisão. | MUST |
| IDD-ORC-002 | A cadeia pós-aprovação na Travelex (registro SOCC, abertura conta, liberação IB, canal cliente) DEVE ser orquestrada internamente pela Travelex, a partir do webhook `onboarding.approved`. A Guardline NÃO DEVE chamar individualmente cada endpoint dessa cadeia em sucessão síncrona. | MUST |
| IDD-ORC-003 | A Guardline DEVE orquestrar internamente o pipeline de decisão (Steps 2 a 4, cálculo de VDO não VOSTRO via SAGA, roteamento à mesa). A Travelex NÃO participa da orquestração interna do motor. | MUST |
| IDD-ORC-004 | Quando a decisão é tomada em mesa (S3), a Guardline DEVE emitir o webhook terminal apropriado (`onboarding.approved`, `onboarding.rejected` ou `onboarding.pending`) após concluído o four-eyes. A Travelex NÃO DEVE tentar inferir decisão a partir de eventos intermediários. | MUST |
| IDD-ORC-005 | Em cenário de bloqueio por KYC vencido (S6), a Travelex DEVE ser quem aciona explicitamente o endpoint Guardline de bloqueio após aprovação da Diretoria. A Guardline NÃO DEVE bloquear automaticamente ao expirar o prazo. | MUST |
| IDD-ORC-006 | Em cenário de encerramento compulsório (S8) disparado por motor Guardline (por exemplo, em reprocessamento de listas), a Guardline DEVE notificar a Travelex e aguardar decisão da mesa antes de propagar ao SOCC. | MUST |

### 10.3 Pontos de detalhamento em orquestração

| ID | Descrição | Natureza | Referência |
|---|---|---|---|
| IDD-ORC-OPEN-001 | Formalização de `IDD-ORC-002`: confirmação de que Travelex orquestra internamente a cadeia pós-aprovação (versus modelo em que Guardline chama cada endpoint Travelex em sucessão). | Proposto | `IDD-CTX-OPEN-001`, DRNF Anexo H-01 |
| IDD-ORC-OPEN-002 | Evento adicional dedicado `onboarding.closure_initiated` para abertura de caso de encerramento pelo motor. | Proposto | `IDD-SEQ-S8-OPEN-002` |

---

## 11. Padrões de tratamento de erro

Cinco padrões resumem o comportamento da plataforma em falha. São formalizações dos requisitos já estabelecidos no DRNF Seções 3.9, 6.4 e 8.6, apresentados aqui na lente integrativa e com diagramas que o IDD pode referenciar em cada sequência.

### 11.1 Padrão P1, bloqueante sem fallback

Aplicável a endpoints classificados como bloqueantes (BC Protege+ na verificação inicial). A falha após retries interrompe o fluxo com mensagem genérica ao cliente e flag operacional.

```mermaid
flowchart LR
    A[Chamada a endpoint bloqueante] --> B{Sucesso?}
    B -->|Sim| C[Prosseguir fluxo]
    B -->|Não| D{Retries<br/>esgotados?}
    D -->|Não| E[Retry com backoff]
    E --> B
    D -->|Sim| F[Interromper fluxo<br/>Mensagem genérica ao cliente<br/>Flag operacional com trace_id<br/>Alerta S2]
```

Requisitos correspondentes: `DEP-FBK-002`, `DSP-BUR-003`.

### 11.2 Padrão P2, fallback gracioso com par recíproco

Aplicável a pares de bureaux (BigData Corp ↔ PH3A). Se o primário falha, o secundário assume; se ambos falham, caso vai à mesa.

```mermaid
flowchart LR
    A[Chamada ao primário] --> B{Sucesso?}
    B -->|Sim| C[Usar resultado]
    B -->|Não| D[Chamada ao secundário]
    D --> E{Sucesso?}
    E -->|Sim| C
    E -->|Não| F[Flag verificação inconclusa<br/>Rotear à N1 Cadastro<br/>Alerta S3]
```

Requisitos correspondentes: `DSP-BUR-002`, `DEP-FBK-003`.

### 11.3 Padrão P3, fallback gracioso isolado

Aplicável a bureaux sem par (DataRuder, Nethone, GoodGuys, BadGuys, Receita, CEP). Falha após retries permite prosseguir com flag; o caso vai à N1 Cadastro se a ausência do resultado afetar a decisão.

```mermaid
flowchart LR
    A[Chamada a bureau isolado] --> B{Sucesso?}
    B -->|Sim| C[Usar resultado]
    B -->|Não| D{Retries<br/>esgotados?}
    D -->|Não| E[Retry com backoff]
    E --> B
    D -->|Sim| F[Flag verificação inconclusa<br/>Rotear caso à N1 Cadastro<br/>Alerta S3]
```

Requisitos correspondentes: `DEP-FBK-003`, `DSP-BUR-002`.

### 11.4 Padrão P4, circuit breaker por endpoint

Aplicável a toda chamada externa (API Travelex, bureaux). Após N falhas em janela, circuito abre; chamadas subsequentes fazem fast-fail até teste de recuperação.

```mermaid
flowchart LR
    A[Chamada] --> B{Circuito<br/>aberto?}
    B -->|Não, fechado| C[Executar chamada]
    C --> D{Sucesso?}
    D -->|Sim| E[Resetar contador]
    D -->|Não| F[Incrementar falhas]
    F --> G{Falhas ≥ N<br/>em janela?}
    G -->|Sim| H[Abrir circuito]
    G -->|Não| I[Aplicar P1, P2 ou P3 conforme endpoint]
    B -->|Sim, aberto| J[Fast-fail sem chamada<br/>Aplicar P1, P2 ou P3]
    H --> K[Aguardar timeout]
    K --> L[Transitar para half-open]
    L --> M[Tentativa de recuperação]
    M --> D
```

Requisitos correspondentes: `DEP-FBK-004`.

### 11.5 Padrão P5, webhook em falha persistente com DLQ

Aplicável a webhook emitido para Travelex quando endpoint receptor falha persistentemente.

```mermaid
flowchart LR
    A[Emitir webhook] --> B{Travelex<br/>responde 2xx?}
    B -->|Sim| C[Sucesso, registrar ack]
    B -->|Não| D{Retries esgotados<br/>em 24h?}
    D -->|Não| E[Retry com backoff<br/>exponencial e jitter]
    E --> A
    D -->|Sim| F[Mover para DLQ<br/>Alerta operacional S2<br/>Painel Guardline e Travelex]
    F --> G[Aguardar correção Travelex]
    G --> H{Reenvio manual?}
    H -->|Sim| I[Reenvio explícito<br/>Registro auditável]
    H -->|Não| J[Retido em DLQ<br/>por prazo de retenção<br/>10 anos]
```

Requisitos correspondentes: `INT-WHK-005` a `INT-WHK-012`.

### 11.6 Princípios normativos transversais

| ID | Princípio | Nível |
|---|---|---|
| IDD-ERR-001 | Toda falha observada em chamada cross-boundary DEVE gerar registro forense com `trace_id`, `request_id`, endpoint, duração observada, código de erro, ação aplicada (retry, fallback, circuit open). | MUST |
| IDD-ERR-002 | Operações pendentes por fallback DEVEM ser retentadas automaticamente após restabelecimento do endpoint, preservando idempotência via `Idempotency-Key` original. | MUST |
| IDD-ERR-003 | Nenhum padrão de tratamento de erro DEVE expor informação técnica sensível ao cliente final. Mensagens ao cliente DEVEM permanecer genéricas em cenários de bloqueio ou falha sistêmica. | MUST |
| IDD-ERR-004 | Degradação sustentada (padrão P3 ou P4 com frequência elevada em janela) DEVE disparar alerta operacional em severidade proporcional, conforme Anexo G do DRNF. | MUST |

### 11.7 Pontos de detalhamento em erros

| ID | Descrição | Natureza | Referência |
|---|---|---|---|
| IDD-ERR-OPEN-001 | Parâmetros numéricos (N de falhas, tamanho de janela, backoff inicial, jitter, timeout de half-open) por endpoint. Formalizar em adendo. | Em Revisão | DRNF `DEP-FBK-001`, `DSP-BUR-001`, Anexo J-09 |
| IDD-ERR-OPEN-002 | Política de compensação em falha de cadeia pós-aprovação Travelex: se abertura Matera falha após registro SOCC, rollback do SOCC? flag? análise manual? Proposta: flag operacional com análise manual, sem rollback automático (evita estados inconsistentes ambíguos). Decisão conjunta. | Proposto | `IDD-SEQ-S1-OPEN-005` |
| IDD-ERR-OPEN-003 | Reprocessamento de DLQ: interface exata (UI, endpoint, CLI), papel autorizado, SLA de reenvio. | Em Revisão | DRNF `INT-WHK-009` |
