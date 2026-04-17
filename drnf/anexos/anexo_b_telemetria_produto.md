# DRNF, Anexo B: Telemetria de produto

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

## Anexo B. Telemetria de produto

Este anexo define a telemetria de produto que a Guardline expõe à Travelex. Métricas técnicas de infraestrutura estão no Anexo A. Aqui o foco é a visão de negócio: funil de conversão, distribuição de decisões, drop-off por step, concordância entre motor e mesa, tempos de fluxo e volumetria por canal e perfil. O objetivo é permitir que a Travelex acompanhe a saúde do produto sem depender de pedidos pontuais de relatório.

### B.1 Princípios

A telemetria de produto é entregue por meio de dashboard dedicado (single-tenant, com dados apenas da Travelex), com possibilidade de export estruturado e API de consulta para integração com ferramentas próprias da Travelex. Os dados agregados observam o regime de mascaramento aplicável, sem exposição de dado pessoal identificável em relatórios agregados.

| ID | Requisito | Nível |
|---|---|---|
| TEL-PRI-001 | A Guardline DEVE expor à Travelex dashboard de telemetria de produto em single-tenant, com dados exclusivamente do tenant Travelex. | MUST |
| TEL-PRI-002 | O dashboard DEVE oferecer recorte temporal configurável (hora, dia, semana, mês, customizado), filtros por canal (B2C, Comercial, Parceiro) e por perfil (PF Brasileiro, PF Estrangeiro, PF Menor, segmentos PJ). | MUST |
| TEL-PRI-003 | A Guardline DEVE também expor API de consulta e export estruturado (CSV, JSON) dos dados agregados, permitindo integração com ferramentas de BI ou data warehouse da Travelex. | MUST |
| TEL-PRI-004 | Dados agregados NÃO DEVEM expor PII identificável. Amostras individuais acessíveis via dashboard seguem o regime de RBAC e de log privilegiado da Seção 9. | MUST |
| TEL-PRI-005 | O acesso ao dashboard DEVE ser autenticado conforme os padrões de segurança da Seção 3 (MFA, RBAC), com papéis distintos para visualização operacional, análise de compliance e investigação. | MUST |

### B.2 Métricas de funil e conversão

Funil acompanha, step a step, a taxa de avanço do cliente ou do operador ao longo do pipeline de onboarding. Drop-off por step sinaliza atrito de UX, falha técnica ou dificuldade específica de coleta. As métricas são segmentáveis por canal e por perfil.

| ID | Requisito | Nível |
|---|---|---|
| TEL-FUN-001 | O dashboard DEVE apresentar funil completo de onboarding, com volume absoluto e taxa de conversão entre steps consecutivos do fluxo definido no DRF. | MUST |
| TEL-FUN-002 | Drop-off por step DEVE ser mensurado, com distinção entre abandono (cliente não retomou dentro da janela de sessão), expiração (link vencido sem uso) e bloqueio (fluxo interrompido por regra de decisão). | MUST |
| TEL-FUN-003 | O dashboard DEVE permitir comparação de funil entre canais, entre perfis e entre janelas temporais, facilitando identificação de regressão. | MUST |
| TEL-FUN-004 | Tempo médio (e mediana) por step DEVE ser mensurado, com identificação de steps que excedam o P95 do fluxo (cross-ref `PRF-FLX-004`). | MUST |

### B.3 Métricas de decisão

Métricas de decisão cobrem distribuição dos desfechos (ALLOW, REVIEW, BLOCK), roteamento entre filas da mesa (N1 Cadastro, N2 PLD, Fraude) e impacto de parâmetros do motor (por exemplo, acionamento de GoodGuys, hits em listas, ABR).

