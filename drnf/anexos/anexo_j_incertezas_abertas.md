# DRNF, Anexo J: Incertezas abertas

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

## Anexo J. Incertezas abertas

Este anexo consolida as incertezas que permanecem em aberto durante a redação da versão 0.1 do DRNF. Diferem do Anexo H por natureza: as pendências do Anexo H são itens que aguardam decisão Travelex em prazo curto; as incertezas deste anexo são questões que dependem de dados, experiência operacional ou decisão estratégica ainda não disponíveis. Não bloqueiam a publicação do DRNF; são declaradas aqui para que a leitura do documento identifique explicitamente os pontos sem resposta definitiva.

Cada incerteza inclui descrição, consequência operacional enquanto não resolvida, proposta interina da Guardline quando aplicável e trilha de resolução esperada.

### J.1 Incertezas técnicas e operacionais

| # | Incerteza | Consequência operacional | Proposta interina | Trilha de resolução |
|---|---|---|---|---|
| J-01 | Volumetria real do projeto | SLOs de throughput (`PRF-TPS-001..005`) e dimensionamento de capacidade ficam sem lastro numérico. Testes de carga (Anexo D) operam com valores propostos pela Guardline. | A Guardline opera com estimativa conservadora e folga mínima de 30% acima do pico esperado, com revisão trimestral conforme observação real. | Travelex informar volumetria-alvo em adendo após primeiro período operacional. |
| J-02 | Pico sazonal da Travelex | Planejamento de capacidade para janelas de alta demanda (campanhas, fim de ano, feriados) não formalizado. | Planejamento reativo com base em sinais históricos observados após os primeiros 90 dias de produção. | Travelex formalizar calendário de sazonalidade em adendo. |
| J-03 | Concorrência e unicidade de onboarding | Tratamento de mesmo CPF/CNPJ iniciando onboarding simultaneamente em canais distintos (B2C e Parceiro) ou retomando sessão em dispositivo diferente. | Proposta: bloqueio por status "Em Análise" no SOCC, com janela de 24h alinhada à sessão ativa do ONP. Inclui item correspondente no Anexo H (H-21). | Alinhamento conjunto Guardline e Travelex, formalização em adendo. |
| J-04 | Autoridade de desmascarada de PII em logs | Papel autorizado e processo de aprovação para desmascarada em contexto de investigação (`SEG-LOG-004`). | Proposta: Auditor Guardline e Compliance Travelex em par, registrada em log privilegiado (`AUD-PRV-003`). Inclui item correspondente no Anexo H (H-19). | Alinhamento conjunto, formalização em adendo. |
| J-05 | Padrão específico de mascaramento por tipo de dado | Regra de mascaramento por campo (por exemplo, últimos 4 dígitos de CPF versus hash parcial) não formalizada. Afeta leitura de logs, relatórios e ferramentas de apoio. | Proposta a ser consolidada no Anexo K (Aprofundamentos futuros) antes da primeira entrega em produção. | Definição técnica Guardline com aprovação Travelex. |
| J-06 | Cadência de refresh de listas restritivas e regime de reprocessamento | Atualização de sanções, BadGuys e Receita Federal sobre clientes ativos (`DSP-REF-001..005`). Cadência e fluxo na mesa pendentes. | Proposta: sanções em cadência diária, Receita em cadência semanal, BadGuys em tempo real via push quando disponível. Roteamento na mesa por tipo de lista atualizada. Inclui item no Anexo H (H-14). | Alinhamento conjunto, formalização em adendo. |
| J-07 | Defaults Travelex em parâmetros pendentes (Anexo H) | Diversos parâmetros pendentes (tipo de conta, prazos Re-KYC, thresholds GoodGuys, critérios de hit, alçadas de reclassificação, porte para VDO VOSTRO, inatividade para encerramento comercial). Sem eles, o motor FPP e o fluxo de mesa operam com propostas Guardline sujeitas a reajuste após produção. | Propostas Guardline documentadas no Anexo H como defaults iniciais. Operação em produção com revisão trimestral. | Travelex confirmar ou substituir cada proposta em adendo. |
| J-08 | Autenticação específica com Matera | mTLS é requisito estrutural (`SEG-MTLS-001`). Camada adicional (API Key, bearer, assinatura complementar) depende da interface real exposta por Matera. | Operação inicial com mTLS único. Camada adicional conforme Matera formalizar interface. | Travelex fornecer especificação Matera. |
| J-09 | SLA dos endpoints da Travelex | Valores P95 e P99 por endpoint Travelex consumido (`DEP-API-002`) e SLO de disponibilidade (`DEP-SLA-001`). Sem lastro, a Guardline opera com valores estimados pela experiência. | Valores estimados pela Guardline, revistos mensalmente conforme observação real. | Travelex formalizar em adendo. |
| J-10 | Volumetria da CMP | Concorrência esperada de analistas N1, N2 e Fraude na mesa, distribuição entre filas. Afeta dimensionamento da CMP, treinamento e planejamento de capacidade humana da Travelex. | Proposta estrutural da Guardline com base em perfis de jornada, revisável após primeira janela operacional. | Travelex informar em adendo. |
| J-11 | Dados de fechamento de pendência em lote | Comportamento esperado quando Travelex precisa encerrar pendências em lote (por exemplo, após mudança regulatória). | Proposta de endpoint dedicado com controle de concorrência, registrado em log privilegiado. | Alinhamento conjunto quando houver caso concreto. |
| J-12 | Calendário de blackout conjunto | Blackout da Travelex para deploys Guardline (`MUD-JAN-002`). | Proposta: último dia útil do mês e primeiros 2 dias úteis; vésperas e dias de feriado nacional; janelas críticas Travelex. Inclui item no Anexo H (H-24). | Travelex confirmar calendário. |
| J-13 | Canais formais de incidente | Telefones de emergência, e-mail dedicado, portal de tickets e canal síncrono entre partes (`INC-CAN-001`). | Aguardando designação Travelex. Inclui item no Anexo H (H-25). | Travelex designar pontos de contato. |
| J-14 | Uso pela Travelex de features avançadas (feature flags, dark launch conjunto) | Capacidade da Travelex de operar integração coordenada com features em rampa gradual. | Feature flags Guardline são internos por default. Dark launch conjunto é capacidade futura que depende de coordenação ativa. | Avaliação conjunta quando houver caso concreto. |
| J-15 | Escopo de certificações externas exigíveis | Certificações formais (SOC 2, ISO 27001, ISO 27701, PCI DSS) fora do escopo deste DRNF (cross-ref `§1.5`). | A Guardline opera sob padrões equivalentes sem certificação formal exigida contratualmente. | Anexo contratual separado caso a Travelex venha a exigir. |
| J-16 | Suporte e operação regular detalhado | Canais de abertura de chamado, SLAs por severidade de suporte, horários, plantão e escalonamento de suporte comum (fora de incidente) não escopados. | Referência ao documento de suporte separado, a ser formalizado pela Guardline. | Guardline produzir documento de suporte e acordar com Travelex. |
| J-17 | Governança completa de IA | Framework dedicado a explicabilidade, detecção de drift, viés, auditoria de modelo para FPP, Kevin IA e OCR IA fora do escopo deste DRNF. | O DRNF exige four-eyes humano em decisões (`AUD-LOG-004`) e trilha imutável de configuração (`AUD-CFG-001..005`), mas não estabelece o framework completo. | Documento dedicado de governança de IA, a ser produzido em ciclo subsequente. |

### J.2 Incertezas de metaprocesso

| # | Incerteza | Consequência |
|---|---|---|
| J-18 | Cadência de revisão do DRNF | A frequência com que o DRNF será revisto formalmente após a versão 1.0 não está fixada. | Proposta de revisão semestral, em linha com o relatório de auditoria (Anexo C). |
| J-19 | Critério de migração de itens do Anexo H para regime normativo no corpo | Pendências que ficam em aberto por período prolongado (por exemplo, mais de 12 meses) têm efeito sobre o contrato do DRNF. | Proposta de migração automática para regime normativo com valor default da Guardline quando pendência ultrapassar 12 meses sem resposta, com comunicação formal à Travelex antes da migração. |
| J-20 | Gestão de incidentes simultâneos em múltiplos componentes | Plano de priorização quando S1 ocorrer em mais de um componente em janela próxima. | Proposta estrutural do Anexo G trata cada incidente individualmente; cenário de múltiplos simultâneos exige decisão em tempo real do plantão. |

### J.3 Acompanhamento

Incertezas são revistas a cada ciclo de revisão do DRNF. Resoluções são registradas em histórico, com indicação do adendo ou decisão que as encerrou. Novas incertezas identificadas em operação real são acrescentadas ao anexo com a mesma disciplina.
