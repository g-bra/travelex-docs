# DRNF, Anexo A: Observabilidade

**Documento de Requisitos Não Funcionais**
**Projeto de Onboarding Travelex Bank sobre plataforma Guardline**

## Controle do documento

| Campo | Valor |
|---|---|
| Versão | 0.1 |
| Data | 2026-04-15 |
| Status | Em elaboração |
| Autoria | Guardline |

---

## Anexo A. Observabilidade

Este anexo detalha o regime de observabilidade técnica da plataforma Guardline. Os princípios gerais e os requisitos estruturais (trace_id e request_id ponta a ponta, logs de auditoria, retenção) estão no corpo do DRNF (Seções 5, 6 e 9); aqui o foco é o substrato operacional: logging estruturado, métricas técnicas, rastreamento distribuído, alertas, APM e correlação.

### A.1 Logging estruturado

Logs operacionais são distintos de logs de auditoria (Seção 9). Têm retenção menor, regime de acesso mais permissivo para operação e engenharia, e formato estruturado para consulta e correlação automática.

| ID | Requisito | Nível |
|---|---|---|
| OBS-LOG-001 | Todos os logs da plataforma Guardline DEVEM ser estruturados (JSON ou equivalente), com campos padronizados em todo o stack. | MUST |
| OBS-LOG-002 | Cada registro de log DEVE incluir, no mínimo: `timestamp` no formato canônico de §1.4.3, `level` (DEBUG, INFO, WARN, ERROR, CRITICAL), `service` (nome do componente emissor), `trace_id`, `request_id` e `execution_id` quando aplicáveis, `message` (texto principal) e `fields` (dados estruturados de contexto). | MUST |
| OBS-LOG-003 | Logs DEVEM aplicar mascaramento de PII conforme `SEG-LOG-001..005`, sem exceção operacional para facilitar depuração. | MUST |
| OBS-LOG-004 | A retenção de logs operacionais DEVE ser de no mínimo 90 dias em hot storage, com arquivamento em cold storage quando aplicável, e sem confundir com a retenção de logs de auditoria (10 anos, Seção 9). | MUST |
| OBS-LOG-005 | O volume de log emitido por requisição DEVE ser dimensionado para observabilidade efetiva, sem gerar ruído excessivo. Logs redundantes ou de altíssima cardinalidade DEVERIAM ser evitados. | SHOULD |
| OBS-LOG-006 | A plataforma DEVE suportar correlação de logs por `trace_id` em ferramenta de consulta unificada, permitindo reconstituição temporal de um fluxo completo de onboarding. | MUST |

### A.2 Métricas técnicas

Métricas cobrem latência, taxa de erro, saturação de recursos e profundidade de fila. Seguem convenções de nomenclatura consistentes e são expostas em formato compatível com ferramentas de mercado (Prometheus, OpenMetrics ou equivalente).

| ID | Requisito | Nível |
|---|---|---|
| OBS-MET-001 | A plataforma DEVE emitir métricas técnicas por componente, cobrindo latência em percentis (P50, P95, P99), taxa de erro por classe (4xx, 5xx, timeout), throughput (requisições por segundo), saturação (CPU, memória, fila) e disponibilidade observada. | MUST |
| OBS-MET-002 | Métricas DEVEM ser expostas em formato compatível com coleta automatizada (Prometheus scrape, OpenMetrics ou equivalente), em endpoint interno protegido. | MUST |
| OBS-MET-003 | Métricas DEVEM ser retidas com granularidade adequada ao horizonte de análise: alta resolução no curto prazo (por exemplo, 1 segundo por 24 horas), agregação progressiva para janelas maiores. | MUST |
| OBS-MET-004 | A cardinalidade das labels DEVE ser controlada, evitando explosão combinatória em dimensões de alta variabilidade (por exemplo, `execution_id` NÃO DEVE ser label de métrica agregada). | MUST |
| OBS-MET-005 | Métricas de negócio relevantes a compliance e decisão (volume ALLOW/REVIEW/BLOCK, tempo médio por step, taxa de reclassificação) são tratadas no Anexo B (Telemetria de produto), com exposição dedicada. | MUST |

### A.3 Rastreamento distribuído

O rastreamento distribuído é o substrato que transforma `trace_id` em observação acionável. A plataforma adota formato OpenTelemetry e propaga o contexto de trace por todos os componentes Guardline, pela fronteira com a Travelex e pelos bureaux consumidos.

