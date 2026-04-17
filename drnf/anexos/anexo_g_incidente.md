# DRNF, Anexo G: Incidente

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

## Anexo G. Incidente

Este anexo estabelece o regime de resposta a incidentes com impacto em segurança, privacidade, disponibilidade ou integridade da plataforma Guardline. Cobre classificação por severidade, prazos de notificação à Travelex, canais formais, cadência de atualização durante o evento, divisão de responsabilidades entre controladora (Travelex) e operadora (Guardline) em incidente LGPD, e obrigatoriedade de post-mortem. Suporte e operação regular (por exemplo, chamados de baixa criticidade, dúvidas operacionais) são cobertos em documento separado, fora do escopo deste DRNF.

### G.1 Princípios

Incidente é evento com impacto observável sobre a plataforma ou os dados. A resposta é ordenada, rastreável e comunicada com transparência compatível com o risco. A Guardline assume o papel de operadora em incidente LGPD; a Travelex, como controladora, conduz comunicação ao titular e à ANPD conforme `LGP-OPR-001` e `DEP-OPR-004`.

| ID | Requisito | Nível |
|---|---|---|
| INC-PRI-001 | Todo incidente com impacto em segurança, privacidade, disponibilidade ou integridade DEVE ser classificado, comunicado, tratado e documentado conforme este anexo. | MUST |
| INC-PRI-002 | A Guardline DEVE manter equipe de plantão com capacidade de resposta a incidente S1 e S2 em regime 24x7. | MUST |
| INC-PRI-003 | Comunicação a incidente NÃO DEVE depender de negociação de canal no momento do evento. Canais formais DEVEM estar pré-acordados com a Travelex, testados e operacionais. | MUST |
| INC-PRI-004 | A resolução do incidente (restabelecimento do serviço, contenção de vazamento, reversão de configuração, correção de falha) NÃO encerra o tratamento: post-mortem e ações de prevenção são parte do ciclo. | MUST |

### G.2 Classificação de severidade

A severidade é determinada por impacto observável e risco residual. Quatro níveis: S1 crítico, S2 alto, S3 médio, S4 baixo. A classificação inicial é feita pelo plantão da Guardline e pode ser revista conforme a investigação avança; reclassificação gera registro próprio.

| Severidade | Descrição | Exemplos |
|---|---|---|
| S1 crítico | Impacto amplo e imediato sobre operação, segurança ou privacidade. Exige resposta em regime 24x7. | Indisponibilidade total da API Guardline; vazamento confirmado de PII; comprometimento de credencial de produção; falha sistêmica no motor FPP com decisões incorretas em escala. |
| S2 alto | Impacto relevante sobre operação ou risco significativo, sem urgência imediata do mesmo nível de S1. Exige resposta em horário estendido. | Indisponibilidade parcial de componente crítico; falha em entrega de webhook com acúmulo em DLQ; vulnerabilidade crítica identificada em pentest; degradação sustentada de latência acima do SLO. |
| S3 médio | Impacto localizado ou risco controlado. Tratamento em horário comercial. | Degradação pontual de bureau com fallback ativo; erro em integração não crítica; achado médio em pentest. |
| S4 baixo | Impacto mínimo ou nenhum sobre operação. Tratamento em backlog. | Ajuste cosmético; melhoria não urgente; achado baixo em pentest. |

| ID | Requisito | Nível |
|---|---|---|
| INC-SEV-001 | Todo incidente DEVE receber classificação de severidade inicial (S1, S2, S3, S4) pelo plantão Guardline no momento de abertura do evento. | MUST |
| INC-SEV-002 | A reclassificação durante a investigação DEVE ser registrada, com motivo e responsável, sem perda da classificação inicial na trilha do evento. | MUST |
| INC-SEV-003 | Em incidente com múltiplos componentes afetados, a severidade DEVE refletir o pior caso entre os componentes envolvidos. | MUST |

### G.3 Prazos de notificação à Travelex

