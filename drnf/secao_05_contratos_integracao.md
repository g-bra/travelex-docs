# DRNF, Seção 5: Contratos de integração

Documento de Requisitos Não Funcionais. Projeto de Onboarding Travelex Bank sobre plataforma Guardline.

## Controle do documento

Campo|Valor
---|---
Versão|0.2
Data|2026-04-23
Status|Proposto
Autoria|Guardline

## Histórico de alterações

Versão|Data|Autor|Alterações
---|---|---|---
0.2|2026-04-23|Guardline|Correção em `INT-ERR-008`: catálogo específico dos 9 códigos de erro do iframe migrado para [`registros/aprofundamentos.md`](../registros/aprofundamentos.md) K.1, preservando o requisito estrutural no DRNF. Valores numéricos da política de retry de webhook em `INT-WHK-007` passam a referenciar [`registros/pendencias.md`](../registros/pendencias.md) H-30. Conversão para formato compacto; padronização de metadata.
0.1|2026-04-15|Guardline|Versão inicial.

## 5. Contratos de integração

Esta seção define o contrato técnico entre a plataforma Guardline e a Travelex em três superfícies: a API REST consumida pela Travelex, os webhooks emitidos pela Guardline para endpoints da Travelex e o iframe do ONP renderizado no frontend da Travelex. Os requisitos aqui são normativos sobre a forma do contrato: versionamento, formato, códigos, idempotência, rastreamento e entrega. Os controles de segurança que protegem esse contrato (mTLS, API Key, HMAC, HSTS, CSP, device posture) estão na Seção 3 e são referenciados por ID estável. Os requisitos simétricos sobre o lado Travelex do contrato (endpoints de webhook expostos pela Travelex, SLA de resposta da API Travelex, propagação de trace) estão na Seção 6.

Dois princípios atravessam todas as superfícies. O primeiro é rastreamento ponta a ponta: cada fluxo de onboarding carrega um `trace_id` persistido desde a criação da sessão até o encerramento do caso, e cada chamada HTTP carrega um `request_id` único. Ambos são propagados entre Guardline, Travelex e bureaux, ecoados em toda resposta e gravados em todos os logs. O segundo é idempotência: toda operação de escrita aceita `Idempotency-Key` e garante efeito único mesmo sob reenvio. Esses dois princípios são a base da observabilidade confiável, da recuperação controlada após falha e da auditoria forense em incidente.

### 5.1 API REST Guardline: princípios de contrato

A API Guardline é REST sobre HTTP/1.1 ou HTTP/2, JSON como formato de payload, versionada no caminho. A intenção é oferecer um contrato previsível, legível e estável ao longo do tempo, com semântica HTTP explícita e sem ambiguidade sobre formato de dados, tamanhos e unidades.

