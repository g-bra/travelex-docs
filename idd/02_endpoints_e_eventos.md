# IDD, Arquivo 2: Endpoints e eventos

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
| 0.4 | 2026-04-17 | Guardline | Inclusão de `EP-GL-010`, `EP-GL-011` e `EP-GL-012` (endpoints consumidos pelo Portal do Parceiro, equivalentes a `RF-PTL-002`, `RF-PTL-003` e `RF-PTL-005`). Nova §6.4 mapeando `RF-PTL-004` e `RF-PTL-006` aos webhooks canônicos `WH-005`, `WH-007` e `WH-008` no canal Parceiro. |
| 0.3 | 2026-04-17 | Guardline | Atualização da coluna Estado de EP-TVX-017 (OPERTVX-1761) na tabela §5.1 para sinalizar que a existência da API está sob revisão arquitetural Travelex. Referência à nova incerteza `IDD-EPT-TVX-OPEN-003` em `registros/incertezas.md`. |
| 0.2 | 2026-04-17 | Guardline | Centralização de pendências e aprofundamentos em `registros/`. Tabelas "Pontos de detalhamento" em §4.3, §5.4, §6.3, §7.3 e §8.3 substituídas por ponteiros. Atualização da tabela §5.1 (EP-TVX-020 Raiz CNPJ após decisão D-004) e §8.1 (BUR-001 BC Protege+ após D-002, BUR-002 Receita Federal após D-003). |
| 0.1 | 2026-04-17 | Guardline | Versão inicial. |

---

## 4. Inventário de endpoints da API Guardline

Endpoints da API Guardline consumidos pela Travelex. Derivam do RNF anterior e estão formalizados no DRNF Seção 5. A coluna **Maturidade** rotula o grau de definição de cada entrada neste IDD, conforme §1.4 do Arquivo 1.

A especificação OpenAPI oficial da Guardline é a referência canônica de sintaxe (payload, tipos, validações, códigos de retorno). Este capítulo lista apenas o inventário e a função de cada endpoint no fluxo integrativo.

### 4.1 Tabela de endpoints

| # | Método | Caminho | Finalidade | Idempotência | Maturidade |
|---|---|---|---|---|---|
| EP-GL-001 | GET | `/api/v1/onboarding/flows` | Listar jornadas disponíveis na instância da Travelex. Usado pela Travelex em interface administrativa e para escolher `flow_type` em criação de sessão. | N/A (leitura) | Em Revisão |
| EP-GL-002 | POST | `/api/v1/onboarding/sessions` | Criar uma sessão de onboarding. Recebe `flow_type` (`kyc`, `kyb`, `kyc_minor`), opcionalmente `flow_id`, e campos de pré-preenchimento (`full_name`, `tax_id`, `email`, `phone`, `birth_date`). Retorna `execution_id`, `token`, `embed_url`. | Aceita `Idempotency-Key`; reenvio seguro retorna mesma sessão | Em Revisão |
| EP-GL-003 | GET | `/api/v1/onboarding/executions/{execution_id}` | Consultar estado de uma execução específica: status, step atual, resultados disponíveis, decisão corrente. Usado pela Travelex em reconciliação e em consulta pontual. | N/A (leitura) | Em Revisão |
| EP-GL-004 | GET | `/api/v1/onboarding/executions` | Listar execuções com paginação e filtros (por `status`, `flow_type`, janela temporal). Suporta `page`, `per_page` (default 50, max 200) e `sort`. | N/A (leitura) | Em Revisão |
| EP-GL-005 | POST | `/api/v1/onboarding/executions/{execution_id}/resend-representative-link` | Reenviar link do representante legal no fluxo `kyc_minor`. Limite de 3 reenvios por execução. | Aceita `Idempotency-Key`; contagem respeita idempotência | Em Revisão |
| EP-GL-006 | GET | `/api/v1/onboarding/notifications` | Polling de notificações pendentes. Complementar ao canal de webhook, usado quando a Travelex precisa reconstituir eventos não confirmados. Suporta paginação. | N/A (leitura) | Em Revisão |
| EP-GL-007 | POST | `/api/v1/onboarding/notifications/{delivery_id}/ack` | Confirmação explícita de recebimento de notificação. Idempotente. | Idempotente por `delivery_id` | Em Revisão |
| EP-GL-008 | POST | `/api/v1/lgpd/requests` | Abrir solicitação do titular nos termos do art. 18 da LGPD: confirmação, acesso, correção, anonimização, bloqueio, eliminação, portabilidade, revogação de consentimento. | Aceita `Idempotency-Key` (`LGP-DIR-007`) | Em Revisão (detalhamento operacional em adendo) |
| EP-GL-009 | GET | `/api/v1/lgpd/requests/{request_id}` | Consultar estado de solicitação LGPD. | N/A (leitura) | Em Revisão |
| EP-GL-010 | POST | `/api/v1/partners/{partner_id}/whitelabel-links` | Gerar link whitelabel (RF-PTL-002) para envio ao cliente final. Recebe método de envio (e-mail, SMS, copiar) e destinatário. Retorna token, URL, validade. Exclusivo do canal Parceiro. | Aceita `Idempotency-Key` | Em Revisão |
| EP-GL-011 | GET | `/api/v1/partners/{partner_id}/cases` | Listagem de casos filtrada obrigatoriamente por `partner_id` (RF-PTL-003). Implementa a segregação por carteira declarada em `SEG-SEG-001`. Usado pelo Portal do Parceiro no painel e na busca para atualização cadastral. | N/A (leitura) | Em Revisão |
| EP-GL-012 | POST | `/api/v1/cases/{case_id}/pendencies/{pendency_id}/responses` | Resposta a pendência criada pela mesa (RF-PTL-005). Recebe texto e anexos opcionais. Retorna ack e `delivery_id`. Disponível aos três canais; o Parceiro consome via Portal. | Aceita `Idempotency-Key` | Em Revisão |

