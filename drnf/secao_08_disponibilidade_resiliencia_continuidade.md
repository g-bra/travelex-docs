# DRNF, Seção 8: Disponibilidade, resiliência e continuidade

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
0.2|2026-04-23|Guardline|Correções: (a) `DSP-RTO-*` cenário "queda de instância" e cenário "perda lógica" deixam de usar descritores vagos ("Minutos", "Variável") e passam a remeter a [`registros/pendencias.md`](../registros/pendencias.md) H-40 enquanto aguardam número mensurável formalizado. (b) `DSP-SLO-*` e demais valores numéricos passam a referenciar H-30. (c) `DSP-REF-004` passa a apontar para [`registros/incertezas.md`](../registros/incertezas.md) em lugar do antigo "Anexo J". Conversão para formato compacto; padronização de metadata.
0.1|2026-04-15|Guardline|Versão inicial.

## 8. Disponibilidade, resiliência e continuidade

Esta seção define os compromissos de disponibilidade dos componentes Guardline, os objetivos de recuperação após falha (RTO e RPO), o regime de backup e recuperação de desastres, a tolerância a falhas de bureaux externos e o tratamento de atualizações de listas restritivas. Os compromissos aqui são simétricos aos requisitos impostos à Travelex na Seção 6: ambas as partes operam com SLOs declarados, janelas de manutenção comunicadas com antecedência e procedimentos documentados para degradação e restabelecimento.

### 8.1 Princípios de continuidade

A plataforma opera com disponibilidade mensurável, caminhos de falha explícitos e recuperação planejada. Componentes críticos ao fluxo de decisão têm SLO superior ao da plataforma como um todo. Degradações graciosas são preferidas a interrupções súbitas quando o componente afetado permite fallback.

ID|Requisito|Nível
---|---|---
DSP-PRI-001|Cada componente da plataforma Guardline DEVE ter SLO de disponibilidade declarado, com janela de medição mensal e métrica pública à Travelex por meio de relatório operacional (Anexo C).|MUST
DSP-PRI-002|Componentes críticos ao fluxo de decisão (API Guardline, motor FPP, CMP em horário operacional, entrega de webhooks) DEVEM ter SLO superior ao SLO agregado da plataforma.|MUST
DSP-PRI-003|Falhas em componentes com fallback definido DEVEM resultar em degradação graciosa, com registro forense do evento e continuidade do fluxo conforme descrito nas seções específicas.|MUST

### 8.2 SLO de disponibilidade por componente

Os componentes abaixo têm SLO mensal declarado. Valores numéricos absolutos estão consolidados em [`registros/pendencias.md`](../registros/pendencias.md) H-30 e são formalizados em adendo antes da primeira entrega em produção. A agregação por componente é medida como razão entre tempo útil e tempo total da janela de referência, excluídas janelas de manutenção planejada e comunicada conforme 8.5.

Componente|Categoria|SLO estrutural
---|---|---
API Guardline (endpoints consumidos pela Travelex)|Crítico|Superior ao SLO agregado
Motor FPP (pipeline de scoring)|Crítico|Superior ao SLO agregado
CMP (mesa operacional, em horário operacional acordado)|Crítico|Superior ao SLO agregado
Entrega de webhook (da emissão ao POST na Travelex)|Crítico|Superior ao SLO agregado
ONP (iframe e link whitelabel)|Alto|Conforme SLO agregado
Kevin IA (geração de narrativa)|Apoio|Tolerante a indisponibilidade pontual
OCR IA (tipificação e extração)|Apoio com fallback manual|Tolerante a indisponibilidade pontual
API LGPD dedicada|Conforme SLA operacional|Conforme SLA operacional
Armazenamento de documentos|Crítico|Superior ao SLO agregado

ID|Requisito|Nível
---|---|---
DSP-SLO-001|A Guardline DEVE declarar e medir SLO de disponibilidade por componente, com valores formalizados em adendo antes da primeira entrega em produção (H-30).|MUST
DSP-SLO-002|A medição de disponibilidade DEVE ser baseada em métricas de saúde observadas (requisições bem-sucedidas sobre total, latência dentro do SLO, taxa de erro abaixo de limiar), sem depender apenas de verificação externa de liveness.|MUST
DSP-SLO-003|Degradação parcial (taxa de erro elevada abaixo do threshold de indisponibilidade, latência acima do P95 sem atingir timeout) DEVE ser registrada e incluída em relatório operacional como degradação, mesmo quando não contabilizada como downtime puro.|MUST

### 8.3 RTO e RPO diferenciados

Recovery Time Objective e Recovery Point Objective são diferenciados por cenário de falha. Queda de componente em região saudável recupera mais rápido do que queda regional, e perda lógica de dado (por exemplo, corrupção de escrita) tem tratamento específico com restauração seletiva.

