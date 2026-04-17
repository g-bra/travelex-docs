# Registro de aprofundamentos futuros

Temas cuja cobertura estrutural foi intencionalmente reduzida, com detalhamento completo adiado para ciclo subsequente. Diferem das incertezas: aqui não há dúvida de direção, há decisão de priorização. Consolida o antigo DRNF Anexo K e os itens "OPEN" de natureza aprofundamento originados no IDD.

## Controle do documento

| Campo | Valor |
|---|---|
| Versão | 0.1 |
| Data | 2026-04-17 |
| Status | Em elaboração |
| Autoria | Guardline |

## DRNF

### K.1 Catálogo completo de erros por domínio

O DRNF preserva o catálogo em uso no iframe (`INT-ERR-008`) e define o envelope canônico de erro (`INT-ERR-003`), mas não normaliza um catálogo completo por domínio.

| Aspecto | Situação |
|---|---|
| Motivo do adiamento | A normalização completa exige levantamento detalhado de todos os caminhos de erro em API Guardline, webhooks, ONP, CMP, integração com bureaux, integração com Travelex, motor FPP, OCR IA, Kevin IA. |
| Forma esperada da entrega subsequente | Documento dedicado com catálogo por domínio (auth, validação, integração Travelex, bureaux, biometria, upload, regras de negócio, PLD, mesa), incluindo código semântico, código HTTP associado, mensagem cliente-safe, mensagem interna para log, remediação recomendada e referência ao requisito do DRNF que o fundamenta. |
| Critério de conclusão | Catálogo exposto em canal acessível à Travelex e referência cruzada a partir do DRNF. |

### K.2 Governança de modelos de inteligência artificial

O DRNF reconhece que decisões automatizadas no motor FPP, no Kevin IA e no OCR IA operam sob regime de four-eyes humano em decisão regulada (`AUD-LOG-004`) e sob governança de configuração em três níveis (Seção 10), mas não estabelece o framework completo de governança de IA.

| Aspecto | Situação |
|---|---|
| Motivo do adiamento | Governança de IA cobre temas extensos: explicabilidade de decisão, detecção de drift, controle de viés, auditoria de modelo, responsabilidade humana em cadeia de decisão, transparência perante titular e autoridade. |
| Forma esperada da entrega subsequente | Documento dedicado de governança de IA, distinto do DRNF, cobrindo os temas acima, aplicável a FPP, Kevin IA e OCR IA. |
| Critério de conclusão | Documento publicado, acordado com Travelex como parte contratual complementar. |

### K.3 Suporte e operação regular

O DRNF trata apenas notificação e resposta a incidente (Anexo G). Canais de abertura de chamado de suporte regular, SLAs por severidade de suporte, horários de atendimento, rotação de plantão, escalonamento por canal comercial e demais aspectos operacionais não escopam este DRNF.

| Aspecto | Situação |
|---|---|
| Motivo do adiamento | Suporte regular é documento contratual de natureza operacional e comercial, separado por convenção do DRNF técnico. |
| Forma esperada da entrega subsequente | Documento de suporte produzido pela Guardline, acordado com a Travelex. |
| Critério de conclusão | Documento assinado e vigente, com referências cruzadas aplicáveis a partir do DRNF. |

### K.4 Certificações externas exigíveis

O DRNF não estipula obrigação contratual de certificações formais (SOC 2 Type II, ISO 27001, ISO 27701, PCI DSS).

| Aspecto | Situação |
|---|---|
| Motivo do adiamento | Eventual exigência de certificação é decisão contratual da Travelex, com implicações de custo, tempo e escopo. |
| Forma esperada da entrega subsequente | Adendo contratual específico, caso a Travelex venha a exigir certificação declarada. |
| Critério de conclusão | Adendo acordado quando aplicável. |

### K.5 Consentimento LGPD versionado

O DRNF exige armazenamento de cada consentimento com timestamp, hash, IP e geolocalização (`LGP-BSL-005`), mas não normatiza a mecânica de revalidação de consentimento em novas versões de termo.

| Aspecto | Situação |
|---|---|
| Motivo do adiamento | A revalidação é decisão conjunta de produto e compliance Travelex, com diversas estratégias aceitáveis. |
| Forma esperada da entrega subsequente | Documento de processo LGPD versionado, acordado entre Guardline e Travelex. |
| Critério de conclusão | Processo acordado e refletido na Seção 4 do DRNF e em operação prática. |

### K.6 Padrão específico de mascaramento em logs

A Seção 3 do DRNF exige mascaramento de PII em logs (`SEG-LOG-001..005`), sem especificar o padrão por tipo de dado.