Notificação é comunicação formal à Travelex de que um incidente está em curso. O prazo é proporcional à severidade. Incidentes com risco de violação a dado pessoal observam prazos compatíveis com a obrigação LGPD da Travelex (comunicação à ANPD em prazo razoável, tipicamente 72 horas).

| Severidade | Prazo máximo de notificação |
|---|---|
| S1 crítico | Até 1 hora a partir da detecção |
| S1 com suspeita de vazamento de PII | Até 30 minutos a partir da detecção |
| S2 alto | Até 4 horas a partir da detecção |
| S3 médio | Até 24 horas a partir da detecção |
| S4 baixo | Consolidado em relatório operacional mensal (Anexo C) |

| ID | Requisito | Nível |
|---|---|---|
| INC-NOT-001 | A Guardline DEVE notificar a Travelex sobre incidente classificado como S1 crítico em prazo máximo de 1 hora a partir da detecção. | MUST |
| INC-NOT-002 | Incidente S1 com suspeita ou confirmação de vazamento de dado pessoal DEVE ser notificado em prazo máximo de 30 minutos, permitindo que a Travelex cumpra sua obrigação como controladora em prazo razoável perante a ANPD. | MUST |
| INC-NOT-003 | Incidente S2 DEVE ser notificado em prazo máximo de 4 horas a partir da detecção. | MUST |
| INC-NOT-004 | Incidente S3 DEVE ser notificado em prazo máximo de 24 horas a partir da detecção. | MUST |
| INC-NOT-005 | Incidente S4 PODE ser consolidado em relatório operacional mensal (Anexo C), sem notificação individual imediata, salvo quando agregado representar sinal relevante. | MAY |
| INC-NOT-006 | A notificação DEVE incluir, no mínimo: identificador do incidente, severidade, descrição resumida do impacto observado, componentes afetados, horário de detecção, status atual, ação em curso, ponto de contato Guardline para a resposta. | MUST |

### G.4 Canais formais

Canais de incidente são estabelecidos em adendo e mantidos testados. O canal primário para S1 e S2 DEVE incluir alternativa de voz (telefone de emergência) além de canais escritos, permitindo escalonamento imediato.

| ID | Requisito | Nível |
|---|---|---|
| INC-CAN-001 | A Guardline e a Travelex DEVEM manter canais formais de incidente pré-acordados, cobrindo ao menos: telefone de emergência 24x7 para S1 e S2; e-mail dedicado a incidente; portal ou sistema de tickets para registro formal; canal de mensagem síncrona (Slack, Teams ou equivalente) para coordenação operacional. | MUST |
| INC-CAN-002 | Pontos de contato DEVEM ser designados por ambas as partes, com backup declarado, e atualizados sempre que houver rotação de responsáveis. | MUST |
| INC-CAN-003 | Canais DEVEM ser testados periodicamente por exercício (por exemplo, trimestralmente), validando alcançabilidade efetiva dos contatos e respondedores. | MUST |
| INC-CAN-004 | Incidente NÃO DEVE ser tratado via canal informal (conversa privada, mensagem direta sem registro) como único meio. A comunicação formal DEVE ser duplicada no canal estruturado. | MUST |

### G.5 Cadência de atualização durante incidente

Durante incidente ativo, a Travelex recebe atualizações periódicas sobre progresso, tentativas de contenção, ETA de restabelecimento e mudanças de classificação. A cadência é proporcional à severidade.

| Severidade | Cadência de atualização |
|---|---|
| S1 crítico | A cada 30 minutos enquanto o incidente estiver ativo |
| S2 alto | A cada 2 horas enquanto o incidente estiver ativo |
| S3 médio | Diariamente em horário comercial enquanto o incidente estiver ativo |
| S4 baixo | Atualização ao fechar o incidente |