Valores numéricos mensuráveis para os cenários "queda de instância" e "perda lógica" estão consolidados em [`registros/pendencias.md`](../registros/pendencias.md) H-40 (proposta Guardline: RTO P95 inferior a 5 minutos para queda de instância; limites por tipo de artefato para restauração seletiva em perda lógica).

Cenário de falha|RTO alvo|RPO alvo
---|---|---
Queda de instância ou processo em componente de aplicação|Pendente formalização em H-40 (proposta P95 inferior a 5 minutos)|Zero (sem perda de estado em andamento além do observável na transação)
Queda de zona de disponibilidade com failover automático|30 minutos|Inferior a 5 minutos
Queda regional com failover para região secundária|Inferior a 1 hora|Inferior a 15 minutos
Perda lógica de dado (corrupção de escrita, exclusão acidental)|Pendente formalização em H-40 (por tipo de artefato)|Inferior a 15 minutos (restauração pontual do artefato)

ID|Requisito|Nível
---|---|---
DSP-RTO-001|A plataforma DEVE cumprir RTO e RPO declarados por cenário de falha, medidos em exercícios periódicos de recuperação.|MUST
DSP-RTO-002|O RTO agregado para queda regional com failover para região secundária DEVE ser inferior a 1 hora, e o RPO correspondente DEVE ser inferior a 15 minutos.|MUST
DSP-RTO-003|A plataforma DEVE executar exercícios de recuperação ao menos semestralmente, com registro dos tempos observados, divergências em relação aos alvos e plano de correção quando houver desvio.|MUST
DSP-RTO-004|Exercícios de recuperação DEVEM incluir, a cada rodada, ao menos um cenário de perda lógica de dado com restauração seletiva a partir de backup, cobrindo banco de dados e armazenamento de documentos.|MUST

### 8.4 Backup, restore e teste periódico

O regime de backup cobre base de dados, armazenamento de documentos e artefatos de configuração. Todos os backups são criptografados, retidos por 10 anos, replicados em cópia off-site e testados mensalmente por restauração funcional. A retenção de backup coincide com a retenção legal de dados definida em `LGP-RET-001`, preservando a rastreabilidade do dado em todas as camadas.

ID|Requisito|Nível
---|---|---
DSP-BKP-001|Backups de banco de dados DEVEM ser realizados em cadência mínima diária, complementada por write-ahead log (WAL) ou equivalente, permitindo recuperação pontual (point-in-time recovery) dentro do RPO declarado.|MUST
DSP-BKP-002|Backups de armazenamento de documentos DEVEM ser realizados com mecanismo de versionamento ou snapshot, com frequência compatível com o RPO de documentos.|MUST
DSP-BKP-003|Todo backup DEVE ser criptografado em repouso com o mesmo padrão do dado em produção (`SEG-CRP-005`), sem downgrade de proteção.|MUST
DSP-BKP-004|Backups DEVEM ter cópia off-site, em região distinta da produção principal, com replicação cifrada e verificação de integridade.|MUST
DSP-BKP-005|A retenção de backups DEVE ser de no mínimo 10 anos, alinhada à retenção legal em `LGP-RET-001`. Backups mais antigos que o prazo DEVEM ser descartados de forma segura.|MUST
DSP-BKP-006|A Guardline DEVE executar teste de restore mensal sobre amostras representativas (banco de dados, armazenamento de documentos, configuração), com registro do tempo observado, integridade do dado restaurado e plano de correção em caso de falha.|MUST
DSP-BKP-007|O procedimento de restore DEVE ser documentado e auditável, com execução restrita a papéis autorizados e registro em log de acesso privilegiado (cross-ref Seção 9).|MUST
DSP-BKP-008|Restauração de dado que contenha PII DEVE respeitar os mesmos controles de acesso e de mascaramento aplicáveis ao dado em produção, sem criar exceção por tratar-se de artefato restaurado.|MUST

### 8.5 Estratégia de recuperação de desastres

A plataforma é desenhada para recuperação em região secundária em caso de desastre na região primária. O failover é coordenado com a Travelex, com comunicação explícita de início e fim, e critérios documentados para retorno à região original (failback).

ID|Requisito|Nível
---|---|---
DSP-DR-001|A plataforma DEVE operar em região primária com capacidade de failover para região secundária em caso de desastre, cumprindo os RTOs e RPOs declarados em 8.3.|MUST
DSP-DR-002|O plano de recuperação de desastres DEVE ser documentado, versionado e revisto ao menos anualmente, incluindo procedimento detalhado, responsáveis, canais de comunicação e critérios de acionamento.|MUST
DSP-DR-003|Em evento de desastre, a Travelex DEVE ser notificada conforme procedimento de incidente no Anexo G, com atualizações regulares até restabelecimento.|MUST
DSP-DR-004|Failback para a região primária após restabelecimento DEVE seguir procedimento próprio, com verificação de integridade de dados, sincronização de estado e janela de manutenção coordenada com a Travelex.|MUST
DSP-DR-005|Janelas planejadas de manutenção que impactem disponibilidade observável DEVEM ser comunicadas à Travelex com antecedência mínima de 15 dias corridos, com descrição do impacto esperado (simétrico a `DEP-SLA-003`).|MUST
DSP-DR-006|Exercícios de DR DEVEM ser executados ao menos anualmente, com escopo que inclua failover completo de região, validação de RTO e RPO e participação da Travelex quando envolver endpoint integrado.|MUST