Notas:

- Os endpoints `EP-GL-001` a `EP-GL-007` estão em uso no contrato vigente da Guardline. Iniciam neste IDD em Em Revisão por serem de origem Guardline, conforme `§1.4.3` do Arquivo 1.
- Os endpoints LGPD (`EP-GL-008` e `EP-GL-009`) têm obrigações estabelecidas no DRNF §4.5 (`LGP-DIR-001` a `LGP-DIR-008`), com detalhamento de payload e fluxo operacional pendente de formalização em adendo. Iniciam em Em Revisão por origem Guardline.
- Os endpoints `EP-GL-010` a `EP-GL-012` são consumidos pelo Portal do Parceiro (canal Parceiro) conforme `RF-PTL-002`, `RF-PTL-003` e `RF-PTL-005`. Segregação por carteira em `EP-GL-011` é requisito normativo do DRNF `SEG-SEG-001`.
- Outros endpoints podem existir em áreas administrativas da Guardline (gestão de chaves, configuração). Este IDD inclui apenas os endpoints consumidos pela Travelex em fluxos integrativos.

### 4.2 Propriedades transversais

Toda requisição aos endpoints acima observa, em resposta, os headers padronizados:

- `X-Guardline-Request-Id`: UUID único da requisição, gerado pela Guardline ou ecoando o header `X-Request-Id` enviado pelo cliente. Obrigatório em toda resposta (`INT-TRC-001`).
- `X-Guardline-Trace-Id`: identificador do fluxo de onboarding correspondente, quando aplicável (`INT-TRC-003`).
- `X-Guardline-Api-Version`: versão do contrato que serviu a resposta (`INT-API-010`).

Idempotência, paginação, códigos HTTP, envelope de erro e tratamento de `Retry-After` seguem o DRNF Seção 5 sem modificação.

### 4.3 Pontos de detalhamento

Itens em aberto originados neste capítulo estão em [`registros/aprofundamentos.md`](../registros/aprofundamentos.md) (`IDD-EPT-GL-OPEN-001` e `IDD-EPT-GL-OPEN-002`).

---

## 5. Inventário de endpoints da API Travelex

Endpoints da API Travelex consumidos pela Guardline. O inventário reflete o que o DRF descreve como integrações necessárias e o que os tickets Jira do OPERTVX-1760 formalizam. Todas as entradas são de origem Travelex e iniciam em Proposto (ou Proposto, Bloqueado), conforme a política de atribuição de estado descrita em `§1.4.3` do Arquivo 1. O IDD lista a função e o estado; a sintaxe é objeto de OpenAPI a ser acordado.