ID|Requisito|Nível
---|---|---
INT-API-001|A API Guardline DEVE seguir estilo REST, com recursos nomeados por substantivo no plural (`/sessions`, `/executions`, `/notifications`) e métodos HTTP semanticamente corretos (GET para leitura, POST para criação, PATCH para atualização parcial, PUT para substituição, DELETE para remoção).|MUST
INT-API-002|Payloads de request e response DEVEM ser JSON, com `Content-Type: application/json; charset=utf-8`.|MUST
INT-API-003|Todo endpoint DEVE estar em caminho versionado com prefixo `/api/v{N}/`, conforme política definida em 5.3.|MUST
INT-API-004|Campos de data sem hora DEVEM seguir ISO 8601 no formato `YYYY-MM-DD`. Timestamps DEVEM seguir o formato `YYYY-MM-DDTHH:MM:SS.sss+00:00`, em UTC com offset explícito e precisão obrigatória de milissegundos (exemplo: `2026-04-15T10:45:00.123+00:00`). A grafia `Z` para offset zero NÃO DEVE ser utilizada.|MUST
INT-API-005|Documentos numéricos (CPF, CNPJ), valores monetários, telefones e demais tipos seguem as representações definidas em `§1.4.3`.|MUST
INT-API-006|Cada endpoint DEVE declarar tamanho máximo de payload. Excesso de tamanho DEVE resultar em HTTP 413 com mensagem informativa do limite aplicável.|MUST
INT-API-007|Uploads de documento (imagens, PDF, anexos regulatórios) DEVEM aceitar os formatos suportados pela jornada (PDF, JPG, PNG), com limite individual máximo de 8 MB por arquivo. Excessos resultam em HTTP 413.|MUST
INT-API-008|A API Guardline DEVE aplicar rate limiting por credencial (API Key) e por endpoint, com limites configurados conforme o caso de uso. Excesso DEVE resultar em HTTP 429 com header `Retry-After`.|MUST
INT-API-009|Operações cujo processamento é essencialmente assíncrono DEVEM retornar HTTP 202 Accepted, com referência ao recurso criado (por exemplo, `execution_id`) e indicação de que a decisão final será entregue por webhook.|MUST
INT-API-010|Toda resposta HTTP DEVE incluir header `X-Guardline-Request-Id` (obrigatório, conforme 5.6), `X-Guardline-Trace-Id` (obrigatório quando a requisição estiver associada a uma execução de onboarding) e `X-Guardline-Api-Version` (versão do contrato que serviu a resposta).|MUST
INT-API-011|Requisições à API Guardline DEVEM autenticar-se conforme `SEG-AUT-001` (API Key no header `X-API-Key` somada a certificado mTLS).|MUST

### 5.2 Versionamento e deprecação

Alterações retrocompatíveis convivem dentro da mesma versão maior; breaking changes exigem nova versão. Duas versões adjacentes convivem por no mínimo 12 meses a partir do lançamento da posterior, e a deprecação de uma versão é anunciada com pelo menos 90 dias de antecedência. A especificação OpenAPI da Guardline é a referência normativa do contrato e serve de insumo para contract tests do integrador.

ID|Requisito|Nível
---|---|---
INT-VER-001|A versão maior da API (`v1`, `v2`, ...) DEVE compor a URL. Alterações retrocompatíveis dentro da mesma versão são permitidas; breaking changes exigem nova versão.|MUST
INT-VER-002|Duas versões maiores adjacentes (n e n+1) DEVEM conviver em paralelo em produção por período mínimo de 12 meses a partir da data de disponibilização da versão n+1.|MUST
INT-VER-003|A deprecação de uma versão DEVE ser formalmente anunciada com antecedência mínima de 90 dias em relação à data-alvo de remoção, por canal acordado com a Travelex.|MUST
INT-VER-004|São alterações retrocompatíveis admissíveis dentro da mesma versão maior, entre outras: inclusão de campo opcional em response; inclusão de parâmetro opcional em request; inclusão de novo endpoint; inclusão de novo código de erro em categoria já conhecida; inclusão de valor em enum somente se o integrador já for preparado para ignorar valores desconhecidos.|MUST
INT-VER-005|São alterações não retrocompatíveis, que exigem nova versão maior, entre outras: remoção ou renomeação de campo; alteração de tipo ou formato de campo existente; alteração semântica de código HTTP; alteração de nome de endpoint; alteração de regra de validação que rejeite payload antes aceito.|MUST
INT-VER-006|A Guardline DEVE manter especificação OpenAPI na versão 3.x atualizada para cada versão maior suportada, acessível à Travelex em canal estável.|MUST
INT-VER-007|Cada release do contrato DEVE ser acompanhado de changelog formal, com descrição das alterações, classificação retrocompatível ou breaking, cronograma de deprecação quando aplicável e orientação de migração.|MUST
INT-VER-008|A Travelex DEVERIA adotar contract tests automatizados consumindo a OpenAPI da Guardline, detectando desvios antes da promoção em produção.|SHOULD

### 5.3 Paginação, ordenação e filtros

Endpoints de coleção oferecem paginação por parâmetros explícitos, ordenação estável e filtragem semântica. A Guardline reserva-se o direito de expor paginação por cursor opaco em endpoints de alta volumetria, quando a paginação por offset deixar de ser confiável em presença de inserções concorrentes.

