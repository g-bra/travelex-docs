# Registro de pendências

Itens cuja definição operacional final depende de decisão externa, tipicamente da Travelex. Este arquivo consolida o antigo Anexo H do DRNF e os itens "OPEN" de natureza pendência que estavam distribuídos nas tabelas "Pontos de detalhamento" dos capítulos do IDD.

A segmentação primária é por artefato de origem; dentro de cada artefato, as entradas seguem a numeração original. Itens resolvidos migram para `decisoes.md` e deixam de aparecer aqui.

## Controle do documento

| Campo | Valor |
|---|---|
| Versão | 0.1 |
| Data | 2026-04-17 |
| Status | Em elaboração |
| Autoria | Guardline |

## DRNF

Itens originados no Documento de Requisitos Não Funcionais. A numeração `H-*` é preservada da versão anterior (DRNF Anexo H até 0.2).

| # | Item | Contexto | Referência | Proposta Guardline | Status |
|---|---|---|---|---|---|
| H-01 | Tipo de conta (CC, ADM, NC) | Critério decisório para roteamento pós-aprovação (Step 5 do DRF) não formalizado. Impacta escolha entre abertura Matera, procedimento NAT ou criação TEDCIP em Change. | DRF Step 5, `DEP-OPR-001` | Matriz decisória por perfil de cliente e segmento, com default conservador. | Aberto |
| H-02 | Riscos e prazos de Re-KYC | Duas dimensões a acertar com a Travelex. Primeira, prazos: valores atuais no DRF (Baixo 3 anos, Médio 2 anos, Alto 1 ano; VOSTRO 1 ano) são declarados como configuráveis, sem limites inferior e superior formalizados. Segunda, critério de atribuição de nível de risco para efeito de Re-KYC: o DRF não deixa explícito se o nível é idêntico ao score do motor FPP calibrado no onboarding, se é reavaliado periodicamente, ou se há matriz própria de Re-KYC distinta. | DRF Step 8, Seção 10, `DSP-REF-001..005` | Manter prazos do DRF como default com limites de `[6 meses, 5 anos]` configuráveis pela Diretoria PLD. Adotar, como critério interino, o nível de risco vigente do último ciclo de decisão, revisto em cada Re-KYC. | Aberto |
| H-03 | Thresholds GoodGuys | Workflow permissivo (ALLOW 0-399, REVIEW 400-699, BLOCK 700+) mencionado como exemplo no DRF, sem valores oficializados. | DRF Step 4, Seção 10 | Valores do exemplo como default, com faixa configurável. | Aberto |
| H-04 | Critérios de hit em N1 e N2 | Parametrizáveis por Diretoria PLD, sem conjunto inicial formalizado. | DRF Step 6, Seção 10 | Conjunto inicial proposto com base no DRF, a ser revisado conforme primeira janela operacional. | Aberto |
| H-05 | Alçadas de reclassificação de score | Autorização para reclassificar score por analista N1 e N2 PLD conforme alçadas da Diretoria PLD. Faixas e limites não formalizados. | DRF Step 6, `AUD-LOG-003` | Proposta de três faixas de alçada: analista, supervisor, diretor. | Aberto |
| H-06 | Porte de empresa para VDO VOSTRO | VDO majorado por N2 PLD para VOSTRO, sem tabela de majoração por porte declarada. | DRF Step 5 e 6, `DEP-OPR-003` | Tabela proposta por faixa de faturamento e classe VOSTRO. | Aberto |
| H-07 | Procedimento NAT | Detalhes técnicos do procedimento interno da Travelex para abertura de conta ADM não descritos. | DRF Step 5, `DEP-OPR-001` | Aguardando contrato técnico e SLA da Travelex. | Aberto |
| H-08 | Inatividade para encerramento comercial | Critério de elegibilidade para encerramento por desinteresse comercial (quantos meses sem operação) não definido. | DRF Encerramento, `DEP-OPR-001` | Proposta de 12 meses sem operação como default, configurável. | Aberto |
| H-09 | Contratos SOCC (RF-API-005) e Matera (RF-API-006) | Integrações SOCC Registro e Matera Abertura declaradas como "a definir" no DRF. Contrato técnico não formalizado. | DRF Step 5, `DEP-API-002` | Contrato REST JSON alinhado a §1.4.3, com idempotência e propagação de identificadores. | Aberto |
| H-11 | OPERTVX-1772 (Liberação IB PJ) | Referenciado no DRF Comercial, sem ticket no lote analisado. | Tickets Jira | Aguardando confirmação ou criação. | Aberto |
| H-12 | GoodGuys SOCC | Integração declarada como "a definir" no DRF, sem critério de ativação do workflow permissivo. | DRF Step 4 | Proposta de ativação por flag SOCC e histórico positivo configurável. | Aberto |
| H-13 | Raiz CNPJ (filial versus matriz), contrato Travelex | Responsabilidade decidida (ver `decisoes.md` D-004): consulta ao SOCC pelos 8 primeiros dígitos é responsabilidade Travelex. Pendência residual: formalização do endpoint Travelex que consulta o SOCC por raiz do CNPJ. | DRF Step 2; `decisoes.md` D-004 | Abertura de story OPERTVX e adendo de contrato REST. | Aberto |
| H-14 | Refresh de listas restritivas | Cadência e regime de reprocessamento de clientes ativos em atualização de sanções, BadGuys e Receita Federal. | Seção 8.7 do DRNF, `DSP-REF-001..005` | Proposta de sanções diário, Receita semanal, BadGuys em tempo real via push; reprocessamento com roteamento conforme lista atualizada. | Aberto |
| H-15 | Prazos de pendência por tipo | Prazos padrão para pendência `DOCUMENTO`, `INFORMAÇÃO`, `ESCLARECIMENTO` não formalizados. | DRF Step 7 | Proposta de 7 dias, 14 dias e 30 dias (arquivamento) como default, configuráveis por tipo. | Aberto |
| H-16 | Classificações de crimes financeiros | Lista de classificações para processos judiciais, inquéritos policiais e mandados de prisão, marcada como pendente pela Travelex. | DRF Step 4 | Aguardando definição da Travelex. | Aberto |
| H-17 | Mensagens específicas por tipo de reprovação | Mensagens de reprovação a exibir ao cliente em cada classe, definidas em tempo de implantação. | DRF Step 2 e Step 5 | Propostas de mensagens genéricas alinhadas ao princípio anti tipping-off. | Aberto |
| H-18 | Tipo de cliente "MF - automações" | Classificação mencionada como pendente de esclarecimento pela Travelex. | DRF | Aguardando esclarecimento. | Aberto |
| H-19 | Autoridade de desmascarar PII em logs | Papel autorizado e processo de aprovação para desmascarada em contexto de investigação. | `SEG-LOG-004`, `LGP-DIR-006` | Proposta de Auditor Guardline com Compliance Travelex em par, com registro em log privilegiado. | Aberto |
| H-20 | Volumetria acordada | Throughput-alvo (TPS, onboardings por dia, split por canal, pico sazonal, concorrência de analistas). | Seção 7.4 do DRNF, `incertezas.md` | Proposta conservadora baseada em estimativa inicial, revisável após primeira janela operacional. | Aberto |
| H-21 | Concorrência e unicidade de onboarding | Tratamento de mesmo CPF ou CNPJ em canais paralelos e retomada em dispositivo distinto. | Seção 3.8 do DRNF, `incertezas.md` | Proposta de bloqueio por SOCC "Em Análise", com timeout de 24h para sessão ativa. | Aberto |
| H-22 | SLAs da API Travelex por endpoint | Valores de P95 e P99 por endpoint Travelex consumido pela Guardline. | `DEP-API-002`, `incertezas.md` | Valores estruturais propostos na Seção 6 e numéricos em adendo. | Aberto |
| H-23 | SLO de disponibilidade por sistema Travelex | SLO mensal por sistema (SOCC, Matera, Change, IB, SAGA/GDAE, NAT, TEDCIP). | `DEP-SLA-001` | Proposta de 99,9% para sistemas bloqueantes e 99,5% para demais. | Aberto |
| H-24 | Calendário de blackout Travelex | Janelas operacionais críticas para composição do blackout conjunto de deploy. | `MUD-JAN-002` | Proposta de último dia útil do mês, primeiros 2 dias úteis e vésperas de feriado. | Aberto |
| H-25 | Canal formal de incidente | Telefones de emergência, e-mail dedicado, portal de tickets e canal síncrono acordados entre partes. | `INC-CAN-001` | Aguardando designação pela Travelex. | Aberto |
| H-26 | Pontos de contato por classe | Responsáveis técnicos e operacionais por interface, por aprovação operacional e por incidente. | `DEP-TVX-004`, `DEP-OPR-001` | Aguardando designação pela Travelex. | Aberto |
| H-27 | Padrão específico de mascaramento em logs | Regra por tipo de dado (por exemplo, quantos dígitos de CPF exibir). | `SEG-LOG-003` | Proposta detalhada a ser consolidada com Travelex, ver `aprofundamentos.md`. | Aberto |
| H-28 | Semântica do 12º segmento PJ "PJ Comum" | Resumo Executivo do DRF lista 15 jornadas totais (4 tipos), das quais 12 PJ: "PJ Comum" mais 11 específicos. A relação exata entre "PJ Comum" e os 11 específicos não está formalizada: bucket inicial, 12º destino distinto ou caminho fallback. Impacta roteamento interno, matriz de scoring aplicável e documentação por segmento. | DRF Resumo Executivo, DRF JORNADAS_POR_SEGMENTO_PJ | Adotar interinamente "PJ Comum" como 12º segmento distinto, sujeito à matriz de risco PJ genérica, com elevação a segmento específico em classificação subsequente se aplicável. | Aberto |
| H-29 | Existência de Analista N2 Cadastro | O DRF menciona exclusivamente "N1 Cadastro" e o "Gerente de Cadastro" como par de four-eyes, sem registro de "N2 Cadastro". PLD tem N1 e N2 simétricos; Cadastro aparenta ter apenas N1. A ausência pode ser design proposital ou gap de escopo. Impacta taxonomia de papéis no RBAC da CMP, mapeamento de alçadas e a tabela de atores humanos. | DRF Step 6, Compliance PLD; IDD §2.3.1; `contradicoes.md` I-20 | Operar em MVP com a taxonomia atual do DRF (apenas N1 Cadastro e Gerente). Confirmar formalmente com Travelex se N2 Cadastro é necessário; se sim, abrir complemento ao DRF e ao DRNF. | Aberto |