| ID | Requisito | Nível |
|---|---|---|
| TEL-DEC-001 | O dashboard DEVE apresentar distribuição dos desfechos do motor FPP (ALLOW, REVIEW, BLOCK) por janela temporal, canal e perfil. | MUST |
| TEL-DEC-002 | O dashboard DEVE apresentar distribuição dos casos REVIEW por fila da mesa (N1 Cadastro, N2 PLD, Fraude), com volume absoluto e percentual. | MUST |
| TEL-DEC-003 | O dashboard DEVE apresentar contagem de hits por lista (Bloqueio, Permissão, Monitoramento, Revisão), de acionamentos de GoodGuys e de classificações ABR (proibida, sensível, especial). | MUST |
| TEL-DEC-004 | O dashboard DEVE apresentar distribuição de scores finais em histograma, permitindo avaliar a densidade de casos próxima aos thresholds configurados. | MUST |
| TEL-DEC-005 | Mudanças em parâmetros do motor (cross-ref Seção 10) DEVEM ser sinalizadas no dashboard como eventos na linha do tempo, permitindo correlação visual entre alteração e deslocamento de distribuição. | MUST |

### B.4 Métricas de mesa

Métricas de mesa cobrem o trabalho humano realizado na CMP: tempo de tratamento por caso, concordância entre motor e mesa (quantas decisões REVIEW foram mantidas ou revertidas), volume de pendências, tempo de resposta a pendências e distribuição de reclassificações de score.

| ID | Requisito | Nível |
|---|---|---|
| TEL-MES-001 | O dashboard DEVE apresentar tempo médio de tratamento por caso na mesa, por fila e por analista, com identificação de casos que excedam SLA de VIP (4 horas) ou de fluxo comum. | MUST |
| TEL-MES-002 | O dashboard DEVE apresentar concordância entre motor e mesa, ou seja, percentual de decisões REVIEW que a mesa aprovou (reversão para ALLOW), reprovou (confirmação de BLOCK), pendenciou ou escalou. | MUST |
| TEL-MES-003 | O dashboard DEVE apresentar volume de reclassificações de score realizadas por analistas, com valores anteriores, valores novos e papel responsável, agregados de forma a permitir auditoria de padrão (cross-ref detecção de anomalia em `SEG-ATR-002`). | MUST |
| TEL-MES-004 | O dashboard DEVE apresentar volume e tempo de resposta a pendências, com distinção entre pendências respondidas no prazo, fora do prazo e sem resposta. | MUST |
| TEL-MES-005 | O dashboard DEVE apresentar taxa de aprovação final (ALLOW consolidado) por fila, permitindo comparação entre desempenho de N1 Cadastro, N2 PLD e Fraude e identificação de desvios. | MUST |

### B.5 Métricas de volumetria e canais

Métricas de volumetria permitem acompanhar carga da plataforma, mix de canais e perfis, evolução ao longo do tempo e sazonalidade. Servem de insumo ao dimensionamento (cross-ref Seção 7) e ao planejamento de capacidade da mesa.

| ID | Requisito | Nível |
|---|---|---|
| TEL-VOL-001 | O dashboard DEVE apresentar volume de onboardings iniciados, concluídos e abandonados por canal (B2C, Comercial, Parceiro) e por perfil (PF Brasileiro, PF Estrangeiro, PF Menor, segmentos PJ). | MUST |
| TEL-VOL-002 | O dashboard DEVE apresentar volume de Re-KYC iniciados, concluídos, vencidos e bloqueados por nível de risco. | MUST |
| TEL-VOL-003 | O dashboard DEVE apresentar volume de comunicações emitidas via webhooks (por tipo de evento) e de chamadas à API Guardline (por endpoint). | MUST |
| TEL-VOL-004 | Séries temporais DEVEM permitir comparação entre janelas (semana contra semana, mês contra mês, ano contra ano) com visualização apropriada. | MUST |
| TEL-VOL-005 | O dashboard DEVEM expor métricas de degradação operacional relevantes à Travelex, incluindo taxa de fallback por bureau, tempo em circuit breaker aberto, volume de eventos em DLQ (cross-ref `INT-WHK-008`) e incidentes ativos com impacto observável. | MUST |