ID|Requisito|Nível
---|---|---
INT-PAG-001|Endpoints de coleção DEVEM suportar paginação por parâmetros de query `page` e `per_page`. Default: `page=1`, `per_page=50`. Máximo: `per_page=200`.|MUST
INT-PAG-002|Respostas paginadas DEVEM incluir os campos `total`, `page`, `per_page`, `total_pages` e um array de itens no campo `data`.|MUST
INT-PAG-003|Ordenação DEVE ser suportada via parâmetro `sort` no formato `field:direction` (por exemplo, `sort=created_at:desc`). Em caso de empate no campo ordenado, a ordenação DEVE ser estável por identificador único (tiebreaker).|MUST
INT-PAG-004|Filtros DEVEM ser expostos como parâmetros de query com nomes semânticos (`status=pending`, `flow_type=kyc`). Combinação de filtros na mesma requisição DEVE ser interpretada como AND lógico.|MUST
INT-PAG-005|A Guardline DEVERIA oferecer, em endpoints de alta volumetria, paginação por cursor opaco (`cursor`, `next_cursor`, `previous_cursor`) como alternativa à paginação por offset.|SHOULD

### 5.4 Códigos HTTP, formato de erro e catálogo

Códigos HTTP seguem semântica padrão. Todo erro retorna um envelope JSON canônico com `request_id` para correlação com logs. Mensagens expostas ao integrador são claras e acionáveis, sem revelação de detalhes internos.

A Guardline DEVE manter catálogo versionado dos códigos de erro semânticos em uso, publicado junto com a OpenAPI. O catálogo atualmente em uso na superfície do iframe, bem como o plano de normalização completa por domínio, está consolidado em [`registros/aprofundamentos.md`](../registros/aprofundamentos.md) K.1.

ID|Requisito|Nível
---|---|---
INT-ERR-001|Respostas de sucesso DEVEM usar códigos HTTP 2xx, com a semântica padrão: 200 OK, 201 Created, 202 Accepted (processamento assíncrono), 204 No Content (sem corpo).|MUST
INT-ERR-002|Respostas de erro DEVEM usar códigos HTTP 4xx (erro do cliente) ou 5xx (erro do servidor), com a semântica padrão: 400 Bad Request, 401 Unauthorized, 403 Forbidden, 404 Not Found, 409 Conflict, 413 Payload Too Large, 422 Unprocessable Entity, 429 Too Many Requests, 500 Internal Server Error, 503 Service Unavailable.|MUST
INT-ERR-003|Payload de erro DEVE seguir o envelope canônico: `{"error": true, "message": string, "code": string, "request_id": string}`. Campos opcionais (`details`, `retry_after`, `field_errors`) DEVEM ser declarados em OpenAPI quando utilizados.|MUST
INT-ERR-004|Payload de sucesso DEVE seguir o envelope canônico: `{"error": false, "data": object}`, preservando compatibilidade entre sucesso e erro.|MUST
INT-ERR-005|Mensagens de erro expostas ao integrador DEVEM ser claras e acionáveis, sem expor stack trace, componente interno, caminho de código ou identificador de dependência. O diagnóstico profundo DEVE ser alcançado por consulta ao `request_id` em logs.|MUST
INT-ERR-006|Respostas 429 Too Many Requests DEVEM incluir header `Retry-After` com o tempo em segundos após o qual nova tentativa é aceitável.|MUST
INT-ERR-007|Respostas 503 Service Unavailable DEVEM incluir, quando possível, header `Retry-After`.|MUST
INT-ERR-008|A Guardline DEVE manter catálogo versionado de códigos de erro semânticos, publicado junto com a OpenAPI. O catálogo em uso na superfície do iframe está preservado em [`registros/aprofundamentos.md`](../registros/aprofundamentos.md) K.1, e a normalização completa por domínio (autenticação, validação, integração Travelex, bureaux, biometria, upload, regras de negócio, PLD, mesa) permanece como trabalho subsequente no mesmo registro.|MUST

