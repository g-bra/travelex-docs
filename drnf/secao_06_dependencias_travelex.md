# DRNF, Seção 6: Dependências da Travelex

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
0.2|2026-04-23|Guardline|Conversão para formato compacto; padronização de metadata; referências a "Anexo J" substituídas por [`registros/incertezas.md`](../registros/incertezas.md). Valores numéricos por endpoint (SLA, timeouts, retries) remetem a [`registros/pendencias.md`](../registros/pendencias.md) H-30.
0.1|2026-04-15|Guardline|Versão inicial.

## 6. Dependências da Travelex

A plataforma Guardline depende operacionalmente de sistemas e processos mantidos pela Travelex para cumprir os SLAs e as garantias assumidas neste DRNF. Esta seção define o conjunto mínimo de comportamentos que a Travelex DEVE oferecer nas superfícies que a Guardline consome e os aspectos operacionais da Travelex cuja indisponibilidade ou atraso afetam o fluxo de onboarding. A Guardline não prescreve a implementação interna dos sistemas Travelex; a seção trata exclusivamente das obrigações de interface, SLAs de resposta, propagação de identificadores, recepção de webhooks e avisos prévios em alterações.

Os requisitos desta seção são simétricos aos da Seção 5. Quando a Seção 5 compromete a Guardline a propagar `trace_id` e `request_id` em chamadas à Travelex, esta seção exige que a Travelex ecoe esses identificadores na resposta. Quando a Seção 5 descreve o contrato da API Guardline consumida pela Travelex, esta seção descreve o contrato espelhado da API Travelex consumida pela Guardline. Valores numéricos específicos de latência, disponibilidade, timeouts e retries por endpoint, quando ainda não acordados, estão consolidados em [`registros/pendencias.md`](../registros/pendencias.md) H-30 e [`registros/incertezas.md`](../registros/incertezas.md) J-09, e DEVEM ser formalizados em adendo antes da primeira entrega em produção.

### 6.1 Princípios gerais

A Travelex expõe à Guardline duas classes de interface: endpoints REST que a Guardline chama (API Travelex) e endpoints HTTPS que recebem os webhooks emitidos pela Guardline. Essas interfaces DEVEM oferecer níveis de proteção compatíveis com os padrões adotados pela Guardline na Seção 3. Alterações de contrato seguem regime de aviso prévio espelhado ao da Guardline.

ID|Requisito|Nível
---|---|---
DEP-TVX-001|As interfaces da Travelex consumidas pela Guardline (API Travelex e endpoints de webhook) DEVEM oferecer criptografia em trânsito (TLS 1.3, `SEG-TLS-001`), autenticação mútua (mTLS) e segregação por ambiente compatíveis com os requisitos da Seção 3.|MUST
DEP-TVX-002|Alterações no contrato das interfaces da Travelex (URL, formato de payload, semântica de código HTTP, autenticação, tamanhos, regras de validação) DEVEM ser comunicadas à Guardline com antecedência mínima de 90 dias, simétrica à política de versionamento da Guardline em `INT-VER-003`.|MUST
DEP-TVX-003|A Travelex DEVE manter documentação técnica atualizada de cada interface exposta à Guardline, incluindo contrato OpenAPI quando aplicável, limites, códigos de retorno e exemplos de payload.|MUST
DEP-TVX-004|A Travelex DEVE designar pontos de contato técnicos e operacionais para tratar provisionamento, alteração, incidente e escalonamento relacionados às interfaces integradas.|MUST

### 6.2 API Travelex: contrato e SLA de latência

A API Travelex consumida pela Guardline cobre, no mínimo, as seguintes famílias de endpoint: consulta e registro no SOCC; abertura, consulta e encerramento de conta no Matera; cálculo de VDO no SAGA/GDAE; habilitação de operações via TEDCIP no Change; liberação de IB Reais para pessoa física e pessoa jurídica; execução de procedimento NAT quando aplicável a conta ADM; consulta à lista BadGuys SOCC; consulta ao BC Protege+; e disparo de canais de comunicação ao cliente (e-mail, SMS, WhatsApp) nas jornadas B2C e Parceiro.

A latência-alvo por endpoint DEVE ser acordada individualmente e formalizada em adendo antes da entrada em produção. Enquanto essa formalização não ocorrer, a Guardline opera com os valores propostos consolidados em [`registros/incertezas.md`](../registros/incertezas.md) J-09 e classifica desvios como degradação de SLA.

