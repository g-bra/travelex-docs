# Registro de incertezas

Questões abertas que dependem de dados, experiência operacional ou decisão estratégica ainda indisponível. Diferem das pendências por natureza: não há contraparte clara a quem perguntar e responder; há, isso sim, amadurecimento em operação real, coleta de dado ou alinhamento estratégico pendente. Consolida o antigo DRNF Anexo J e os itens "OPEN" de natureza incerteza originados no IDD.

## Controle do documento

| Campo | Valor |
|---|---|
| Versão | 0.2 |
| Data | 2026-04-17 |
| Status | Em elaboração |
| Autoria | Guardline |

## Histórico de alterações

| Versão | Data | Autor | Alterações |
|---|---|---|---|
| 0.2 | 2026-04-17 | Guardline | Inclusão de `IDD-EPT-TVX-OPEN-003`: necessidade real de exposição da API OPERTVX-1761 (validação de parceiros e comerciais) versus resolução interna pela Travelex. |
| 0.1 | 2026-04-17 | Guardline | Versão inicial. Consolidação do antigo DRNF Anexo J (0.2) com 17 incertezas técnicas, 3 de metaprocesso e 1 (J-21) sobre escopo operacional do Representante legal do menor. Inclusão, sob seção IDD, do item IDD-CTX-OPEN-005 (gateway de webhook) e da referência cruzada `IDD-CNL-OPEN-002`. |

## DRNF

### Incertezas técnicas e operacionais

Cada incerteza inclui descrição, consequência operacional enquanto não resolvida, proposta interina da Guardline quando aplicável e trilha de resolução esperada. A numeração `J-*` é preservada do Anexo J (0.2).