### 5.5 Rastreamento ponta a ponta

Cada fluxo de onboarding tem `trace_id` único e persistente; cada requisição HTTP tem `request_id` único. Ambos são propagados cross-boundary (Guardline, Travelex, bureaux), ecoados em todas as respostas e registrados em todos os logs. Esse é o substrato que sustenta observabilidade, investigação em incidente e auditoria regulatória.

ID|Requisito|Nível
---|---|---
INT-TRC-001|Toda requisição HTTP à API Guardline DEVE ter `request_id` único (UUID v4 ou equivalente). Se o cliente enviar header `X-Request-Id`, a Guardline DEVE adotá-lo e ecoá-lo na resposta. Caso contrário, a Guardline DEVE gerar o valor e retornar no header `X-Guardline-Request-Id`.|MUST
INT-TRC-002|Toda execução de onboarding, ao ser criada, DEVE receber `trace_id` único (UUID v4 ou equivalente) gerado pela Guardline e persistido. O `trace_id` identifica o fluxo completo do caso, ao longo de todas as requisições, webhooks, chamadas a bureaux e chamadas à API Travelex executadas no seu contexto.|MUST
INT-TRC-003|O `trace_id` e o `request_id` DEVEM estar presentes em toda resposta HTTP (headers `X-Guardline-Trace-Id`, `X-Guardline-Request-Id`), em todo webhook emitido (headers equivalentes e campos no payload), em todo log estruturado da plataforma, em todo evento PostMessage emitido pelo ONP e em toda mensagem de fila interna.|MUST
INT-TRC-004|O `trace_id` e o `request_id` DEVEM ser propagados em toda chamada que a Guardline faça a sistemas Travelex e a bureaux externos, via headers padronizados (`X-Guardline-Trace-Id`, `X-Guardline-Request-Id`), permitindo correlação cross-boundary.|MUST
INT-TRC-005|Os endpoints da API Travelex consumidos pela Guardline DEVEM ecoar `trace_id` e `request_id` em suas respostas. O requisito simétrico sobre a Travelex está em `DEP-TVX-TRC-001` na Seção 6.|MUST
INT-TRC-006|Respostas de erro DEVEM incluir `request_id` e, quando aplicável, `trace_id`, permitindo que a Travelex abra chamado com a Guardline apontando exatamente o evento a investigar.|MUST
INT-TRC-007|A plataforma DEVERIA adotar formato W3C Trace Context (header `traceparent`) em adição aos headers nominais da Guardline, facilitando interoperabilidade com ferramentas de APM de mercado.|SHOULD
INT-TRC-008|Logs de cliente e de operador (CMP) DEVEM referenciar apenas `execution_id`, `trace_id` e `request_id`, preservando `SEG-TKN-003` quanto à não exposição de tokens de sessão.|MUST

### 5.6 Idempotência

Toda operação de escrita aceita idempotency key. Reenvio seguro dentro da janela produz o mesmo resultado da primeira execução, evitando efeito duplicado em caso de falha de rede ou timeout. Requisições sem efeito colateral não exigem idempotency key.

ID|Requisito|Nível
---|---|---
INT-IDM-001|Toda operação de escrita com efeito externo (criação de sessão, reenvio de link do representante, submissão de resposta a pendência, registro de decisão, atualização de cadastro, registro de consentimento) DEVE aceitar header `Idempotency-Key` fornecido pelo cliente.|MUST
INT-IDM-002|Recebidas duas ou mais requisições com o mesmo `Idempotency-Key` dentro da janela de retenção, apenas a primeira DEVE produzir efeito; as subsequentes DEVEM retornar o mesmo resultado da primeira, sem duplicar o efeito.|MUST
INT-IDM-003|A janela de retenção de `Idempotency-Key` DEVE ser de no mínimo 24 horas a partir da primeira chegada, permitindo reenvio seguro em cenários de falha prolongada do cliente. Valor numérico específico para endpoints de alta volumetria pode ser consolidado em adendo conforme [`registros/pendencias.md`](../registros/pendencias.md) H-30.|MUST
INT-IDM-004|`Idempotency-Key` DEVE ser string de até 128 caracteres, gerada pelo cliente com entropia suficiente para garantir unicidade prática (por exemplo, UUID v4).|MUST
INT-IDM-005|A resposta a reenvio idempotente DEVE ser distinguível da primeira execução por campo dedicado (por exemplo, `replayed: true`), para fins de observabilidade.|MUST
INT-IDM-006|Requisições GET e outras operações sem efeito colateral NÃO DEVEM exigir `Idempotency-Key`. Se a key for enviada, DEVE ser aceita sem efeito colateral adicional.|MUST
INT-IDM-007|Conflito de `Idempotency-Key` com payload divergente da requisição original DEVE resultar em HTTP 409 Conflict com código de erro específico, sem execução do novo efeito.|MUST