| ID | Requisito | Nível |
|---|---|---|
| OBS-TRC-001 | A plataforma DEVE adotar OpenTelemetry como framework de rastreamento distribuído, com instrumentação em todos os componentes Guardline (API, FPP, CMP, Kevin IA, OCR IA, workers). | MUST |
| OBS-TRC-002 | O contexto de trace DEVE ser propagado em toda chamada síncrona e assíncrona entre componentes Guardline, em formato W3C Trace Context (`traceparent`, `tracestate`). | MUST |
| OBS-TRC-003 | A propagação do contexto cross-boundary (Guardline para Travelex e para bureaux) DEVE ocorrer via headers acordados (`X-Guardline-Trace-Id`, `X-Guardline-Request-Id` e, quando disponível, `traceparent`), conforme `INT-TRC-004` e `DEP-TRC-001`. | MUST |
| OBS-TRC-004 | Spans DEVEM ser nomeados e tagueados de forma consistente, com atributos que permitam filtragem por serviço, operação, endpoint, status e resultado. | MUST |
| OBS-TRC-005 | A amostragem de traces DEVE ser configurável, com taxa plena (100%) em sandbox e taxa adaptativa em produção, preservando taxa plena para requisições em erro, requisições acima de threshold de latência e requisições envolvidas em incidente ativo. | MUST |
| OBS-TRC-006 | Traces DEVEM ser retidos por no mínimo 30 dias, com a possibilidade de congelamento pontual para evidência em investigação forense (cross-ref `AUD-FOR-002`). | MUST |

### A.4 Alertas e SLIs

Alertas derivam de SLIs (Service Level Indicators) declarados por componente, com limiares alinhados aos SLOs da Seção 8. Alertas operacionais são diferenciados por severidade, direcionados por rota apropriada e documentam runbook de resposta.

| ID | Requisito | Nível |
|---|---|---|
| OBS-ALR-001 | A plataforma DEVE declarar SLIs por componente, com limiares alinhados aos SLOs de disponibilidade e latência das Seções 7 e 8. | MUST |
| OBS-ALR-002 | Alertas DEVEM ser diferenciados por severidade (S1 crítico, S2 alto, S3 médio, S4 baixo), com rotas de notificação distintas (por exemplo, S1 e S2 acionam plantão; S3 e S4 entram em fila de investigação). | MUST |
| OBS-ALR-003 | Cada alerta DEVE ter runbook associado, acessível ao plantão, com descrição de sintomas, diagnóstico esperado, ações imediatas e critérios de escalonamento. | MUST |
| OBS-ALR-004 | Alertas falsos ou repetitivos DEVEM ser revisados periodicamente, com ajuste de limiar ou supressão justificada, preservando confiabilidade do canal. | MUST |
| OBS-ALR-005 | Alertas correlacionados a degradação de bureau ou de sistema Travelex DEVEM ser destacados como tal, informando origem do problema e impacto observado no fluxo Guardline. | MUST |

### A.5 APM e painel operacional

A plataforma DEVE ter APM (Application Performance Monitoring) com cobertura ponta a ponta, painel operacional consolidado e capacidade de correlacionar logs, métricas e traces a partir de qualquer ponto de partida (request_id, trace_id, execution_id).

| ID | Requisito | Nível |
|---|---|---|
| OBS-APM-001 | A plataforma DEVE operar APM com cobertura de todos os componentes críticos, com visão de dependências (service map), latência por operação, taxa de erro por operação e detalhamento por trace individual. | MUST |
| OBS-APM-002 | O painel operacional DEVE oferecer visão consolidada de saúde da plataforma, com indicadores de SLO, status de componentes, alertas ativos e eventos recentes. | MUST |
| OBS-APM-003 | A correlação entre logs, métricas e traces DEVE ser possível a partir de qualquer um dos três identificadores canônicos (`trace_id`, `request_id`, `execution_id`). | MUST |
| OBS-APM-004 | O acesso ao APM e ao painel operacional DEVE ser controlado por RBAC, com papéis distintos para engenharia, operação, compliance e auditoria. | MUST |
| OBS-APM-005 | A plataforma DEVERIA oferecer à Travelex acesso de leitura a painel operacional dedicado, com escopo pertinente ao tenant Travelex, para visibilidade compartilhada em incidente e em operação normal. | SHOULD |