ID|Requisito|Nível
---|---|---
DEP-API-001|A API Travelex consumida pela Guardline DEVE seguir as mesmas convenções de formato adotadas pela Guardline: JSON em `application/json; charset=utf-8`, caminhos versionados, timestamps em UTC com offset explícito e precisão de milissegundos conforme §1.4.3.|MUST
DEP-API-002|Cada endpoint da API Travelex DEVE ter SLA de latência P95 e P99 acordado e registrado em adendo, valores consolidados em [`registros/pendencias.md`](../registros/pendencias.md) H-30. Desvio sustentado acima do SLA DEVE ativar o tratamento de falha definido em 6.4.|MUST
DEP-API-003|Payloads de erro da API Travelex DEVEM expor código semântico, mensagem clara e identificadores de correlação (`request_id`, `trace_id`), permitindo que a Guardline abra chamado pontual sobre o evento exato.|MUST
DEP-API-004|Endpoints que envolvam escrita com efeito externo (abertura de conta, encerramento, registro no SOCC, criação TEDCIP, disparo de comunicação ao cliente) DEVEM aceitar `Idempotency-Key` fornecido pela Guardline e seguir a semântica descrita em `INT-IDM-001` a `INT-IDM-007`.|MUST
DEP-API-005|Endpoints cujo processamento é essencialmente assíncrono DEVEM retornar HTTP 202 Accepted com identificador do recurso criado e documentar explicitamente como a conclusão é comunicada (webhook reverso, polling, consulta por ID).|MUST
DEP-API-006|A API Travelex DEVE autenticar a Guardline por mTLS (`SEG-MTLS-001`). Quando houver camada adicional (API Key, bearer token), o escopo e a política de rotação DEVEM ser registrados em adendo.|MUST
DEP-API-007|A API Travelex DEVE aplicar rate limiting por credencial, com resposta HTTP 429 e header `Retry-After`. Limites DEVEM ser dimensionados à volumetria real da Guardline e comunicados em adendo.|MUST

### 6.3 Disponibilidade dos sistemas Travelex

A disponibilidade dos sistemas Travelex é fator determinante da disponibilidade total da plataforma de onboarding. Endpoints classificados como bloqueantes no DRF (por exemplo, o BC Protege+ na verificação inicial) DEVEM ter SLO superior ao da plataforma como um todo. Endpoints com fallback gracioso permitem degradação suave, com geração de caso na mesa para tratamento manual.

Valores numéricos de SLO por sistema estão consolidados em [`registros/pendencias.md`](../registros/pendencias.md) H-30 (propostas Guardline: 99,9% para sistemas bloqueantes, 99,5% para demais; sujeitos a formalização).

ID|Requisito|Nível
---|---|---
DEP-SLA-001|Cada sistema Travelex consumido pela Guardline DEVE ter SLO de disponibilidade acordado e registrado em adendo, com janela de medição mensal.|MUST
DEP-SLA-002|Sistemas classificados como bloqueantes (BC Protege+ na verificação inicial, SOCC em operações críticas do pipeline) DEVEM ter SLO de disponibilidade superior ao SLO da plataforma Guardline como um todo.|MUST
DEP-SLA-003|A Travelex DEVE notificar a Guardline sobre janelas planejadas de manutenção em qualquer endpoint consumido, com antecedência mínima de 15 dias corridos e descrição do impacto esperado.|MUST
DEP-SLA-004|Em incidente não planejado, a Travelex DEVE comunicar a Guardline por canal operacional acordado, informando o endpoint afetado, início da indisponibilidade, impacto observado e ETA de restabelecimento quando conhecido.|MUST
DEP-SLA-005|Guardline e Travelex DEVEM manter inventário conjunto dos endpoints consumidos, com classificação de criticidade (bloqueante, degradação suave), SLO atribuído, dependência no fluxo de onboarding e contato técnico responsável. O inventário DEVE ser revisto ao menos semestralmente.|MUST

### 6.4 Timeout, retry, circuit breaker e fallback Guardline

Quando a API Travelex falha ou extrapola SLA, a Guardline aplica política documentada por endpoint. Operações bloqueantes interrompem o fluxo com mensagem genérica ao cliente. Operações com fallback gracioso prosseguem com flag explícita e geram caso na mesa da CMP para tratamento manual. A política cobre timeout individual, número de retries com backoff e jitter, circuit breaker por endpoint e registro forense da falha.

Valores numéricos por endpoint (timeout, retries, parâmetros de backoff e circuit breaker) são consolidados em [`registros/pendencias.md`](../registros/pendencias.md) H-30 e formalizados em adendo.