### 5.7 Webhooks

Webhooks são o canal autoritativo para decisões de ciclo de vida do onboarding. Trafegam sobre mTLS e são assinados com HMAC-SHA256 conforme Seção 3. A entrega segue modelo at-least-once e não garante ordem; a idempotência do processamento no lado da Travelex é parte do contrato. Falhas são retentadas com backoff e, esgotadas as tentativas, o evento é movido para dead-letter queue com alerta operacional. Os valores numéricos específicos da política de retry (backoff inicial, fator, jitter, nº máximo de tentativas, janela total) são defaults estruturais cujos valores efetivos são consolidados em adendo conforme [`registros/pendencias.md`](../registros/pendencias.md) H-30.

ID|Requisito|Nível
---|---|---
INT-WHK-001|A Guardline DEVE emitir webhooks HTTP POST para endpoints expostos pela Travelex, notificando eventos de ciclo de vida do onboarding.|MUST
INT-WHK-002|O payload DEVE ser JSON e incluir no mínimo os campos `event`, `execution_id`, `trace_id`, `request_id`, `timestamp` e `data`. Novos campos DEVEM seguir a política de versionamento em 5.2.|MUST
INT-WHK-003|Webhooks DEVEM trafegar sobre mTLS (`SEG-MTLS-001`) e ser assinados conforme `SEG-HMC-001` a `SEG-HMC-006`.|MUST
INT-WHK-004|Os eventos canônicos emitidos são, no mínimo: `onboarding.approved`, `onboarding.rejected`, `onboarding.blocked`, `onboarding.completed`, `onboarding.pending`, `onboarding.pending_response_received`, `onboarding.rekyc_reminder`, `onboarding.rekyc_expired`, `onboarding.rekyc_approved`, `onboarding.suspended`. A inclusão de novos eventos segue a política de versionamento em 5.2.|MUST
INT-WHK-005|A entrega de webhooks segue garantia at-least-once: a Travelex PODE receber o mesmo evento mais de uma vez em cenário de retry. A idempotência do processamento no lado Travelex é responsabilidade da controladora, apoiada pelo `execution_id` e pelo `request_id` do evento.|MUST
INT-WHK-006|A ordem de entrega dos webhooks NÃO é garantida. A Travelex DEVE tratar os eventos por agregação de estado mais recente, utilizando o `timestamp` do evento e o estado corrente do `execution_id` como referência.|MUST
INT-WHK-007|A Guardline DEVE retentar webhooks em caso de falha (timeout, erro 5xx, erro de conexão, assinatura rejeitada), com backoff exponencial e jitter. Valores estruturais propostos: backoff inicial 1 minuto, fator 2, jitter até 30%, até 12 tentativas ao longo de 24 horas. Valores efetivos em adendo conforme [`registros/pendencias.md`](../registros/pendencias.md) H-30.|MUST
INT-WHK-008|Webhooks que esgotarem a política de retry DEVEM ser movidos para dead-letter queue (DLQ), com alerta operacional emitido ao painel Guardline e à Travelex.|MUST
INT-WHK-009|A Guardline DEVE prover à Travelex interface para reenviar webhooks em DLQ após correção do endpoint receptor. O reenvio manual NÃO DEVE reiniciar automaticamente o ciclo de retry; é operação explícita com registro auditável.|MUST
INT-WHK-010|O endpoint de ack da Travelex DEVE responder HTTP 2xx em até 30 segundos para confirmar recebimento. Respostas 2xx sem processamento síncrono efetivo DEVEM ser idempotentes no lado Travelex e declaradas como tais em adendo de integração.|MUST
INT-WHK-011|Alteração pela Travelex do endpoint de webhook (URL, certificado, política de ack) DEVE ser comunicada à Guardline com antecedência mínima de 15 dias e coordenada em janela que minimize acúmulo em DLQ.|MUST
INT-WHK-012|Eventos em DLQ DEVEM ser retidos pelo período de retenção aplicável aos dados do caso (`LGP-RET-001`), permitindo reenvio tardio mediante solicitação formal.|MUST