| ID | Requisito | Nível |
|---|---|---|
| INC-UPD-001 | Durante incidente S1 ativo, a Guardline DEVE enviar atualização à Travelex a cada 30 minutos, com status, progresso, tentativas de contenção, ETA quando disponível e identificação de eventuais mudanças de severidade. | MUST |
| INC-UPD-002 | Durante incidente S2 ativo, a cadência de atualização DEVE ser de no máximo 2 horas. | MUST |
| INC-UPD-003 | Durante incidente S3 ativo, a cadência DEVE ser diária em horário comercial. | MUST |
| INC-UPD-004 | O fechamento de incidente DEVE ser comunicado em todos os canais envolvidos, com resumo do evento, ações executadas, causa raiz preliminar e próximos passos (inclusive post-mortem quando aplicável). | MUST |

### G.6 Divisão de responsabilidades em incidente LGPD

Em incidente LGPD (suspeita ou confirmação de violação a dado pessoal), a Travelex, como controladora, conduz a comunicação ao titular e à ANPD. A Guardline, como operadora, fornece forense, evidência, linha do tempo, avaliação de impacto e apoio técnico. O prazo de notificação interno Guardline para Travelex (30 minutos em S1 com suspeita de vazamento) é calibrado para permitir que a controladora cumpra o prazo externo.

| ID | Requisito | Nível |
|---|---|---|
| INC-LGPD-001 | Em incidente com suspeita ou confirmação de violação a dado pessoal, a Travelex DEVE ser notificada em regime de prioridade máxima, conforme `INC-NOT-002`. | MUST |
| INC-LGPD-002 | A Guardline DEVE fornecer à Travelex, em tempo hábil para a avaliação da controladora, ao menos: descrição do evento, natureza dos dados envolvidos, volume estimado de titulares afetados, consequências prováveis, medidas adotadas e medidas em curso. | MUST |
| INC-LGPD-003 | A comunicação ao titular e à ANPD é responsabilidade da Travelex como controladora (`LGP-OPR-001`, `DEP-OPR-004`). A Guardline NÃO DEVE comunicar diretamente titular ou autoridade em nome da Travelex, salvo expressa autorização em adendo. | MUST |
| INC-LGPD-004 | A Guardline DEVE produzir, em incidente LGPD, relatório forense estruturado conforme `AUD-FOR-004`, apto a subsidiar a Travelex em apresentação à ANPD quando demandado. | MUST |
| INC-LGPD-005 | Evidências relativas ao incidente DEVEM ser preservadas conforme `AUD-FOR-002`, sem descarte por política regular de retenção até liberação expressa da investigação. | MUST |

### G.7 Post-mortem

Post-mortem é obrigatório para incidentes S1 e S2. Cobre causa raiz, contribuição de fatores, linha do tempo, ações de contenção e correção, aprendizados e medidas de prevenção. Post-mortem adota postura blameless: foca em causas sistêmicas, não em responsabilização individual.

| ID | Requisito | Nível |
|---|---|---|
| INC-PMO-001 | Todo incidente S1 e S2 DEVE ter post-mortem formalmente elaborado pela Guardline, em prazo de até 15 dias corridos após resolução. | MUST |
| INC-PMO-002 | O post-mortem DEVE cobrir, no mínimo: descrição do evento, linha do tempo, causa raiz identificada, fatores contribuintes, impacto observado (técnico, operacional, cliente, regulatório), ações de contenção adotadas, ações de correção definitiva com prazos, aprendizados e medidas de prevenção. | MUST |
| INC-PMO-003 | Post-mortems DEVEM ser conduzidos em postura blameless, com foco em compreensão sistêmica. O documento NÃO DEVE atribuir falha a indivíduo isolado quando causa sistêmica estiver presente. | MUST |
| INC-PMO-004 | Post-mortems DEVEM ser compartilhados com a Travelex em canal acordado, permitindo que a controladora incorpore aprendizados relevantes à sua própria operação. | MUST |
| INC-PMO-005 | Ações de correção e prevenção registradas em post-mortem DEVEM ser rastreadas até conclusão, com status revisto em cadência mensal, até fechamento. | MUST |
| INC-PMO-006 | Post-mortems DEVEM compor o relatório de auditoria semestral (Anexo C, `REP-AUD-002`). | MUST |
