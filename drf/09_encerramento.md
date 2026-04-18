# DRF 9. Step 9, Encerramento de relacionamento

Projeto de Onboarding Travelex Bank sobre plataforma Guardline.

Nono e último step do pipeline. Trata do encerramento do relacionamento entre o cliente e o Travelex Bank em três cenários canônicos: encerramento voluntário (solicitação do cliente), encerramento compulsório (decisão regulatória ou de compliance) e encerramento por desinteresse comercial (inatividade ou desalinhamento estratégico). Todos os cenários passam por N1 Cadastro e N2 PLD antes da efetivação no SOCC.

## Controle do documento

Campo|Valor
---|---
Versão|0.1
Data|2026-04-17
Status|Proposto
Autoria|Guardline

## Histórico de alterações

Versão|Data|Autor|Alterações
---|---|---|---
0.1|2026-04-17|Guardline|Versão inicial. 18 regras universais cobrindo três cenários de encerramento, fluxo de aprovação N1 e N2, propagação SOCC e Matera e Change, mensagens anti tipping-off em encerramento compulsório. 14 critérios de aceite.

## Resumo do step

Em qualquer cenário, o encerramento passa obrigatoriamente por análise de N1 Cadastro (operações pendentes, saldos, contratos vigentes) e N2 PLD (obrigações regulatórias). Após aprovação bilateral, a API Travelex executa o cancelamento em SOCC, Matera e Change através de endpoint único (OPERTVX-ENC-01). Retenção mínima de 10 anos dos dados do cliente após encerramento, conforme DRNF. Reativação exige novo onboarding completo.

## Objetivos

- Garantir encerramento ordenado com validação prévia de operações pendentes e obrigações regulatórias.
- Preservar rastro auditável de decisão com trilha N1 e N2.
- Efetivar o encerramento nos sistemas Travelex (SOCC, Matera, Change) via endpoint único.
- Comunicar o encerramento ao cliente com mensagem adequada ao cenário.

## Pré-requisitos

- Cliente em estado ativo ou bloqueado no SOCC.
- Integração OPERTVX-ENC-01 (endpoint único de cancelamento) disponível; contratos SOCC e Matera (OPERTVX-1766, OPERTVX-1768) operacionais.
- Papéis N1 Cadastro e N2 PLD disponíveis na CMP.

## Regras universais

### Cenários de encerramento

#### DRF-RN-9-01 Três cenários canônicos

- Aplicabilidade: Todos.
- Enunciado: o encerramento DEVE ser classificado em um de três cenários: Voluntário (iniciado pelo cliente), Compulsório (iniciado pelo banco por razão regulatória ou de compliance), Desinteresse Comercial (iniciado pelo comercial ou parceiro por inatividade ou desalinhamento estratégico).

#### DRF-RN-9-02 Gatilho do encerramento voluntário

- Aplicabilidade: Todos.
- Enunciado: o encerramento voluntário DEVE ser acionado a partir de canal de atendimento da Travelex (telefone, e-mail, portal do parceiro ou CMP comercial). A Guardline não aceita pedido direto do cliente via API.

#### DRF-RN-9-03 Gatilho do encerramento compulsório

- Aplicabilidade: Todos.
- Enunciado: o encerramento compulsório DEVE ser acionado por motor (ex: detecção de atividade proibida em Re-KYC) ou manualmente por analista na CMP mediante evidência documentada. Motivos válidos incluem atividade proibida conforme ABR, sanção confirmada, fraude confirmada, descumprimento regulatório grave.

#### DRF-RN-9-04 Gatilho do encerramento por desinteresse comercial

- Aplicabilidade: Todos.
- Enunciado: o encerramento por desinteresse comercial DEVE ser acionado pelo comercial Travelex (via CMP) ou pelo parceiro (via Portal). Solicitação DEVE conter justificativa textual obrigatória.

### Fluxo de aprovação

#### DRF-RN-9-05 N1 Cadastro valida operações pendentes

- Aplicabilidade: Todos.
- Enunciado: em qualquer cenário, N1 Cadastro DEVE validar a ausência de operações de câmbio pendentes, saldos em aberto e contratos vigentes antes de aprovar o encerramento.

#### DRF-RN-9-06 N2 PLD valida obrigações regulatórias

- Aplicabilidade: Todos.
- Enunciado: em qualquer cenário, N2 PLD DEVE validar a ausência de obrigações regulatórias pendentes e investigações em andamento antes de aprovar o encerramento.

#### DRF-RN-9-07 Four-eyes em cada fila

- Aplicabilidade: Todos.
- Enunciado: tanto N1 Cadastro quanto N2 PLD DEVEM operar sob four-eyes obrigatório conforme Step 6.