### 5.8 Iframe do ONP: eventos PostMessage e ciclo de sessão

O iframe do ONP comunica-se com o container Travelex por PostMessage em protocolo documentado. Os eventos cobrem o ciclo do cliente no fluxo: carregamento, mudança de step, conclusão, bloqueio, erro e reajuste de altura. O evento `completed` indica conclusão da submissão pelo cliente e início do processamento. A decisão final do caso é autoridade exclusiva dos webhooks (`onboarding.approved`, `onboarding.rejected`, `onboarding.blocked`). Os controles de segurança do iframe (CSP, frame-ancestors, Permissions-Policy, validação de origem) estão na Seção 3.

ID|Requisito|Nível
---|---|---
INT-IFR-001|O iframe do ONP DEVE emitir eventos PostMessage no formato canônico `{"source": "guardline-onboarding", "event": string, "payload": object}`.|MUST
INT-IFR-002|Os eventos PostMessage canônicos emitidos pelo ONP DEVEM cobrir, no mínimo: `ready` (iframe carregado, token resolvido, primeiro step renderizado); `step-changed` (cliente avançou ou retornou, com `executionId`, `stepId`, `stepIndex`, `totalSteps`); `completed` (cliente submeteu último step, processamento em curso); `blocked` (regra de segurança disparou, com `executionId` e `reason`); `error` (erro técnico, com `executionId`, `code`, `message`); `height-changed` (altura do conteúdo mudou, com `height` em pixels).|MUST
INT-IFR-003|O evento `completed` DEVE ser interpretado pela Travelex como conclusão da submissão do cliente e início do processamento. A decisão final da jornada é autoridade exclusiva dos webhooks `onboarding.approved`, `onboarding.rejected` e `onboarding.blocked`.|MUST
INT-IFR-004|A Travelex DEVE validar a origem de todo evento PostMessage recebido, conforme `SEG-IFR-005`, antes de qualquer processamento.|MUST
INT-IFR-005|Cada evento PostMessage DEVE incluir `executionId` e `trace_id` do fluxo no payload, permitindo correlação com logs, webhooks e Dossiê.|MUST
INT-IFR-006|O ONP DEVE ajustar altura responsivamente e comunicar mudanças via `height-changed`, permitindo que o container Travelex redimensione o iframe sem necessidade de scroll interno.|MUST
INT-IFR-007|A sessão ativa do iframe DEVE seguir o ciclo de vida definido em `SEG-TKN-005` a `SEG-TKN-008`: sessão ativa de 24 horas, validade de link de 7 dias, múltiplas sessões interrompidas permitidas, sessão completa invalida o link permanentemente.|MUST
INT-IFR-008|O ONP DEVE oferecer mensagens de erro ao cliente em idioma detectado (pt-BR, en ou es, conforme Anexo F), sem exibir `request_id` ou `execution_id` na superfície visual principal. Esses identificadores DEVEM ser acessíveis a inspeção técnica para suporte.|MUST
INT-IFR-009|O atributo `sandbox` do iframe NÃO DEVE ser utilizado pela Travelex na renderização do ONP, conforme `SEG-IFR-004`.|MUST