## IDD

Itens originados no Integration Design Document. A numeração `IDD-*` é preservada do capítulo e seção originais. Itens decididos em 2026-04-17 (ver `decisoes.md`) foram removidos desta tabela.

| # | Origem | Descrição | Proposta ou contexto | Referência |
|---|---|---|---|---|
| IDD-CNL-OPEN-001 | IDD §3 | Camada adicional de autenticação na API Travelex além de mTLS. | A formalizar em adendo. | `DEP-API-006`, H-09, `incertezas.md` J-08 |
| IDD-CNL-OPEN-002 | IDD §3 | Gateway único versus múltiplos endpoints de webhook na Travelex. | Em paralelo a `IDD-CTX-OPEN-005`, já migrado para `incertezas.md`. | H-25 |
| IDD-CNL-OPEN-003 | IDD §3 | Mecanismo do endpoint de ack dos webhooks (síncrono com processamento mínimo ou puramente de registro). | DRNF define SLA de 30 segundos; Travelex confirma escolha. | `INT-WHK-010`, `DEP-WHK-003` |
| IDD-CNL-OPEN-004 | IDD §3 | Política de disparo de canais cliente em cada evento (qual evento dispara e-mail, SMS ou WhatsApp, com template no idioma selecionado). | Decisão Travelex. | `DEP-OPR-005`, H-17 |
| IDD-CNL-OPEN-005 | IDD §3 | Conteúdo das mensagens genéricas em cenários anti tipping-off (BLOCK, bloqueio por KYC vencido, encerramento compulsório). | Redação Travelex. | H-17 |
| IDD-EPT-TVX-OPEN-001 | IDD §5 | Contratos completos para os 9 endpoints Travelex em estado Proposto. | Formalizar em adendo. | H-01, H-06, H-07, H-09, `incertezas.md` J-07, J-08 |
| IDD-EPT-TVX-OPEN-002 | IDD §5 | Desbloqueio de OPERTVX-1771, localização ou criação de OPERTVX-1772. | Pendência reduzida: Raiz CNPJ foi decidida em D-004, resta IB PF (OPERTVX-1771) e IB PJ (OPERTVX-1772). | H-10 (equivalente a OPERTVX-1771 vazio), H-11 |
| IDD-EPT-TVX-OPEN-003 | IDD §5 | Natureza do procedimento NAT (endpoint síncrono, operacional assíncrono ou combinação). | Travelex formalizar. | H-07 |
| IDD-EPT-TVX-OPEN-006 | IDD §5 | Estratégia para Matera em caso de falha em aprovação final (rollback, compensação ou flag com análise manual). | Detalhado no Arquivo 3, Capítulo 11; decisão conjunta. | `DEP-FBK-007` |
| IDD-EVT-OPEN-002 | IDD §6 | Eventos adicionais potencialmente necessários (por exemplo, `onboarding.risk_level_changed`, `onboarding.dossier_regenerated`). | Decisão conjunta Guardline e Travelex. | — |
| IDD-EVT-OPEN-004 | IDD §6 | `secure_link_url` em `onboarding.pending` para B2C: formato, validade, token embutido, canal de entrega. | Guardline gera; Travelex entrega. | H-25 |
| IDD-EVT-OPEN-005 | IDD §6 | Evento dedicado por motivo de encerramento (`onboarding.suspended` com `suspension_reason` distintos ou eventos dedicados). | Padronizar em OpenAPI. | DRF Encerramento |
| IDD-BUR-OPEN-002 | IDD §8 | Valores numéricos de timeout, retries e backoff por bureau. | Formalizar em adendo. | `DEP-FBK-001`, `incertezas.md` J-09 |
| IDD-BUR-OPEN-003 | IDD §8 | Ativação e critérios do workflow permissivo GoodGuys. | Definição Travelex. | H-12 |
| IDD-BUR-OPEN-004 | IDD §8 | Cadência e regime de reprocessamento após atualização de listas restritivas. | Espelha H-14. | H-14, `DSP-REF-001..005` |
| IDD-SEQ-S1-OPEN-004 | IDD §9 S1 | Tratamento de ABA FATCA em cliente estrangeiro (quando, em paralelo ou por evento separado). | Pendência Travelex. | DRF Step 5 |
| IDD-SEQ-S1-OPEN-005 | IDD §9 S1 | Tratamento de falha na cadeia pós-aprovação (rollback, flag, compensação incremental). | Decisão conjunta. | `DEP-FBK-007` |
| IDD-SEQ-S2-OPEN-001 | IDD §9 S2 | Critério exato para emissão de `onboarding.blocked` versus `onboarding.rejected`. | Proposta: `blocked` para hits bloqueantes absolutos (R6, sanções confirmadas, ABR proibida); `rejected` para score acima do threshold. Homologar. | `IDD-EVT-OPEN-002` |
| IDD-SEQ-S2-OPEN-002 | IDD §9 S2 | Período de carência para novo cadastro após BLOCK. | Pendência Travelex. | H-17 |
| IDD-SEQ-S2-OPEN-003 | IDD §9 S2 | Conteúdo exato da mensagem genérica ao cliente em BLOCK automático. | Travelex redação. | `IDD-CNL-OPEN-005` |
| IDD-SEQ-S3-OPEN-002 | IDD §9 S3 | Webhooks intermediários em reclassificações. | Proposta: apenas decisão final; reclassificações ficam em Dossiê e em logs. | `AUD-LOG-003` |
| IDD-SEQ-S3-OPEN-003 | IDD §9 S3 | Alertas proativos à Travelex quando caso em REVIEW excede SLA. | Proposta: alerta via painel operacional, sem webhook dedicado. | `REP-AUD-002` |
| IDD-SEQ-S4-OPEN-001 | IDD §9 S4 | Geração do `secure_link_url`: formato, token, expiração, canal, template visual. | Espelha `IDD-EVT-OPEN-004`. | — |
| IDD-SEQ-S4-OPEN-002 | IDD §9 S4 | Prazos default por tipo de pendência. | Pendência Travelex. | H-15 |
| IDD-SEQ-S4-OPEN-003 | IDD §9 S4 | Arquivamento automático em não resposta: evento dedicado ou apenas atualização interna. | Proposta: emitir `onboarding.pending` com status "expired" ou evento específico `onboarding.pending_expired`. | `IDD-EVT-OPEN-002` |
| IDD-SEQ-S5-OPEN-001 | IDD §9 S5 | Semântica de `actionType: UPDATE` em `POST /api/v1/onboarding/sessions` ou endpoint dedicado. | Decisão de contrato. | `EP-GL-002` |
| IDD-SEQ-S5-OPEN-002 | IDD §9 S5 | Política de escalonamento de canal por nível de alerta. | Espelha `IDD-CNL-OPEN-004`. | — |
| IDD-SEQ-S5-OPEN-003 | IDD §9 S5 | Comunicação ao parceiro ou comercial quando cliente não inicia atualização Re-KYC. | Webhook dedicado ou painel. | DRF Step 8 |
| IDD-SEQ-S6-OPEN-001 | IDD §9 S6 | Endpoint Guardline para registrar bloqueio após aprovação da Diretoria. Candidato: `PATCH /api/v1/onboarding/executions/{id}/suspend`. | Formalizar em contrato. | DRF Step 8 |
| IDD-SEQ-S6-OPEN-002 | IDD §9 S6 | SLA de aprovação da Diretoria Travelex. | Pendência Travelex. | `DEP-OPR-002` |
| IDD-SEQ-S6-OPEN-003 | IDD §9 S6 | Mecânica de desbloqueio pós-Re-KYC: reutilizar `onboarding.rekyc_approved` ou criar `onboarding.unsuspended`. | Padronizar. | `INT-WHK-004` |
| IDD-SEQ-S6-OPEN-004 | IDD §9 S6 | Política se cliente ficar em estado bloqueado por período prolongado (migração para encerramento compulsório). | Decisão conjunta. | DRF Encerramento |
| IDD-SEQ-S7-OPEN-001 | IDD §9 S7 | Endpoint Guardline para abrir caso de encerramento voluntário. Candidato: `POST /api/v1/onboarding/closures`. | Formalizar em contrato. | DRF Encerramento |
| IDD-SEQ-S7-OPEN-002 | IDD §9 S7 | Propagação interna Travelex em encerramento (ordem entre Matera, SOCC, Change; tratamento de falha). | Decisão Travelex. | OPERTVX-1768 |
| IDD-SEQ-S7-OPEN-003 | IDD §9 S7 | Política em caso de pendência identificada por N1 em encerramento (suspensão temporária, retomada automática ou manual). | Decisão Travelex. | DRF Encerramento |
| IDD-SEQ-S8-OPEN-001 | IDD §9 S8 | Gatilhos automáticos do motor para encerramento compulsório. | Decisão conjunta. | `DSP-REF-002` |
| IDD-SEQ-S8-OPEN-002 | IDD §9 S8 | Evento dedicado `onboarding.compulsory_closure_opened` versus reutilização de `onboarding.suspended` em estados intermediários. | Padronizar em OpenAPI. | `IDD-EVT-OPEN-002` |
| IDD-SEQ-S8-OPEN-003 | IDD §9 S8 | Redação da mensagem genérica ao cliente em encerramento compulsório. | Travelex redação. | `IDD-CNL-OPEN-005` |
| IDD-SEQ-S9-OPEN-001 | IDD §9 S9 | Critério exato de inatividade para desinteresse comercial. | Proposta: 12 meses; homologar. | H-08 |
| IDD-SEQ-S9-OPEN-003 | IDD §9 S9 | Conteúdo da mensagem ao cliente em encerramento por desinteresse. | Travelex redação. | `IDD-CNL-OPEN-005` |
| IDD-ORC-OPEN-002 | IDD §10 | Evento adicional dedicado `onboarding.closure_initiated` para abertura de caso de encerramento pelo motor. | Decisão de contrato. | `IDD-SEQ-S8-OPEN-002` |
| IDD-ERR-OPEN-001 | IDD §11 | Parâmetros numéricos (N de falhas, tamanho de janela, backoff inicial, jitter, timeout em half-open) por endpoint. | Formalizar em adendo. | `DEP-FBK-001`, `incertezas.md` J-09 |
| IDD-ERR-OPEN-002 | IDD §11 | Política de compensação em falha de cadeia pós-aprovação Travelex. | Proposta: flag operacional com análise manual, sem rollback automático. Decisão conjunta. | `IDD-SEQ-S1-OPEN-005` |
| IDD-ERR-OPEN-003 | IDD §11 | Reprocessamento de DLQ: interface, papel autorizado, SLA de reenvio. | Guardline decide e publica. | `INT-WHK-009` |
| IDD-PRI-OPEN-002 | IDD §12 | Critério de go-live: quais fases DEVEM estar completas para primeiro cliente em produção. | Proposta: Fases 1, 2, 3 completas; Fase 4 suficiente para um perfil em pelo menos um tipo de conta. | Decisão conjunta |
| IDD-DAT-OPEN-002 | IDD §13 | Regras de mascaramento por tipo de campo em logs e relatórios. | Espelha H-27. | `incertezas.md` J-05 |
| IDD-DAT-OPEN-003 | IDD §13 | Política de exportação de Dossiê para a Travelex (sob demanda, em lote, em eventos específicos). | Decisão conjunta. | `LGP-DOS-002`, `LGP-DOS-003` |
| IDD-DAT-OPEN-004 | IDD §13 | Estrutura JSON estruturada acompanhando o Dossiê PDF. | Formalizar em adendo. | `LGP-DOS-002` |

## Histórico de alterações

| Versão | Data | Autor | Alterações |
|---|---|---|---|
| 0.1 | 2026-04-17 | Guardline | Versão inicial. Consolidação do antigo DRNF Anexo H (29 itens H-01..H-29) com os itens de natureza pendência originados no IDD (descrições curtas da Lista Mestre do Arquivo 4 §14.1, preservando IDs `IDD-*-OPEN-*`). Itens decididos em 2026-04-17 (cinco, de IDD-CTX-OPEN-001 a 004 e respectivas cascatas) foram omitidos desta tabela e registrados em `decisoes.md`. |