ID|Requisito|Nível
---|---|---
DEP-FBK-001|A Guardline DEVE aplicar, em toda chamada à API Travelex, timeout explícito, número máximo de retries e backoff exponencial com jitter. Os valores por endpoint são definidos em adendo (H-30) e revisados conforme evolução de SLA.|MUST
DEP-FBK-002|Endpoints bloqueantes (consulta ao BC Protege+ na verificação inicial, demais endpoints que a Travelex classifique como bloqueantes em adendo) DEVEM seguir política de retry limitada. Esgotadas as tentativas, o fluxo de onboarding é interrompido, o cliente recebe mensagem genérica e a Guardline gera flag operacional para acompanhamento.|MUST
DEP-FBK-003|Endpoints com fallback gracioso (consulta ao SOCC, consulta à Receita Federal via Travelex, consulta à lista BadGuys, consultas a bureaux mediadas pela Travelex) DEVEM permitir que o fluxo prossiga quando indisponíveis após retries. O caso resultante recebe flag explícita de verificação inconclusa e é encaminhado ao N1 Cadastro para análise manual conforme DRF.|MUST
DEP-FBK-004|A Guardline DEVE implementar padrão circuit breaker por endpoint da API Travelex, abrindo o circuito após N falhas em janela configurada e executando fast-fail até transição para half-open. Os parâmetros (N, janela, tempo em half-open) são documentados por endpoint em adendo (H-30).|MUST
DEP-FBK-005|Toda falha de chamada à API Travelex (timeout, erro 5xx, erro de conexão, SLA excedido) DEVE gerar registro forense com `trace_id`, `request_id`, endpoint, duração observada, código de erro recebido e ação de fallback aplicada, para consulta posterior em investigação.|MUST
DEP-FBK-006|Degradação sustentada de um endpoint Travelex (falhas recorrentes em janela configurada, latência P95 sistematicamente acima do SLA) DEVE disparar alerta operacional com severidade proporcional ao impacto, escalando conforme política de incidente descrita no Anexo G.|MUST
DEP-FBK-007|Operações pendentes em decorrência de fallback (por exemplo, registro no SOCC que não foi concluído) DEVEM ser retentadas automaticamente após restabelecimento do endpoint, preservando a idempotência via `Idempotency-Key` original, sem duplicar efeito.|MUST

### 6.5 Endpoints de webhook da Travelex

Os endpoints que a Travelex expõe para receber webhooks da Guardline DEVEM cumprir os mesmos padrões exigidos em 3.2 e 5.7: mTLS, validação de assinatura HMAC com janela de tolerância de 5 minutos, processamento idempotente, ack HTTP 2xx em até 30 segundos. Alterações de configuração seguem aviso prévio de 15 dias, coordenado para minimizar acúmulo em DLQ na Guardline.

ID|Requisito|Nível
---|---|---
DEP-WHK-001|A Travelex DEVE expor endpoints de webhook HTTPS com TLS 1.3 ou superior e autenticação mútua mTLS, conforme `SEG-TLS-001` e `SEG-MTLS-001`.|MUST
DEP-WHK-002|A Travelex DEVE validar a assinatura HMAC-SHA256 de cada webhook recebido conforme `SEG-HMC-001` a `SEG-HMC-004`, rejeitando requests com assinatura inválida ou com `timestamp` fora da janela de 5 minutos em relação ao relógio do receptor.|MUST
DEP-WHK-003|A Travelex DEVE responder HTTP 2xx em até 30 segundos para confirmar recebimento do webhook. Processamento pesado no lado Travelex DEVE ocorrer de forma assíncrona após o ack.|MUST
DEP-WHK-004|A Travelex DEVE implementar processamento idempotente dos webhooks, apoiado em `execution_id`, `request_id` da emissão e no estado corrente do caso, tolerando reentrega sem duplicar efeito (contraparte do modelo at-least-once definido em `INT-WHK-005`).|MUST
DEP-WHK-005|Alteração do endpoint de webhook da Travelex (URL, certificado, política de ack, mudanças no consumo) DEVE ser comunicada à Guardline com antecedência mínima de 15 dias e coordenada em janela que minimize acúmulo de eventos em DLQ.|MUST
DEP-WHK-006|A Travelex DEVE manter observabilidade local sobre taxa de recebimento, taxa de erro, latência de ack e rejeições por assinatura, disponível para compartilhamento com a Guardline em investigação.|MUST
DEP-WHK-007|A Travelex DEVE tratar a ordem dos webhooks por estado agregado e `timestamp` do evento, respeitando o modelo sem garantia de ordem definido em `INT-WHK-006`.|MUST

### 6.6 Propagação de trace_id e request_id pela Travelex

