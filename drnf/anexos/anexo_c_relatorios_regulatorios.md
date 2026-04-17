# DRNF, Anexo C: Relatórios regulatórios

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

## Anexo C. Relatórios regulatórios

Além da telemetria de produto em dashboard (Anexo B), a Guardline produz relatórios recorrentes dirigidos à Travelex em três cadências distintas: operacional mensal, compliance trimestral e auditoria semestral. Cada cadência tem escopo próprio, destinatário declarado e formato apto a suportar a Travelex em revisões regulatórias, auditorias internas e respostas a autoridade competente.

### C.1 Princípios

Relatórios regulatórios são entregáveis institucionais. Vão além da consulta ad-hoc ao dashboard: consolidam visão, registram periodicamente o estado do serviço e servem de evidência documental em auditoria. Cada relatório é assinado, datado, versionado e retido pela Guardline pelo prazo legal.

| ID | Requisito | Nível |
|---|---|---|
| REP-PRI-001 | A Guardline DEVE produzir e entregar à Travelex três relatórios recorrentes: operacional mensal, compliance trimestral e auditoria semestral, conforme escopos detalhados em C.2 a C.4. | MUST |
| REP-PRI-002 | Cada relatório DEVE ser datado, versionado, assinado digitalmente pela Guardline (ou com hash de integridade equivalente) e entregue em canal acordado com a Travelex. | MUST |
| REP-PRI-003 | Os relatórios DEVEM ser retidos pela Guardline por no mínimo 10 anos (`LGP-RET-001`), com acesso controlado conforme o regime de auditoria (Seção 9). | MUST |
| REP-PRI-004 | A ausência ou atraso de entrega de qualquer relatório recorrente DEVE disparar alerta operacional interno à Guardline, com escalonamento proporcional ao atraso observado. | MUST |
| REP-PRI-005 | Desvios, anomalias ou achados relevantes identificados durante a preparação do relatório DEVEM ser comunicados à Travelex de forma proativa, sem aguardar o ciclo formal de entrega, quando o atraso de comunicação puder agravar consequências. | MUST |

### C.2 Relatório operacional mensal

O relatório operacional mensal apresenta, de forma consolidada, o comportamento da plataforma ao longo do mês anterior: volumetria, tempos, taxas de decisão, cumprimento de SLO e incidentes registrados. É o relatório mais frequente e tem destinatário primário na equipe de operações da Travelex.

| ID | Requisito | Nível |
|---|---|---|
| REP-OPR-001 | A Guardline DEVE entregar relatório operacional mensal à Travelex até o 10º dia útil do mês subsequente ao período de referência. | MUST |
| REP-OPR-002 | O relatório operacional mensal DEVE cobrir, no mínimo: volume total de onboardings iniciados, concluídos e abandonados por canal e perfil; distribuição de desfechos (ALLOW, REVIEW, BLOCK); volume e tempo médio por fila da mesa; tempo médio fim a fim do fluxo de onboarding por canal; cumprimento mensal dos SLOs declarados de disponibilidade e latência por componente; incidentes registrados no período (classificação, duração, impacto, resolução). | MUST |
| REP-OPR-003 | O relatório DEVE ser entregue em formato PDF paginado, acompanhado de representação estruturada (JSON ou CSV) para consumo automatizado pela Travelex quando aplicável. | MUST |
| REP-OPR-004 | Quando o mês apresentar degradação sustentada em SLO ou incidente de severidade elevada, o relatório DEVE incluir análise causal com descrição do evento, cronologia, ações tomadas e plano de prevenção. | MUST |
| REP-OPR-005 | O relatório operacional mensal é destinado primariamente à equipe de operações da Travelex e deverá ser encaminhado aos pontos de contato designados conforme `DEP-TVX-004`. | MUST |

### C.3 Relatório de compliance trimestral

O relatório trimestral concentra-se em compliance PLD, governança de decisão, tratamento de dado sensível e atuação de mesa. Tem destinatário primário em Diretoria PLD e Compliance da Travelex.