### 5.1 Tabela de endpoints por família

| # | Família | Operação | Método provável | Ticket Jira | Referência DRNF | Maturidade |
|---|---|---|---|---|---|---|
| EP-TVX-001 | SOCC | Consulta de status cadastral por CPF ou CNPJ | GET ou POST | derivada de OPERTVX-1765 e OPERTVX-1762 | DRF Step 2 | Proposto; endpoint a formalizar |
| EP-TVX-002 | SOCC | Registro de cliente aprovado após decisão ALLOW (identificado como RF-API-005 no DRF) | POST | sem ticket específico no lote | DRF Step 5 | Proposto; contrato pendente |
| EP-TVX-003 | SOCC | Atualização cadastral após Re-KYC aprovado | PUT ou PATCH | sem ticket específico | DRF Step 8 | Proposto; contrato pendente |
| EP-TVX-004 | SOCC | Encerramento (flag de status "Encerrado" com motivo) | PATCH ou DELETE | OPERTVX-1768 (encerramento conta integra propagação ao SOCC) | DRF Encerramento | Proposto; detalhes em ticket |
| EP-TVX-005 | SOCC BadGuys | Consulta à lista restritiva BadGuys por CPF ou CNPJ | GET | OPERTVX-1777 | DRF Step 2 | Proposto |
| EP-TVX-006 | SOCC GoodGuys | Consulta à base interna positiva | GET | sem ticket no lote | DRF Step 4 | Proposto; ativação e critério de workflow permissivo pendentes |
| EP-TVX-007 | Matera | Consulta de dados da conta por `account_id` ou por combinação agência e conta | GET | OPERTVX-1767 | DRF Step 5 e Re-KYC | Proposto |
| EP-TVX-008 | Matera | Abertura de conta corrente após aprovação (identificado como RF-API-006 no DRF) | POST | sem ticket específico no lote | DRF Step 5 (correntista) | Proposto; contrato pendente |
| EP-TVX-009 | Matera | Encerramento de conta corrente por `account_id` ou agência e conta | DELETE | OPERTVX-1768 | DRF Encerramento | Proposto |
| EP-TVX-010 | Change | Criação de conta TEDCIP para cliente não correntista | POST ou procedimento | OPERTVX-1769 | DRF Step 5 (não correntista) | Proposto |
| EP-TVX-011 | Change | Sincronização de encerramento com Matera e SOCC | PATCH ou evento | OPERTVX-1768 | DRF Encerramento | Proposto |
| EP-TVX-012 | IB Reais | Liberação de acesso para cliente PF aprovado | POST ou procedimento | OPERTVX-1771 | DRF Step 5 | Proposto, Bloqueado (ticket vazio) |
| EP-TVX-013 | IB Reais | Liberação de acesso para cliente PJ aprovado | POST ou procedimento | OPERTVX-1772 (fora do lote analisado) | DRF Step 5 | Proposto, Bloqueado |
| EP-TVX-014 | SAGA/GDAE | Cálculo de VDO para cliente não VOSTRO | POST ou consulta | sem ticket no lote | DRF Step 5 | Proposto; contrato pendente |
| EP-TVX-015 | NAT | Procedimento para abertura de conta ADM | procedimento TI (pode ser síncrono ou operacional) | sem ticket no lote | DRF Step 5 (ADM) | Proposto; natureza e contrato pendentes |
| EP-TVX-016 | BC Protege+ via Travelex JD | Consulta bloqueante de restrição de abertura de conta | SOAP ou REST, ainda não formalizado | OPERTVX-1765 | DRF Step 2, DRNF Anexo I-02 | Proposto; rota exata em discussão |
| EP-TVX-017 | Validação de parceiros e comerciais | Consulta de dados do parceiro e lista de comerciais vinculados | GET | OPERTVX-1761 | DRF Comercial Step 1 | Proposto; existência da API sob revisão arquitetural Travelex (`registros/incertezas.md` IDD-EPT-TVX-OPEN-003); SLA P95 inferior a 2 segundos declarado no ticket |
| EP-TVX-018 | CEP e validação de endereço | Consulta de CEP com retorno de logradouro, bairro, município, UF e classificação interna de risco | GET | OPERTVX-1763 | DRF Step 3 | Proposto; escolha entre ViaCEP e Correios pendente |
| EP-TVX-019 | Armazenamento de documentos | Upload de documento com OCR e retorno de ID ou URL segura | POST multipart | OPERTVX-1764 | DRF Step 3 | Proposto |
| EP-TVX-020 | Raiz CNPJ | Verificação filial versus matriz pelos primeiros 8 dígitos do CNPJ, por consulta ao SOCC | Endpoint Travelex a formalizar, responsabilidade decidida em `registros/decisoes.md` D-004 | sem story Jira (criação pendente) | DRF Step 2, `registros/pendencias.md` H-13 | Proposto |
| EP-TVX-021 | Receita Federal | Consulta de status CPF ou CNPJ (identificação de Regular, Suspenso, Falecido, Cancelado, Inapto, Baixado) | a definir; pode ser mediada | mencionado em OPERTVX-1762 | DRF Step 2 | Proposto; rota exata em discussão |
| EP-TVX-022 | Canais cliente (e-mail, SMS, WhatsApp) | Disparo de comunicação ao cliente final | não aplicável como endpoint consumido pela Guardline; é ação interna Travelex disparada por webhook | sem ticket | DRF + DRNF `DEP-OPR-005` | Proposto (gatilho por webhook, conteúdo Travelex) |