#### DRF-RN-9-08 Suspensão por pendências

- Aplicabilidade: Todos.
- Enunciado: se N1 ou N2 identificarem pendência (operação aberta, obrigação regulatória), o encerramento DEVE ser suspenso até resolução. Cliente e parceiro DEVEM ser notificados sobre a pendência, sem revelar motivo real quando aplicável.

### Efetivação

#### DRF-RN-9-09 Endpoint único de cancelamento

- Aplicabilidade: Todos.
- Enunciado: após aprovação bilateral (N1 e N2), a API Travelex DEVE receber solicitação via endpoint único OPERTVX-ENC-01, que cancela SOCC, Matera e Change em uma única chamada transacional.

#### DRF-RN-9-10 Status SOCC Encerrado

- Aplicabilidade: Todos.
- Enunciado: o SOCC DEVE registrar status "Encerrado" com motivo específico: "Voluntário", "Compulsório", "Desinteresse comercial", conforme cenário.

#### DRF-RN-9-11 Desativação em todos os sistemas

- Aplicabilidade: Todos.
- Enunciado: contas DEVEM ser desativadas em todos os sistemas envolvidos (SOCC, Matera, Change e módulos de IB liberados), em operação atômica quando possível.

### Comunicação

#### DRF-RN-9-12 Mensagem ao cliente em cenário voluntário

- Aplicabilidade: Todos.
- Enunciado: em encerramento voluntário, o cliente DEVE receber confirmação explícita do encerramento, com detalhes acessórios pertinentes (data de efetivação, canal de atendimento para dúvidas).

#### DRF-RN-9-13 Mensagem genérica em cenário compulsório

- Aplicabilidade: Todos.
- Enunciado: em encerramento compulsório, a comunicação ao cliente DEVE ser genérica, sem revelar motivo real, conforme princípio anti tipping-off. Texto canônico registrado em `canais/<canal>/copy/matriz_anti_tipping_off.md` (PAR-ATO-23 no canal Parceiro).

#### DRF-RN-9-14 Mensagem em desinteresse comercial

- Aplicabilidade: Todos.
- Enunciado: em encerramento por desinteresse comercial, a comunicação ao cliente DEVE informar o motivo (inatividade) e orientar canal para eventual reativação.

### Dossiê e retenção

#### DRF-RN-9-15 Dossiê de encerramento

- Aplicabilidade: Todos.
- Enunciado: o encerramento DEVE gerar dossiê PDF final contendo cenário, motivo, evidências, aprovações N1 e N2, timeline completo e timestamp. Hash SHA-256 registrado em trilha append-only.

#### DRF-RN-9-16 Retenção mínima de 10 anos

- Aplicabilidade: Todos.
- Enunciado: dados cadastrais, documentos, dossiês e logs DEVEM ser preservados por no mínimo 10 anos após o encerramento, conforme CMN 3978/2020 e DRNF `LGP-RET-*`.

### Reativação

#### DRF-RN-9-17 Reativação exige novo onboarding

- Aplicabilidade: Todos.
- Enunciado: cliente encerrado que deseje reativar o relacionamento DEVE passar por novo processo de onboarding completo a partir do Step 2. Histórico anterior permanece na base para consulta de auditoria, mas não é reaproveitado automaticamente.

### Segregação de visibilidade

#### DRF-RN-9-18 Visibilidade por carteira mantida

- Aplicabilidade: Todos.
- Enunciado: a segregação de visibilidade por carteira (comercial, parceiro) descrita em `drnf/` e nos Steps 1 e 6 DEVE ser preservada para encerramentos: cada carteira vê apenas os encerramentos da própria base.

## Critérios de aceite universais

### DRF-CA-9-01 Três cenários distintos

- Aplicabilidade: Todos.
- Dado que um encerramento seja solicitado, quando o caso for criado, então DEVE ser classificado em um de três cenários (Voluntário, Compulsório, Desinteresse Comercial).

### DRF-CA-9-02 Encerramento voluntário via canal de atendimento

- Aplicabilidade: Todos.
- Dado que o cliente solicite encerramento voluntário, quando o pedido for registrado na CMP, então DEVE vir de canal de atendimento Travelex (telefone, e-mail, Portal do Parceiro ou CMP).

### DRF-CA-9-03 Encerramento compulsório com evidência

- Aplicabilidade: Todos.
- Dado que o analista inicie encerramento compulsório, quando submeter, então evidência documentada (atividade proibida, sanção, fraude confirmada, descumprimento) DEVE estar anexada ou referenciada.

### DRF-CA-9-04 Encerramento por desinteresse com justificativa