| Aspecto | Situação |
|---|---|
| Motivo do adiamento | O padrão exato (quantos dígitos exibir, algoritmos de hash aplicáveis, tratamento de campos compostos) é decisão técnica detalhada cujo nível de profundidade não cabe no corpo do DRNF. |
| Forma esperada da entrega subsequente | "Guia de Mascaramento de PII em Logs", com regra por tipo (CPF, CNPJ, nome, endereço, telefone, e-mail, passaporte, dados bancários, campos livres com potencial de PII), exemplos, testes de conformidade e referência a `SEG-LOG-003`. |
| Critério de conclusão | Guia publicado, incorporado ao pipeline de CI com verificação automática de conformidade. |

### K.7 Catálogo de operações da CMP por papel

O DRNF define papéis em `SEG-RBAC-001` e regras de acesso por papel em toda a Seção 3 e na Seção 9. Um catálogo exaustivo de operações por papel aprofunda o tema de forma operacional.

| Aspecto | Situação |
|---|---|
| Motivo do adiamento | Matriz completa é extensiva e evolui com cada nova funcionalidade da CMP. |
| Forma esperada da entrega subsequente | Matriz mantida em documento vivo, sincronizada com o RBAC em código, revisada em ciclo mensal. |
| Critério de conclusão | Matriz publicada e revisada com a cadência declarada. |

### K.8 Exercícios de continuidade e red team planejados

Seção 8 e Anexo D estabelecem cadência de exercícios (restore mensal, DR anual, pentest semestral, red team desejável anual). O plano detalhado de cada exercício é elaborado a cada rodada.

| Aspecto | Situação |
|---|---|
| Motivo do adiamento | Planos de exercício são artefatos operacionais com cadência própria. A adaptação a cenário novo a cada ciclo é parte do valor do exercício. |
| Forma esperada da entrega subsequente | Plano individual por rodada, arquivado em trilha de auditoria. Sumário em relatório semestral (`REP-AUD-002`). |
| Critério de conclusão | Plano executado e sumarizado a cada rodada. |

### K.9 Integração com ferramentas APM da Travelex

O Anexo A recomenda propagação de W3C Trace Context (`OBS-TRC-002`) e oferece à Travelex acesso a painel operacional dedicado (`OBS-APM-005`). Integração direta com ferramenta APM da Travelex (consumo de métricas, alertas, traces) é capacidade avançada não escopada.

| Aspecto | Situação |
|---|---|
| Motivo do adiamento | Integração depende da stack que a Travelex adotar e das ferramentas que já operar. |
| Forma esperada da entrega subsequente | Adendo de integração APM específico quando houver interesse da Travelex. |
| Critério de conclusão | Adendo acordado e implementado. |

## IDD

Itens originados no IDD de natureza aprofundamento. Preservam os IDs `IDD-*-OPEN-*`.

| # | Origem | Aprofundamento | Forma esperada da entrega |
|---|---|---|---|
| IDD-EPT-GL-OPEN-001 | IDD §4 | Payload completo de `POST /api/v1/lgpd/requests`: tipos de solicitação suportados, campos obrigatórios, formato de entrega do resultado (polling, callback, link seguro). | Formalização em OpenAPI. Ver `LGP-DIR-001..008` e `pendencias.md` H-19. |
| IDD-EPT-GL-OPEN-002 | IDD §4 | Endpoints administrativos adicionais Guardline (gestão de chaves, rotação, provisionamento de usuários da CMP). | Documento operacional separado. Fora de escopo integrativo Travelex. |
| IDD-EVT-OPEN-001 | IDD §6 | Esquemas exatos do campo `data` por evento de webhook. | Formalização em OpenAPI. |
| IDD-EVT-OPEN-003 | IDD §6 | Semântica de `onboarding.completed` em relação a `onboarding.approved`, `onboarding.rejected`, `onboarding.blocked`. | Já especificado em `INT-IFR-003` e `INT-WHK-004`; aprofundamento refere-se apenas à documentação de exemplos e de padrões de consumo. |
| IDD-EVT-PM-OPEN-001 | IDD §7 | Evento PostMessage opcional `language-changed` quando o cliente alterna idioma no iframe. | Avaliar inclusão em revisão de contrato do iframe. Ver `CLI-INT-003`. |
| IDD-EVT-PM-OPEN-002 | IDD §7 | Política em relação a eventos PostMessage duplicados (por exemplo, `ready` reenviado após resumption). | Convenção recomendada em guia de integração futuro. |
| IDD-DAT-OPEN-001 | IDD §13 | Esquemas detalhados de `data` por webhook. | Espelha `IDD-EVT-OPEN-001`. Formalização em OpenAPI. |

## Histórico de alterações

| Versão | Data | Autor | Alterações |
|---|---|---|---|
| 0.1 | 2026-04-17 | Guardline | Versão inicial. Consolidação do antigo DRNF Anexo K (9 aprofundamentos K.1 a K.9) com os itens de natureza aprofundamento originados no IDD. |