### 5.2 Famílias por maturidade

Resumo quantitativo dos 22 itens acima:

| Estado | Quantidade | Famílias |
|---|---|---|
| Proposto | 19 | Todas as famílias exceto as três abaixo marcadas como Bloqueado. |
| Proposto, Bloqueado | 3 | IB PF (OPERTVX-1771 vazio), IB PJ (OPERTVX-1772 fora do lote), Raiz CNPJ (sem story). |

Todos os 22 endpoints da API Travelex são de origem Travelex e iniciam em Proposto conforme a política de atribuição de estado em `§1.4.3` do Arquivo 1. A elevação a Em Revisão depende de discussão estrutural com a Travelex; a elevação a Homologado depende de registro em adendo bilateral.

### 5.3 Propriedades transversais

Toda chamada à API Travelex pela Guardline observa as obrigações do DRNF Seção 6:

- Autenticação mútua (mTLS) obrigatória (`DEP-API-006`).
- Propagação de `trace_id` e `request_id` nos headers, com eco obrigatório da Travelex em toda resposta (`DEP-TRC-001`).
- `Idempotency-Key` enviado pela Guardline em operações de escrita com efeito externo (`DEP-API-004`).
- Timestamps em UTC com offset explícito e milissegundos (`DEP-API-001`, `§1.4.3`).
- Timeout, retry e circuit breaker por endpoint conforme política documentada (`DEP-FBK-001`).
- Registro forense de toda falha (`DEP-FBK-005`).

### 5.4 Pontos de detalhamento

Itens em aberto originados neste capítulo estão em [`registros/pendencias.md`](../registros/pendencias.md). Itens `IDD-EPT-TVX-OPEN-004` (rota do BC Protege+) e `IDD-EPT-TVX-OPEN-005` (rota da Receita Federal) foram fechados em 2026-04-17; ver `registros/decisoes.md` D-002 e D-003 respectivamente.

---

## 6. Inventário de webhooks Guardline → Travelex

Dez eventos canônicos compõem o contrato de webhooks neste IDD. Cada evento é emitido em resposta a transição de estado observável no fluxo de onboarding. O payload mínimo está padronizado e aparece no Arquivo 1 (§3.4) e no DRNF (`INT-WHK-002`). Os campos específicos de `data` variam por evento e são detalhados abaixo.

### 6.1 Tabela de eventos

