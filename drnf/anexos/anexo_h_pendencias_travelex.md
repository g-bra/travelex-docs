# DRNF, Anexo H: Pendências a alinhar com Travelex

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

## Anexo H. Pendências a alinhar com Travelex

Este anexo consolida os itens cuja definição operacional final depende de acordo com a Travelex antes da primeira entrega em produção. A Guardline, como operadora, opera sistemas cuja configuração e regras regulatórias pertencem ao domínio cauteloso da controladora. Cada item abaixo é acompanhado de contexto, referência ao requisito do DRNF ou do DRF que o motiva, proposta default da Guardline quando existir e espaço para a formalização em adendo.

O anexo tem natureza viva: entradas são acrescentadas ao longo da consolidação e removidas (com registro em histórico) ao serem formalizadas em adendo. Pendências que, em análise conjunta, se revelarem não resolvíveis no curto prazo DEVEM migrar para o Anexo J (Incertezas abertas) com indicação de consequência operacional.

### H.1 Pendências consolidadas

| # | Item | Contexto | Referência | Proposta Guardline | Status |
|---|---|---|---|---|---|
| H-01 | Tipo de conta (CC, ADM, NC) | Critério decisório para roteamento pós-aprovação (Step 5 do DRF) não formalizado. Impacta escolha entre abertura Matera, procedimento NAT ou criação TEDCIP em Change. | DRF Step 5, `DEP-OPR-001` | Matriz decisória por perfil de cliente e segmento, com default conservador. | Aberto |
| H-02 | Prazos de Re-KYC configuráveis | Prazos atuais no DRF (Baixo 3 anos, Médio 2 anos, Alto 1 ano; VOSTRO 1 ano) são declarados como configuráveis, sem limites inferior e superior formalizados. | DRF Step 8, Seção 10 | Manter valores do DRF como default, com limites de `[6 meses, 5 anos]` configuráveis pela Diretoria PLD. | Aberto |
| H-03 | Thresholds GoodGuys | Workflow permissivo (ALLOW 0-399, REVIEW 400-699, BLOCK 700+) mencionado como exemplo no DRF, sem valores oficializados. | DRF Step 4, Seção 10 | Valores do exemplo como default, com faixa configurável. | Aberto |
| H-04 | Critérios de hit em N1 e N2 | Parametrizáveis por Diretoria PLD, sem conjunto inicial formalizado. | DRF Step 6, Seção 10 | Conjunto inicial proposto com base no DRF, a ser revisado conforme primeira janela operacional. | Aberto |
| H-05 | Alçadas de reclassificação de score | Autorização para reclassificar score por analista N1 e N2 PLD conforme alçadas da Diretoria PLD. Faixas e limites não formalizados. | DRF Step 6, `AUD-LOG-003` | Proposta de três faixas de alçada: analista, supervisor, diretor. | Aberto |
| H-06 | Porte de empresa para VDO VOSTRO | VDO majorado por N2 PLD para VOSTRO, sem tabela de majoração por porte declarada. | DRF Step 5 e 6, `DEP-OPR-003` | Tabela proposta por faixa de faturamento e classe VOSTRO. | Aberto |
| H-07 | Procedimento NAT | Detalhes técnicos do procedimento interno da Travelex para abertura de conta ADM não descritos. | DRF Step 5, `DEP-OPR-001` | Aguardando contrato técnico e SLA da Travelex. | Aberto |
| H-08 | Inatividade para encerramento comercial | Critério de elegibilidade para encerramento por desinteresse comercial (quantos meses sem operação) não definido. | DRF Encerramento, `DEP-OPR-001` | Proposta de 12 meses sem operação como default, configurável. | Aberto |
| H-09 | Contratos SOCC (RF-API-005) e Matera (RF-API-006) | Integrações SOCC Registro e Matera Abertura declaradas como "a definir" no DRF. Contrato técnico não formalizado. | DRF Step 5, `DEP-API-002` | Contrato REST JSON alinhado a §1.4.3, com idempotência e propagação de identificadores. | Aberto |
| H-11 | OPERTVX-1772 (Liberação IB PJ) | Referenciado no DRF Comercial, sem ticket no lote analisado. | Tickets Jira | Aguardando confirmação ou criação. | Aberto |
| H-12 | GoodGuys SOCC | Integração declarada como "a definir" no DRF, sem critério de ativação do workflow permissivo. | DRF Step 4 | Proposta de ativação por flag SOCC e histórico positivo configurável. | Aberto |
| H-13 | Raiz CNPJ (filial × matriz) | Verificação de primeiros 8 dígitos para identificar filial ou matriz. Sem story OPERTVX criada. | DRF Step 2 | Proposta de criação de story e integração com SOCC. | Aberto |
| H-14 | Refresh de listas restritivas | Cadência e regime de reprocessamento de clientes ativos em atualização de sanções, BadGuys e Receita Federal. | Seção 8.7, `DSP-REF-001..005` | Proposta de sanções diário, Receita semanal, BadGuys em tempo real via push; reprocessamento com roteamento conforme lista atualizada. | Aberto |
| H-15 | Prazos de pendência por tipo | Prazos padrão para pendência `DOCUMENTO`, `INFORMAÇÃO`, `ESCLARECIMENTO` não formalizados. | DRF Step 7 | Proposta de 7 dias, 14 dias e 30 dias (arquivamento) como default, configuráveis por tipo. | Aberto |
| H-16 | Classificações de crimes financeiros | Lista de classificações para processos judiciais, inquéritos policiais e mandados de prisão, marcada como pendente pela Travelex. | DRF Step 4 | Aguardando definição da Travelex. | Aberto |
| H-17 | Mensagens específicas por tipo de reprovação | Mensagens de reprovação a exibir ao cliente em cada classe, definidas em tempo de implantação. | DRF Step 2 e Step 5 | Propostas de mensagens genéricas alinhadas ao princípio anti tipping-off. | Aberto |
| H-18 | Tipo de cliente "MF - automações" | Classificação mencionada como pendente de esclarecimento pela Travelex. | DRF | Aguardando esclarecimento. | Aberto |
| H-19 | Autoridade de desmascarar PII em logs | Papel autorizado e processo de aprovação para desmascarada em contexto de investigação. | `SEG-LOG-004`, `LGP-DIR-006` | Proposta de Auditor Guardline + Compliance Travelex em par, com registro em log privilegiado. | Aberto |
| H-20 | Volumetria acordada | Throughput-alvo (TPS, onboardings por dia, split por canal, pico sazonal, concorrência de analistas). | Seção 7.4, Anexo J | Proposta conservadora baseada em estimativa inicial, revisável após primeira janela operacional. | Aberto |
| H-21 | Concorrência e unicidade de onboarding | Tratamento de mesmo CPF/CNPJ em canais paralelos e retomada em dispositivo distinto. | Seção 3.8, Anexo J | Proposta de bloqueio por SOCC "Em Análise", com timeout de 24h para sessão ativa. | Aberto |
| H-22 | SLAs da API Travelex por endpoint | Valores de P95 e P99 por endpoint Travelex consumido pela Guardline. | `DEP-API-002`, Anexo J | Valores estruturais propostos na Seção 6 e numéricos em adendo. | Aberto |
| H-23 | SLO de disponibilidade por sistema Travelex | SLO mensal por sistema (SOCC, Matera, Change, IB, SAGA/GDAE, NAT, TEDCIP). | `DEP-SLA-001` | Proposta de 99,9% para sistemas bloqueantes e 99,5% para demais. | Aberto |
| H-24 | Calendário de blackout Travelex | Janelas operacionais críticas para composição do blackout conjunto de deploy. | `MUD-JAN-002` | Proposta de último dia útil do mês + primeiros 2 dias úteis + vésperas de feriado. | Aberto |
| H-25 | Canal formal de incidente | Telefones de emergência, e-mail dedicado, portal de tickets e canal síncrono acordados entre partes. | `INC-CAN-001` | Aguardando designação pela Travelex. | Aberto |
| H-26 | Pontos de contato por classe | Responsáveis técnicos e operacionais por interface, por aprovação operacional e por incidente. | `DEP-TVX-004`, `DEP-OPR-001` | Aguardando designação pela Travelex. | Aberto |
| H-27 | Padrão específico de mascaramento em logs | Regra por tipo de dado (por exemplo, quantos dígitos de CPF exibir). | `SEG-LOG-003` | Proposta detalhada no Anexo K a ser consolidada com Travelex. | Aberto |

### H.2 Critério de encerramento

Um item é removido deste anexo quando o adendo correspondente for formalizado, com data, versão do adendo, atores envolvidos e conteúdo acordado. A remoção é registrada em histórico do Anexo H, preservando a rastreabilidade da consolidação ao longo do tempo. Itens que migrarem para o Anexo J são também registrados com a mesma trilha.