| # | Incerteza | Consequência operacional | Proposta interina | Trilha de resolução |
|---|---|---|---|---|
| J-01 | Volumetria real do projeto | SLOs de throughput (`PRF-TPS-001..005`) e dimensionamento de capacidade ficam sem lastro numérico. Testes de carga (Anexo D) operam com valores propostos pela Guardline. | Estimativa conservadora e folga mínima de 30% acima do pico esperado, com revisão trimestral conforme observação real. | Travelex informar volumetria-alvo em adendo após primeiro período operacional. |
| J-02 | Pico sazonal da Travelex | Planejamento de capacidade para janelas de alta demanda (campanhas, fim de ano, feriados) não formalizado. | Planejamento reativo com base em sinais históricos observados após os primeiros 90 dias de produção. | Travelex formalizar calendário de sazonalidade em adendo. |
| J-03 | Concorrência e unicidade de onboarding | Tratamento de mesmo CPF ou CNPJ iniciando onboarding simultaneamente em canais distintos (B2C e Parceiro) ou retomando sessão em dispositivo diferente. | Bloqueio por status "Em Análise" no SOCC, com janela de 24h alinhada à sessão ativa do ONP. Ver `pendencias.md` H-21. | Alinhamento conjunto Guardline e Travelex, formalização em adendo. |
| J-04 | Autoridade de desmascarada de PII em logs | Papel autorizado e processo de aprovação para desmascarada em contexto de investigação (`SEG-LOG-004`). | Auditor Guardline com Compliance Travelex em par, registrada em log privilegiado (`AUD-PRV-003`). Ver `pendencias.md` H-19. | Alinhamento conjunto, formalização em adendo. |
| J-05 | Padrão específico de mascaramento por tipo de dado | Regra de mascaramento por campo (por exemplo, últimos 4 dígitos de CPF versus hash parcial) não formalizada. Afeta leitura de logs, relatórios e ferramentas de apoio. | Proposta a ser consolidada em `aprofundamentos.md` antes da primeira entrega em produção. | Definição técnica Guardline com aprovação Travelex. |
| J-06 | Cadência de refresh de listas restritivas e regime de reprocessamento | Atualização de sanções, BadGuys e Receita Federal sobre clientes ativos (`DSP-REF-001..005`). | Sanções em cadência diária, Receita em cadência semanal, BadGuys em tempo real via push quando disponível. Roteamento na mesa por tipo de lista atualizada. Ver `pendencias.md` H-14. | Alinhamento conjunto, formalização em adendo. |
| J-07 | Defaults Travelex em parâmetros pendentes | Diversos parâmetros pendentes (tipo de conta, prazos Re-KYC, thresholds GoodGuys, critérios de hit, alçadas de reclassificação, porte para VDO VOSTRO, inatividade para encerramento comercial). Sem eles, o motor FPP e o fluxo de mesa operam com propostas Guardline sujeitas a reajuste após produção. | Propostas Guardline documentadas em `pendencias.md` como defaults iniciais. Operação em produção com revisão trimestral. | Travelex confirmar ou substituir cada proposta em adendo. |
| J-08 | Autenticação específica com Matera | mTLS é requisito estrutural (`SEG-MTLS-001`). Camada adicional depende da interface real exposta por Matera. | Operação inicial com mTLS único. Camada adicional conforme Matera formalizar interface. | Travelex fornecer especificação Matera. |
| J-09 | SLA dos endpoints da Travelex | Valores P95 e P99 por endpoint Travelex consumido (`DEP-API-002`) e SLO de disponibilidade (`DEP-SLA-001`). | Valores estimados pela Guardline, revistos mensalmente conforme observação real. | Travelex formalizar em adendo. |
| J-10 | Volumetria da CMP | Concorrência esperada de analistas N1, N2 e Fraude na mesa, distribuição entre filas. Afeta dimensionamento da CMP, treinamento e planejamento de capacidade humana da Travelex. | Proposta estrutural da Guardline com base em perfis de jornada, revisável após primeira janela operacional. | Travelex informar em adendo. |
| J-11 | Dados de fechamento de pendência em lote | Comportamento esperado quando Travelex precisa encerrar pendências em lote. | Endpoint dedicado com controle de concorrência, registrado em log privilegiado. | Alinhamento conjunto quando houver caso concreto. |
| J-12 | Calendário de blackout conjunto | Blackout da Travelex para deploys Guardline (`MUD-JAN-002`). | Último dia útil do mês, primeiros 2 dias úteis, vésperas de feriado nacional, janelas críticas Travelex. Ver `pendencias.md` H-24. | Travelex confirmar calendário. |
| J-13 | Canais formais de incidente | Telefones de emergência, e-mail dedicado, portal de tickets e canal síncrono entre partes (`INC-CAN-001`). | Aguardando designação Travelex. Ver `pendencias.md` H-25. | Travelex designar pontos de contato. |
| J-14 | Uso pela Travelex de features avançadas (feature flags, dark launch conjunto) | Capacidade da Travelex de operar integração coordenada com features em rampa gradual. | Feature flags Guardline são internos por default. Dark launch conjunto é capacidade futura que depende de coordenação ativa. | Avaliação conjunta quando houver caso concreto. |
| J-15 | Escopo de certificações externas exigíveis | Certificações formais (SOC 2, ISO 27001, ISO 27701, PCI DSS) fora do escopo deste DRNF. | A Guardline opera sob padrões equivalentes sem certificação formal exigida contratualmente. | Anexo contratual separado caso a Travelex venha a exigir. |
| J-16 | Suporte e operação regular detalhado | Canais de abertura de chamado, SLAs por severidade de suporte, horários, plantão e escalonamento de suporte comum (fora de incidente) não escopados. | Referência ao documento de suporte separado, a ser formalizado pela Guardline. | Guardline produzir documento de suporte e acordar com Travelex. |
| J-17 | Governança completa de IA | Framework dedicado a explicabilidade, detecção de drift, viés, auditoria de modelo para FPP, Kevin IA e OCR IA fora do escopo deste DRNF. | O DRNF exige four-eyes humano em decisões (`AUD-LOG-004`) e trilha imutável de configuração (`AUD-CFG-001..005`), mas não estabelece o framework completo. | Documento dedicado de governança de IA, a ser produzido em ciclo subsequente. |
| J-21 | Escopo operacional do Representante legal do menor no MVP | O DRF descreve o fluxo `kyc_minor` com representante legal. A incerteza é sobre escopo de MVP: se esse fluxo entra na primeira entrega em produção, se é postergado para iteração posterior, e quais são as expectativas operacionais da Travelex sobre representante. | Manter o fluxo `kyc_minor` documentado no IDD e no DRNF; marcar o ator "Representante legal do menor" como Incerto na tabela do IDD §2.3.1; tratar como escopo até decisão em contrário. | Confirmação bilateral sobre inclusão no MVP ou postergação. |