A contraparte do requisito `INT-TRC-005` da Seção 5: a Travelex ecoa, nas respostas da API Travelex, os identificadores recebidos da Guardline, registra-os em seus próprios logs e propaga-os quando encaminha internamente para seus sistemas. Sem essa simetria, a observabilidade ponta a ponta é perdida no cruzamento de fronteira.

ID|Requisito|Nível
---|---|---
DEP-TRC-001|A API Travelex DEVE ecoar `trace_id` e `request_id` recebidos da Guardline, nas respostas HTTP, tanto em headers dedicados (`X-Guardline-Trace-Id`, `X-Guardline-Request-Id`) quanto, quando houver payload de resposta, em campos correspondentes do envelope.|MUST
DEP-TRC-002|A Travelex DEVE registrar `trace_id` e `request_id` em seus próprios logs de aplicação e em telemetria, permitindo correlação cross-boundary em investigação conjunta.|MUST
DEP-TRC-003|Quando a Travelex encaminhar a requisição a um sistema interno (por exemplo, chamada ao Matera ou ao SOCC), a propagação de `trace_id` e `request_id` DEVE ser preservada na cadeia interna, mantendo o contexto de origem.|MUST
DEP-TRC-004|Identificadores gerados internamente pela Travelex (`travelex_trace`, `travelex_request` ou equivalentes) DEVEM ser retornados à Guardline em campos dedicados distintos, preservando os identificadores Guardline originais intactos.|MUST
DEP-TRC-005|A Travelex DEVERIA adotar formato W3C Trace Context (header `traceparent`) na propagação interna, facilitando interoperabilidade com ferramentas de APM (cross-ref `INT-TRC-007`).|SHOULD

### 6.7 Processos operacionais da Travelex

Parte do fluxo de onboarding depende de decisões humanas ou governança na Travelex. Indisponibilidade ou atraso nesses processos suspende o avanço do caso até a ação pendente. Esta subseção lista as classes principais e estabelece o SLA estrutural de resposta. Valores numéricos por classe são formalizados em adendo ([`registros/pendencias.md`](../registros/pendencias.md) H-30).

ID|Requisito|Nível
---|---|---
DEP-OPR-001|A Travelex DEVE designar ponto de contato responsável por aprovações operacionais que bloqueiam fluxos da plataforma, incluindo aprovação de bloqueio de conta por KYC vencido (Step 8 do DRF), alterações em parâmetros do motor FPP (Seção 10 deste DRNF), promoção de releases e homologação de changelog.|MUST
DEP-OPR-002|Cada classe de aprovação operacional DEVE ter SLA de resposta acordado em adendo (valores consolidados em [`registros/pendencias.md`](../registros/pendencias.md) H-30), com métricas mensais de cumprimento compartilhadas entre Guardline e Travelex.|MUST
DEP-OPR-003|A configuração de parâmetros do FPP (matrizes, pesos, thresholds, listas Bloqueio/Permissão/Monitoramento/Revisão, GoodGuys, ABR) segue o fluxo de aprovação em três níveis definido na Seção 10, com execução formal pela Travelex nas alçadas apropriadas.|MUST
DEP-OPR-004|Em incidente de segurança ou de privacidade, a Travelex, na condição de controladora (`LGP-OPR-001`), é responsável pela comunicação ao titular, à ANPD e às autoridades aplicáveis. A Guardline fornece suporte forense e evidência conforme Anexo G.|MUST
DEP-OPR-005|Canais de comunicação ao cliente final (e-mail, SMS, WhatsApp) são operados pela Travelex. A Guardline emite eventos via webhook e a Travelex executa a comunicação, preservando `execution_id`, `trace_id` e base de dados da controladora.|MUST
DEP-OPR-006|O atendimento ao cliente final (dúvidas sobre status, contestações, solicitações de retomada) é responsabilidade da Travelex. A Guardline presta suporte técnico à Travelex conforme documento de suporte separado, fora do escopo deste DRNF.|MUST
DEP-OPR-007|Exercício dos direitos do titular (LGPD art. 18) é operado pela Travelex junto ao cliente e encaminhado à Guardline via API dedicada descrita em `LGP-DIR-001` a `LGP-DIR-008`, com SLA interno Guardline de 15 dias corridos.|MUST
DEP-OPR-008|Mudanças regulatórias que afetem regras de risco, matrizes, ABR, listas ou fluxos (por exemplo, atualização de CMN, BCB ou LGPD) DEVEM disparar revisão conjunta entre Guardline e Travelex, com atualização coordenada de parâmetros e, quando necessário, do DRF.|MUST