| # | Evento | Quando é emitido | Campos típicos em `data` | Ação esperada da Travelex | Maturidade |
|---|---|---|---|---|---|
| WH-001 | `onboarding.approved` | Decisão final ALLOW, seja automática (motor) ou após aprovação em mesa. Emitido após conclusão do VDO (ver Arquivo 3, S1). | `decision`, `decision_path` (auto ou mesa), `decision_at`, `risk_level`, `vdo_value`, `dossier_id` | Aciona cadeia pós-aprovação (registro SOCC, abertura conta conforme tipo, liberação IB, canal cliente). | Em Revisão |
| WH-002 | `onboarding.rejected` | Decisão final BLOCK, seja automática (motor, score alto) ou em mesa. | `decision`, `decision_path`, `decision_at`, `dossier_id` | Marca caso como "Não Autorizado" no back Travelex e dispara comunicação genérica ao cliente. | Em Revisão |
| WH-003 | `onboarding.blocked` | Bloqueio por regra de segurança ou compliance distinto de decisão de motor ou mesa (por exemplo, R6 confirmado em stage 1 de blocking). | `reason`, `decision_at`, `dossier_id` | Marca caso como "Não Autorizado" e aciona comunicação genérica. | Em Revisão |
| WH-004 | `onboarding.completed` | Cliente submeteu o último step do ONP e processamento começou; **NÃO é decisão final**. Serve para a Travelex saber que o iframe concluiu a coleta. | `submitted_at` | Atualiza interface interna informando "Em análise". A decisão final virá em `onboarding.approved`, `onboarding.rejected` ou `onboarding.blocked`. | Em Revisão |
| WH-005 | `onboarding.pending` | Mesa criou pendência (tipo DOCUMENTO, INFORMAÇÃO ou ESCLARECIMENTO). | `pending_id`, `pending_type`, `template_id`, `deadline`, `secure_link_url` (se aplicável em B2C) | Envia mensagem ao cliente (B2C) ou notifica parceiro (Parceiro) com o link seguro para resposta. | Em Revisão |
| WH-006 | `onboarding.pending_response_received` | Cliente, parceiro ou Fernanda registrou resposta à pendência. O caso retorna à fila de análise. | `pending_id`, `received_at`, `response_summary` | Atualiza interface do parceiro ou back Travelex; nenhuma ação externa típica. | Em Revisão |
| WH-007 | `onboarding.rekyc_reminder` | Alerta preventivo de vencimento de Re-KYC (90, 60 ou 30 dias antes). | `rekyc_cycle`, `warning_level` (preventivo, vencimento, crítico), `deadline` | Envia alerta ao cliente (B2C) ou atualiza painel do parceiro/comercial. | Em Revisão |
| WH-008 | `onboarding.rekyc_expired` | Prazo de Re-KYC expirou sem atualização. Não bloqueia automaticamente. | `rekyc_cycle`, `expired_at` | Dispara solicitação interna de aprovação da Diretoria Travelex para bloqueio. | Em Revisão |
| WH-009 | `onboarding.rekyc_approved` | Novo ciclo de Re-KYC aprovado, com possível reclassificação de risco e novo prazo. | `new_risk_level`, `new_deadline`, `dossier_id` (versão nova) | Atualiza estado em SOCC, ajusta limites operacionais se mudou VDO, desbloqueia conta se estava em KYC vencido bloqueado. | Em Revisão |
| WH-010 | `onboarding.suspended` | Suspensão ativa da conta: por bloqueio de KYC vencido aprovado pela Diretoria, por encerramento voluntário, compulsório ou por desinteresse. | `suspension_reason`, `suspended_at`, `dossier_id` | Atualiza SOCC com motivo, desativa operações, aciona comunicação ao cliente conforme o caso. | Em Revisão |

### 6.2 Propriedades transversais dos webhooks

Todos os webhooks observam, sem exceção:

- mTLS obrigatório no transporte (`SEG-MTLS-001`).
- Assinatura HMAC-SHA256 em `{timestamp}.{body}` (`SEG-HMC-001`).
- Header `X-Guardline-Signature` e `X-Guardline-Timestamp` (`SEG-HMC-002`).
- Janela de rejeição por desvio temporal superior a 5 minutos (`SEG-HMC-003`).
- Comparação de assinatura constant-time (`SEG-HMC-004`).
- Entrega at-least-once (`INT-WHK-005`); idempotência de processamento é responsabilidade da Travelex (`DEP-WHK-004`).
- Ordem não garantida (`INT-WHK-006`).
- Retry com backoff exponencial e jitter; DLQ em caso de esgotamento (`INT-WHK-007`, `INT-WHK-008`).
- Ack 2xx em até 30 segundos (`INT-WHK-010`).
- Payload inclui sempre `event`, `execution_id`, `trace_id`, `request_id`, `timestamp`, `data`.