### Incertezas de metaprocesso

| # | Incerteza | Consequência | Proposta |
|---|---|---|---|
| J-18 | Cadência de revisão do DRNF | A frequência com que o DRNF será revisto formalmente após a versão 1.0 não está fixada. | Revisão semestral, em linha com o relatório de auditoria (Anexo C). |
| J-19 | Critério de migração de itens do `pendencias.md` para regime normativo no corpo | Pendências que ficam em aberto por período prolongado (mais de 12 meses) têm efeito sobre o contrato do DRNF. | Migração automática para regime normativo com valor default da Guardline quando pendência ultrapassar 12 meses sem resposta, com comunicação formal à Travelex antes da migração. |
| J-20 | Gestão de incidentes simultâneos em múltiplos componentes | Plano de priorização quando S1 ocorrer em mais de um componente em janela próxima. | O Anexo G trata cada incidente individualmente; cenário de múltiplos simultâneos exige decisão em tempo real do plantão. |

## IDD

Itens originados no IDD de natureza incerteza. Os itens `IDD-CTX-OPEN-005` e `IDD-CNL-OPEN-002` tratam ambos de decisão arquitetural indecidida (gateway webhook único ou múltiplo) e foram consolidados aqui como `IDD-CTX-OPEN-005`; `IDD-CNL-OPEN-002` é referência cruzada.

| # | Origem | Incerteza | Proposta interina | Trilha de resolução |
|---|---|---|---|---|
| IDD-CTX-OPEN-005 | IDD §2.1 | Gateway único versus múltiplos endpoints de webhook na Travelex (a Travelex expõe uma URL que recebe todos os eventos ou uma URL por tipo de evento). | Nenhuma proposta estrutural adotada; aguardar arquitetura da Travelex. | Decisão arquitetural Travelex. |
| IDD-CNL-OPEN-002 | IDD §3 | Mesmo assunto de `IDD-CTX-OPEN-005`. Mantido para rastreabilidade de origem. | Ver `IDD-CTX-OPEN-005`. | Ver `IDD-CTX-OPEN-005`. |
| IDD-EPT-TVX-OPEN-003 | IDD §5 (EP-TVX-017, OPERTVX-1761) | Real necessidade de expor a API de validação de parceiros e comerciais como endpoint consumido pela Guardline. A validação e a recuperação do portfólio do Comercial podem ser resolvidas internamente no lado Travelex (provisionamento bootstrap no CMP, push sob mudança, sincronização periódica ou persistência compartilhada), eliminando o endpoint síncrono. A decisão é arquitetural interna à Travelex e afeta diretamente o estado de EP-TVX-017, hoje Proposto com SLA P95 inferior a 2 segundos declarado no ticket. | Guardline apresenta os padrões de integração possíveis (API síncrona, bootstrap, push, sincronização) e acompanha a escolha. Nenhum bloqueio de implementação enquanto a arquitetura não é confirmada. | Decisão arquitetural interna Travelex. Formalização em adendo ou na própria evolução de OPERTVX-1761. |

## Acompanhamento

Incertezas são revistas a cada ciclo de revisão do DRNF. Resoluções são registradas em `decisoes.md` com indicação do adendo ou decisão que as encerrou. Novas incertezas identificadas em operação real são acrescentadas ao arquivo com a mesma disciplina.