| ID | Requisito | Nível |
|---|---|---|
| REP-CMP-001 | A Guardline DEVE entregar relatório de compliance trimestral à Travelex até o 15º dia útil do mês subsequente ao fim do trimestre de referência. | MUST |
| REP-CMP-002 | O relatório de compliance trimestral DEVE cobrir, no mínimo: volume de reclassificações de score por analista e por fila, com justificativas agregadas por categoria; casos com identificação de PEP, distribuição por tipo (direto, indireto, com notoriedade, sem notoriedade); casos com hit em listas de sanções (CSNU, OFAC, HMT, OFSI, UN, UE), com desfecho observado após análise N2 PLD; acionamentos de ABR (atividades proibidas, sensíveis, especiais); acionamentos de GoodGuys, com volume e impacto sobre thresholds; exceções de four-eyes registradas e tratadas; alterações de configuração do motor FPP com classificação de impacto (cross-ref Seção 10). | MUST |
| REP-CMP-003 | O relatório DEVE destacar tendências trimestrais relevantes, comparação com trimestre anterior e alertas de desvio sustentado em qualquer indicador. | MUST |
| REP-CMP-004 | O relatório de compliance trimestral é destinado primariamente à Diretoria de PLD e Compliance da Travelex. | MUST |

### C.4 Relatório de auditoria semestral

O relatório semestral consolida a visão técnica e de governança: mudanças estruturais na plataforma, incidentes de segurança e privacidade, exercícios de recuperação e DR, rotação de chaves e certificados, resultados de pentest e de testes de restore, aderência regulatória observada. Destina-se a auditoria interna da Travelex, revisões externas e eventual apresentação à autoridade.

| ID | Requisito | Nível |
|---|---|---|
| REP-AUD-001 | A Guardline DEVE entregar relatório de auditoria semestral à Travelex até o 20º dia útil do mês subsequente ao fim do semestre de referência. | MUST |
| REP-AUD-002 | O relatório de auditoria semestral DEVE cobrir, no mínimo: resumo de incidentes de segurança e de privacidade registrados no período, classificados por severidade, com descrição resumida, impacto e ações; rotações de chaves e certificados realizadas (API Keys, HMAC, mTLS, KMS) e conformidade com a política de 90 dias; resultados de testes de restore mensais (taxa de sucesso, tempos observados, falhas encontradas e correções aplicadas); resultados de exercícios de recuperação de desastre e respectivos RTO e RPO observados; resultados de pentest semestral e red team quando aplicável, com vulnerabilidades identificadas e planos de remediação; trilha de alterações de configuração do motor FPP no período; aderência observada aos controles do DRNF, com identificação de eventuais desvios tratados e pendentes. | MUST |
| REP-AUD-003 | O relatório DEVE apresentar, em seção específica, indicadores de conformidade regulatória alinhados ao mapa do Anexo L, permitindo à Travelex demonstrar aderência a CMN 3978/2020, BCB 277/2022, LGPD e demais normas aplicáveis. | MUST |
| REP-AUD-004 | O relatório de auditoria semestral é destinado primariamente à auditoria interna da Travelex e é utilizado como evidência em eventual auditoria externa ou requisição de autoridade competente. | MUST |
| REP-AUD-005 | Achados críticos (por exemplo, vulnerabilidade grave em pentest, incidente com vazamento, falha repetida de restore) DEVEM ser comunicados à Travelex em canal dedicado antes da emissão formal do relatório, respeitando os prazos de notificação de incidente do Anexo G. | MUST |

### C.5 Formato, canal e integridade

Relatórios seguem padrão de formato comum, com assinatura ou hash de integridade que permita verificação independente pela Travelex. O canal de entrega é acordado em adendo e refletido no contato técnico designado em `DEP-TVX-004`.

| ID | Requisito | Nível |
|---|---|---|
| REP-FMT-001 | Todo relatório regulatório DEVE ser entregue em PDF com metadados preenchidos (autor, data de geração, período de referência, versão) e acompanhado de hash SHA-256 calculado sobre o arquivo, permitindo verificação de integridade pela Travelex. | MUST |
| REP-FMT-002 | Relatórios DEVEM ser entregues em canal autenticado, acordado com a Travelex, com confirmação de recebimento registrada. | MUST |
| REP-FMT-003 | Dados estruturados complementares (JSON, CSV) entregues em conjunto com o PDF DEVEM preservar o mesmo escopo e os mesmos números apresentados no relatório, sem divergência. | MUST |
| REP-FMT-004 | Em caso de correção a relatório já entregue, a Guardline DEVE emitir versão revisada com indicação explícita da alteração, do motivo e com preservação do relatório original em trilha, sem sobrescrever a versão anterior. | MUST |