### 6.3 Pontos de detalhamento

Itens em aberto originados neste capítulo estão em [`registros/`](../registros/): `IDD-EVT-OPEN-001` e `IDD-EVT-OPEN-003` em `aprofundamentos.md`; `IDD-EVT-OPEN-002`, `IDD-EVT-OPEN-004` e `IDD-EVT-OPEN-005` em `pendencias.md`.

### 6.4 Mapeamento canal Parceiro

No canal Parceiro, referências comumente usadas no DRF do canal mapeiam-se aos webhooks canônicos acima:

- `RF-PTL-004` é a manifestação de `WH-005` (`onboarding.pending`) no canal Parceiro. O destino do webhook é o Portal do Parceiro (operado pela Travelex) e o campo `secure_link_url` aparece apenas em B2C; no canal Parceiro a resposta é submetida diretamente via `EP-GL-012`.
- `RF-PTL-006` cobre `WH-007` (`onboarding.rekyc_reminder`) e `WH-008` (`onboarding.rekyc_expired`) no canal Parceiro, recebidos pelo Portal para exibição de alertas e disparo de início de atualização cadastral pelo parceiro.

Ambas as referências mantêm as propriedades transversais de §6.2 (mTLS, HMAC, at-least-once, retries).

---

## 7. Eventos PostMessage do ONP

Seis eventos canônicos são emitidos pelo iframe do ONP ao container da Travelex. São eventos de ciclo de vida da **experiência do cliente no iframe**, não devem ser confundidos com os webhooks da Seção 6. Os webhooks são a autoridade para decisões; os eventos PostMessage informam o container sobre o que o cliente está vendo.

### 7.1 Tabela de eventos PostMessage

| # | Evento | Quando é emitido | Campos típicos em `payload` | Ação esperada do container Travelex | Maturidade |
|---|---|---|---|---|---|
| PM-001 | `ready` | Iframe carregou, token foi resolvido e o primeiro step renderizou para o cliente. | `executionId`, `trace_id` | Remover indicador de carregamento, exibir o iframe ao cliente. | Em Revisão |
| PM-002 | `step-changed` | Cliente avançou para próximo step ou retornou a step anterior. | `executionId`, `trace_id`, `stepId`, `stepIndex`, `totalSteps` | Atualizar indicador de progresso na interface da Travelex, se houver. | Em Revisão |
| PM-003 | `completed` | Cliente submeteu o último step. Processamento da decisão começou do lado do backend. | `executionId`, `trace_id` | Exibir mensagem "Analisando cadastro" e aguardar decisão via webhook. | Em Revisão |
| PM-004 | `blocked` | Bloqueio durante a sessão do cliente no iframe (por exemplo, device posture rejeitado, biometria reprovada após tentativas). Não é necessariamente decisão final; a Guardline pode ainda emitir webhook adicional. | `executionId`, `trace_id`, `reason` | Exibir mensagem genérica orientativa. | Em Revisão |
| PM-005 | `error` | Erro técnico durante a sessão (por exemplo, falha de rede, SDK biométrico indisponível, token expirado). | `executionId`, `trace_id`, `code`, `message` | Exibir mensagem orientativa. Pode oferecer reintentativa se `code` permitir. | Em Revisão |
| PM-006 | `height-changed` | Altura do conteúdo do iframe mudou, permitindo ajuste responsivo do container. | `height` (em pixels) | Redimensionar o container sem scroll interno. | Em Revisão |

### 7.2 Propriedades transversais dos eventos PostMessage

- Formato canônico: `{source: "guardline-onboarding", event: string, payload: object}` (`INT-IFR-001`).
- Validação de origem obrigatória pelo container Travelex: `event.origin` DEVE corresponder a `https://{instance}.onp.{env}.guardline.com.br` (`SEG-IFR-005`, `ARQ-ENV-004`).
- Identificação da fonte por `source: "guardline-onboarding"` (`SEG-IFR-006`).
- Campos `executionId` e `trace_id` inclusos em todo payload aplicável (`INT-IFR-005`).
- O evento `completed` **não é decisão final**; a autoridade é o webhook (`INT-IFR-003`).