### 8.6 Tolerância a falhas de bureaux externos

Bureaux externos (BigData Corp, PH3A, DataRuder, Nethone, listas de sanções, Receita Federal, Correios, ViaCEP, BC Protege+ quando mediado pela Travelex) são dependências operacionais da plataforma. Cada um tem política documentada de timeout, retry, circuit breaker e fallback. O tratamento é coerente com o da API Travelex (Seção 6), ajustado ao papel de cada bureau no pipeline. Valores numéricos por bureau estão em adendo ([`registros/pendencias.md`](../registros/pendencias.md) H-30).

ID|Requisito|Nível
---|---|---
DSP-BUR-001|Cada bureau externo consumido pela Guardline DEVE ter timeout explícito, número máximo de retries e backoff com jitter, definidos por adendo (H-30) e revistos conforme evolução do serviço do provedor.|MUST
DSP-BUR-002|Bureaux com fallback gracioso (BigData Corp e PH3A operando em par recíproco, DataRuder, Nethone, GoodGuys SOCC) DEVEM permitir que o fluxo prossiga quando indisponíveis após retries, com flag explícita de verificação inconclusa. O caso resultante é encaminhado ao N1 Cadastro para análise manual conforme DRF.|MUST
DSP-BUR-003|Bureaux classificados como bloqueantes no DRF (BC Protege+ na verificação inicial, quando mediado pela Travelex) DEVEM interromper o fluxo após esgotados os retries, com tratamento conforme `DEP-FBK-002`.|MUST
DSP-BUR-004|A Guardline DEVE aplicar circuit breaker por bureau, abrindo o circuito após N falhas em janela configurada e executando fast-fail até transição para half-open. Os parâmetros são documentados por bureau em adendo (H-30).|MUST
DSP-BUR-005|Degradação sustentada de bureau DEVE disparar alerta operacional, com severidade proporcional ao impacto observado (cross-ref Anexo G).|MUST
DSP-BUR-006|A Guardline DEVE manter inventário atualizado dos bureaux consumidos, com classificação de criticidade, política de fallback, SLA declarado do provedor e contato técnico, revisto ao menos semestralmente.|MUST
DSP-BUR-007|Operações pendentes em decorrência de fallback de bureau DEVEM ser retentadas automaticamente após restabelecimento, preservando a idempotência via identificador do caso e do request original.|MUST

### 8.7 Refresh de listas restritivas e reprocessamento

A atualização periódica de listas restritivas (sanções nacionais e internacionais, BadGuys SOCC, Receita Federal em eventos relevantes) pode impor revisão sobre clientes já aprovados e ativos. A cadência de refresh e o regime de reprocessamento são decisões conjuntas com a Travelex e estão pendentes de formalização em [`registros/incertezas.md`](../registros/incertezas.md) J-06 e [`registros/pendencias.md`](../registros/pendencias.md) H-14. O DRNF fixa a estrutura do controle.

ID|Requisito|Nível
---|---|---
DSP-REF-001|A Guardline DEVE manter mecanismo de refresh periódico das listas restritivas consumidas pelo motor FPP, com cadência acordada com a Travelex e formalizada em adendo.|MUST
DSP-REF-002|Atualizações de listas DEVEM disparar reavaliação dos clientes ativos sob o escopo da lista atualizada, com critérios configurados para determinar quando a reavaliação gera caso na mesa (N2 PLD para sanções, N1 Cadastro para Receita Federal, Fraude para BadGuys).|MUST
DSP-REF-003|O resultado do reprocessamento DEVE ser registrado com referência à versão da lista consultada, preservando auditabilidade histórica (cross-ref Seção 9).|MUST
DSP-REF-004|A cadência de refresh, os critérios de disparo de reavaliação e o fluxo na mesa são itens pendentes em [`registros/incertezas.md`](../registros/incertezas.md) J-06 e [`registros/pendencias.md`](../registros/pendencias.md) H-14, e DEVEM ser consolidados em adendo antes da primeira entrega em produção.|MUST
DSP-REF-005|Alteração emergencial de uma lista (por exemplo, inclusão de sanção internacional com vigência imediata) DEVE ser tratada em caminho prioritário, sem aguardar a cadência regular de refresh.|MUST
