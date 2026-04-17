# DRNF, Anexo K: Aprofundamentos futuros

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

## Anexo K. Aprofundamentos futuros

Este anexo cataloga temas cuja cobertura no DRNF foi intencionalmente reduzida ou estrutural, com detalhamento completo adiado para ciclo subsequente. Diferem do Anexo J (Incertezas abertas) por natureza: aqui não há dúvida de direção, há decisão de priorização que concentra a versão 0.1 no corpo canônico e deixa o aprofundamento técnico para documento dedicado ou para revisões posteriores. Cada entrada descreve o tema, o motivo do adiamento e a forma esperada da entrega subsequente.

### K.1 Catálogo completo de erros por domínio

O DRNF preserva o catálogo em uso no iframe (`INT-ERR-008`) e define o envelope canônico de erro (`INT-ERR-003`), mas não normaliza um catálogo completo por domínio.

| Aspecto | Situação |
|---|---|
| Motivo do adiamento | A normalização completa exige levantamento detalhado de todos os caminhos de erro em API Guardline, webhooks, ONP, CMP, integração com bureaux, integração com Travelex, motor FPP, OCR IA, Kevin IA. O esforço é incompatível com o ciclo de consolidação do DRNF em sua versão inicial. |
| Forma esperada da entrega subsequente | Documento dedicado (proposta: DRNF Anexo de Erros) com catálogo por domínio (auth, validação, integração Travelex, bureaux, biometria, upload, regras de negócio, PLD, mesa), incluindo código semântico, código HTTP associado, mensagem cliente-safe, mensagem interna para log, remediação recomendada e referência ao requisito do DRNF que o fundamenta. |
| Critério de conclusão | Catálogo exposto em canal acessível à Travelex (por exemplo, anexo do OpenAPI) e referência cruzada a partir deste DRNF. |

### K.2 Governança de modelos de inteligência artificial

O DRNF reconhece que decisões automatizadas no motor FPP, no Kevin IA e no OCR IA operam sob regime de four-eyes humano em decisão regulada (`AUD-LOG-004`) e sob governança de configuração em três níveis (Seção 10), mas não estabelece o framework completo de governança de IA.

| Aspecto | Situação |
|---|---|
| Motivo do adiamento | Governança de IA cobre temas extensos: explicabilidade de decisão, detecção de drift (mudanças em distribuição de dados de entrada), controle de viés, auditoria de modelo, responsabilidade humana em cadeia de decisão, transparência perante titular e autoridade. Cada tema exige tratamento próprio e ciclo de aprovação específico. |
| Forma esperada da entrega subsequente | Documento dedicado de governança de IA, distinto do DRNF, cobrindo os temas acima com estrutura canônica análoga (prosa mais normativo), aplicável a FPP, Kevin IA e OCR IA, com intersecções declaradas com Seção 9 (auditoria) e Seção 10 (governança de configuração). |
| Critério de conclusão | Documento publicado, acordado com Travelex como parte contratual complementar. |

### K.3 Suporte e operação regular

O DRNF trata apenas notificação e resposta a incidente (Anexo G). Canais de abertura de chamado de suporte regular, SLAs por severidade de suporte, horários de atendimento, rotação de plantão, escalonamento por canal comercial e demais aspectos operacionais do suporte não escopam este DRNF.

| Aspecto | Situação |
|---|---|
| Motivo do adiamento | Suporte regular é documento contratual de natureza operacional e comercial, separado por convenção do DRNF técnico. |
| Forma esperada da entrega subsequente | Documento de suporte produzido pela Guardline, acordado com a Travelex, cobrindo severidade, canais, SLAs, pontos de contato, horários, rotação, escalonamento e métricas de cumprimento. |
| Critério de conclusão | Documento assinado e vigente, com referências cruzadas aplicáveis a partir do DRNF. |

### K.4 Certificações externas exigíveis

O DRNF não estipula obrigação contratual de certificações formais (SOC 2 Type II, ISO 27001, ISO 27701, PCI DSS). A Guardline mantém aderência voluntária aos padrões de mercado aplicáveis.

| Aspecto | Situação |
|---|---|
| Motivo do adiamento | Eventual exigência de certificação é decisão contratual da Travelex, com implicações de custo, tempo e escopo. A ausência de exigência no DRNF preserva espaço para decisão informada. |
| Forma esperada da entrega subsequente | Adendo contratual específico, caso a Travelex venha a exigir certificação declarada. O adendo identifica o padrão, o prazo de obtenção, o regime de auditoria externa aceito e o efeito sobre outras obrigações. |
| Critério de conclusão | Adendo acordado quando aplicável. |