### 7.3 Pontos de detalhamento

Itens em aberto originados neste capítulo estão em [`registros/aprofundamentos.md`](../registros/aprofundamentos.md) (`IDD-EVT-PM-OPEN-001` e `IDD-EVT-PM-OPEN-002`).

---

## 8. Consultas a bureaux externos

Bureaux externos são consumidos pela Guardline durante o pipeline de decisão. A rota de acesso a cada bureau varia: alguns são chamados diretamente pela Guardline, outros são mediados pela Travelex. As rotas exatas e a natureza síncrona ou assíncrona de cada consulta estão em diferentes níveis de maturidade.

### 8.1 Tabela de consultas a bureaux

| # | Bureau | Finalidade principal | Rota declarada no DRF | Step de uso | Maturidade |
|---|---|---|---|---|---|
| BUR-001 | BC Protege+ (SRC Banco Central) | Consulta de restrição de abertura de conta | Via Travelex JD (SOAP), rota decidida em `registros/decisoes.md` D-002 | Step 2 (bloqueante) | Em Revisão |
| BUR-002 | Receita Federal | Status de CPF e CNPJ | Direta pela Guardline, rota decidida em `registros/decisoes.md` D-003 | Step 2 | Em Revisão |
| BUR-003 | BigData Corp | PEP, mídias negativas, sanções, processos, Google Mídias | Direta pela Guardline | Step 4 stages 2 e 3 | Em Revisão |
| BUR-004 | PH3A | PEP, compliance, sanções (fallback mútuo com BigData) | Direta pela Guardline | Step 4 stages 2 e 3 | Em Revisão |
| BUR-005 | DataRuder | Resolução 6 (R6) e restrições financeiras graves | Direta pela Guardline | Step 4 stage 1 (blocking) | Em Revisão |
| BUR-006 | Nethone | Biometria comportamental (device fingerprint, padrão de digitação, navegação) | Direta pela Guardline (SDK no ONP + API) | Step 2 a Step 4 (coleta contínua) | Em Revisão |
| BUR-007 | GoodGuys SOCC | Base positiva interna Travelex | Via Travelex (`EP-TVX-006`) | Step 4 | Proposto (`IDD-EPT-TVX-OPEN-001`) |
| BUR-008 | BadGuys SOCC | Lista restritiva interna Travelex | Via Travelex (`EP-TVX-005`) | Step 2 (bloqueante) | Proposto |
| BUR-009 | Correios / ViaCEP | Validação de endereço por CEP | Via Travelex (`EP-TVX-018`) | Step 3 | Proposto (escolha do provedor pendente) |
| BUR-010 | Listas de sanções internacionais (CSNU, OFAC, HMT, OFSI, UN, UE) | Verificação de sanções | Via BigData e PH3A (agregadores) | Step 4 stage 1 | Em Revisão |

### 8.2 Política de timeout, retry, circuit breaker e fallback por bureau

A política específica (valores numéricos por bureau) é formalizada em adendo, conforme `DEP-FBK-001`, `DSP-BUR-001` a `DSP-BUR-006`. Classificação estrutural:

| Categoria | Comportamento em falha | Bureaux aplicáveis |
|---|---|---|
| Bloqueante sem fallback | Esgotados os retries, o fluxo é interrompido com mensagem genérica ao cliente. | BC Protege+ na verificação inicial (`DEP-FBK-002`, `DSP-BUR-003`). |
| Fallback gracioso com par recíproco | Se o primeiro falha, o segundo assume; se ambos falham, o caso é encaminhado à N1 Cadastro como caso de verificação inconclusa. | BigData Corp e PH3A operam em par recíproco (`DSP-BUR-002`). |
| Fallback gracioso isolado | Falha após retries permite prosseguir com flag de verificação inconclusa. | DataRuder, Nethone, GoodGuys SOCC, BadGuys SOCC, Receita Federal, CEP, listas de sanções agregadas. |

### 8.3 Pontos de detalhamento

Itens em aberto originados neste capítulo estão em [`registros/pendencias.md`](../registros/pendencias.md). `IDD-BUR-OPEN-001` foi fechado em 2026-04-17 pelas decisões D-002 (BC Protege+) e D-003 (Receita Federal) em `registros/decisoes.md`.