- Aplicabilidade: Todos.
- Dado que um comercial ou parceiro inicie encerramento por desinteresse, quando submeter, então justificativa textual obrigatória DEVE estar preenchida.

### DRF-CA-9-05 N1 Cadastro valida operações

- Aplicabilidade: Todos.
- Dado que o encerramento chegue à fila N1, quando o analista avaliar, então DEVE verificar operações pendentes, saldos em aberto e contratos vigentes antes de aprovar.

### DRF-CA-9-06 N2 PLD valida obrigações

- Aplicabilidade: Todos.
- Dado que o encerramento chegue à fila N2 PLD, quando o analista avaliar, então DEVE verificar obrigações regulatórias e investigações em andamento antes de aprovar.

### DRF-CA-9-07 Suspensão por pendência

- Aplicabilidade: Todos.
- Dado que N1 ou N2 identifiquem pendência, quando a encontrarem, então o encerramento DEVE ser suspenso com notificação ao solicitante, sem revelar motivo real quando o cenário for compulsório.

### DRF-CA-9-08 Cancelamento via endpoint único

- Aplicabilidade: Todos.
- Dado que N1 e N2 aprovem o encerramento, quando a Guardline acionar a Travelex, então a chamada DEVE ser feita via OPERTVX-ENC-01, cancelando SOCC, Matera e Change em chamada atômica.

### DRF-CA-9-09 SOCC Encerrado com motivo

- Aplicabilidade: Todos.
- Dado que o cancelamento seja executado, quando o SOCC for atualizado, então o status DEVE ser "Encerrado" com motivo igual a "Voluntário", "Compulsório" ou "Desinteresse Comercial", conforme cenário.

### DRF-CA-9-10 Mensagem genérica em compulsório

- Aplicabilidade: Todos.
- Dado que o encerramento seja compulsório, quando a comunicação for enviada ao cliente, então DEVE conter texto genérico sem revelar motivo real, conforme matriz anti tipping-off.

### DRF-CA-9-11 Dossiê gerado

- Aplicabilidade: Todos.
- Dado que o encerramento seja efetivado, quando concluído, então dossiê PDF DEVE ser gerado com cenário, motivo, evidências, aprovações N1 e N2, timeline e hash SHA-256.

### DRF-CA-9-12 Retenção 10 anos

- Aplicabilidade: Todos.
- Dado que um encerramento seja efetivado, quando o sistema registrar, então os dados DEVEM ser preservados por no mínimo 10 anos, conforme DRNF `LGP-RET-*`.

### DRF-CA-9-13 Reativação como novo onboarding

- Aplicabilidade: Todos.
- Dado que um cliente encerrado deseje reativar, quando solicitar, então DEVE iniciar novo onboarding completo a partir do Step 2; o histórico anterior permanece acessível apenas para auditoria.

### DRF-CA-9-14 Segregação de visibilidade preservada

- Aplicabilidade: Todos.
- Dado que um encerramento ocorra em carteira específica, quando outros comerciais ou parceiros acessarem a CMP, então NÃO DEVEM ver esse encerramento, preservando a segregação do Step 1.

## Saída do step

Encerramento efetivado:

- Status SOCC Encerrado com motivo canônico.
- Contas desativadas em todos os sistemas.
- Dossiê preservado por 10 anos.
- Comunicação ao cliente executada pela Travelex conforme cenário.

Encerramento suspenso por pendência:

- Caso aguarda resolução da pendência antes de avançar.
- Cliente é notificado conforme cenário e contexto de anti tipping-off.

## Fora de escopo

- Cancelamento iniciado diretamente pelo cliente via aplicativo Travelex: fora deste projeto. Encerramentos neste escopo são tratados exclusivamente pelos canais listados em DRF-RN-9-02 a DRF-RN-9-04.
- Gestão de contestação de encerramento compulsório: fora deste escopo, tratada em documento jurídico separado.

## Cross-references

- DRNF: `LGP-RET-*` (retenção 10 anos), `LGP-OPR-*` (papéis LGPD), `AUD-DOS-*` (dossiê), `SEG-RBAC-*` (four-eyes nas filas).
- IDD: `S7` (encerramento voluntário), `S8` (compulsório), `S9` (desinteresse comercial), `EP-TVX-*` (endpoint único de encerramento).
- Registros: pendências `H-08` (critério de inatividade para desinteresse comercial).
- Canais: `canais/parceiro/copy/matriz_anti_tipping_off.md` (PAR-ATO-23, PAR-ATO-24, PAR-ATO-25).
- Tickets Travelex: OPERTVX-ENC-01 a OPERTVX-ENC-08 (histórias de encerramento no DRF de Encerramento Travelex).