### K.5 Consentimento LGPD versionado

O DRNF exige armazenamento de cada consentimento com timestamp, hash, IP e geolocalização (`LGP-BSL-005`), mas não normatiza a mecânica de revalidação de consentimento quando a Travelex publica nova versão de termo.

| Aspecto | Situação |
|---|---|
| Motivo do adiamento | A revalidação é decisão conjunta de produto e compliance Travelex, com diversas estratégias aceitáveis (prompt no próximo acesso, comunicação por e-mail, suspensão progressiva em inércia). A escolha impacta UX e compliance; não é decisão técnica isolada da Guardline. |
| Forma esperada da entrega subsequente | Documento de processo LGPD versionado, acordado entre Guardline e Travelex, com regra de revalidação por tipo de termo, canal de comunicação, prazo de carência e efeito em caso de inércia. | 
| Critério de conclusão | Processo acordado e refletido tanto em Seção 4 (requisito adicional) quanto em operação prática. |

### K.6 Padrão específico de mascaramento em logs

A Seção 3 exige mascaramento de PII em logs (`SEG-LOG-001..005`), sem especificar o padrão por tipo de dado.

| Aspecto | Situação |
|---|---|
| Motivo do adiamento | O padrão exato (quantos dígitos exibir, quais algoritmos de hash aplicar, quando apresentar formato reduzido versus hash, como tratar campos compostos) é decisão técnica detalhada cujo nível de profundidade não cabe no corpo do DRNF. |
| Forma esperada da entrega subsequente | Documento técnico detalhado ("Guia de Mascaramento de PII em Logs"), com regra por tipo (CPF, CNPJ, nome, endereço, telefone, e-mail, passaporte, dados bancários, campos livres com potencial de PII), exemplos, testes de conformidade e referência a `SEG-LOG-003`. |
| Critério de conclusão | Guia publicado, incorporado ao pipeline de CI com verificação automática de conformidade e referência cruzada a partir do DRNF. |

### K.7 Catálogo de operações da CMP por papel

O DRNF define papéis em `SEG-RBAC-001` e regras de acesso por papel em toda a Seção 3 e na Seção 9. Um catálogo exaustivo de operações por papel (matriz quem-pode-o-quê) aprofunda o tema de forma operacional.

| Aspecto | Situação |
|---|---|
| Motivo do adiamento | Matriz completa é extensiva e evolui com cada nova funcionalidade da CMP. Mantê-la no corpo do DRNF geraria revisões frequentes em matéria majoritariamente operacional. |
| Forma esperada da entrega subsequente | Matriz mantida em documento vivo, sincronizada com o RBAC em código, revisada em ciclo mensal. |
| Critério de conclusão | Matriz publicada e revisada com a cadência declarada. |

### K.8 Exercícios de continuidade e red team planejados

Seção 8 e Anexo D estabelecem cadência de exercícios (restore mensal, DR anual, pentest semestral, red team desejável anual). O plano detalhado de cada exercício (cenário, escopo, atores, critério de sucesso) é elaborado a cada rodada.

| Aspecto | Situação |
|---|---|
| Motivo do adiamento | Planos de exercício são artefatos operacionais com cadência própria. A adaptação a cenário novo a cada ciclo é parte do valor do exercício. |
| Forma esperada da entrega subsequente | Plano individual por rodada, arquivado em trilha de auditoria. Sumário em relatório semestral (`REP-AUD-002`). |
| Critério de conclusão | Plano executado e sumarizado a cada rodada. |

### K.9 Integração com ferramentas APM da Travelex

O Anexo A recomenda propagação de W3C Trace Context (`OBS-TRC-002`) e oferece à Travelex acesso a painel operacional dedicado (`OBS-APM-005`). Integração direta com ferramenta APM da Travelex (consumo de métricas, alertas, traces) é capacidade avançada não escopada aqui.

| Aspecto | Situação |
|---|---|
| Motivo do adiamento | Integração depende da stack que a Travelex adotar e das ferramentas que já operar. |
| Forma esperada da entrega subsequente | Adendo de integração APM específico quando houver interesse da Travelex. |
| Critério de conclusão | Adendo acordado e implementado. |
