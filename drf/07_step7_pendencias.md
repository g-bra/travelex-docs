# DRF 7. Step 7, Pendências

Projeto de Onboarding Travelex Bank sobre plataforma Guardline.

Sétimo step do pipeline. Trata dos casos pendenciados pela mesa no Step 6, com criação de pendência formal, notificação ao parceiro ou cliente, coleta da resposta e reanálise do caso. Opera sob princípio anti tipping-off: pendência expõe o que é pedido, não o motivo real por trás.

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
0.1|2026-04-17|Guardline|Versão inicial. 16 regras universais, 4 regras canal-específicas e 12 critérios de aceite.

## Resumo do step

Quando a mesa opta por Pendenciar, o analista seleciona template específico da pendência (DOCUMENTO, INFORMAÇÃO, ESCLARECIMENTO) e descreve o que é necessário. Webhook é emitido à Travelex para notificar o parceiro ou o cliente conforme canal. O parceiro ou cliente responde pelo portal (Parceiro) ou por link seguro (B2C), e o caso retorna à mesma fila que criou a pendência para reanálise em four-eyes. Cada ciclo de pendência mantém o SLA da fila.

## Objetivos

- Coletar informações ou documentos faltantes para decisão da mesa sem revelar motivo real ao usuário.
- Preservar princípio anti tipping-off na descrição da pendência.
- Garantir SLA de resposta e ciclo de lembretes automáticos.
- Retornar o caso para reanálise com histórico completo.

## Pré-requisitos

- Step 6 concluído com ação Pendenciar emitida por analista de N1 Cadastro, N2 PLD ou Fraude.
- Catálogo de templates de pendência configurado e aprovado por Travelex Compliance.
- Integrações webhook (RF-PTL-004), API de resposta (RF-PTL-005) e link seguro para uploads disponíveis.

## Regras universais

### Criação da pendência

#### DRF-RN-7-01 Template específico obrigatório

- Aplicabilidade: Todos.
- Enunciado: o analista DEVE selecionar template específico catalogado na biblioteca de templates. Criação de pendência com texto livre sem template correspondente NÃO É permitida no fluxo padrão.

#### DRF-RN-7-02 Categoria da pendência

- Aplicabilidade: Todos.
- Enunciado: cada pendência DEVE ser classificada em uma de três categorias: DOCUMENTO, INFORMAÇÃO ou ESCLARECIMENTO. Categoria determina o tipo esperado de resposta.

#### DRF-RN-7-03 Observações complementares opcionais

- Aplicabilidade: Todos.
- Enunciado: o analista PODE adicionar observações complementares ao template selecionado. Observações DEVEM respeitar o princípio anti tipping-off, não revelando motivo real do hit.

### Comunicação

#### DRF-RN-7-04 Webhook onboarding.pending

- Aplicabilidade: Todos.
- Enunciado: criação de pendência DEVE disparar webhook `onboarding.pending` com payload canônico contendo execution_id, categoria, descrição do template, timestamp. Motivo real do hit NÃO DEVE constar do payload.

#### DRF-RN-7-05 Comunicação operada pela Travelex

- Aplicabilidade: Todos.
- Enunciado: a Travelex DEVE operar a comunicação ao usuário (parceiro via portal, cliente via e-mail ou SMS) a partir do webhook. A Guardline NÃO DEVE enviar e-mail ou SMS diretamente ao cliente.

### Resposta

#### DRF-RN-7-06 Canal de resposta por canal de origem

- Aplicabilidade: Todos.
- Enunciado: a resposta à pendência DEVE ser coletada pelo canal apropriado: Portal do Parceiro (para canal Parceiro no iframe), link seguro de upload (para canal B2C e para cliente no whitelabel), CMP direta (para canal Comercial).

#### DRF-RN-7-07 API canônica de resposta

- Aplicabilidade: Todos.
- Enunciado: a resposta DEVE ser submetida à Guardline via API RF-PTL-005 (ou equivalente por canal), com payload canônico contendo caseId, pendencyId, texto da resposta, documentos anexados (opcional), timestamp.

### Reanálise

#### DRF-RN-7-08 Retorno à fila de origem

- Aplicabilidade: Todos.
- Enunciado: recebida a resposta, o caso DEVE retornar à mesma fila que criou a pendência (N1 Cadastro, N2 PLD ou Fraude), não a outra fila.

#### DRF-RN-7-09 Four-eyes na reanálise

- Aplicabilidade: Todos.
- Enunciado: a reanálise DEVE seguir four-eyes conforme Step 6. Resultado possível: Aprovar, Negar, criar nova Pendência.

#### DRF-RN-7-10 Múltiplas pendências em um caso

- Aplicabilidade: Todos.
- Enunciado: um caso PODE ter mais de uma pendência simultânea, uma por fila ou múltiplas na mesma fila. Comportamento exato em paralelo ou sequencial e retorno à mesa pendente de definição, ver `canais/parceiro/03_gaps_a_validar.md` GAP-006.

### Ciclo de lembretes

#### DRF-RN-7-11 Lembretes automáticos escalonados

- Aplicabilidade: Todos.
- Enunciado: sistema DEVE disparar lembretes automáticos em 7 dias e 14 dias após criação, com textos diferenciados por categoria e canal.

#### DRF-RN-7-12 Expiração em 30 dias

- Aplicabilidade: Todos.
- Enunciado: pendência não respondida em 30 dias DEVE expirar automaticamente, com arquivamento do caso em status específico "Pendência Expirada". Reabertura exige nova solicitação e reinicia o fluxo a partir do Step 2.

### SLA e visibilidade

#### DRF-RN-7-13 SLA da fila é preservado

- Aplicabilidade: Todos.
- Enunciado: durante o período de pendência, o SLA da fila (inclusive SLA VIP de 4 horas) DEVE contar apenas o tempo ativo na fila, não o tempo de espera pela resposta do cliente ou parceiro.

#### DRF-RN-7-14 Status externo Pendenciado

- Aplicabilidade: Todos.
- Enunciado: enquanto o caso estiver pendenciado, o status externo exibido ao usuário DEVE ser "Pendenciado" (`PENDING`), conforme mapeamento em `00_apresentacao.md`.

### Log

#### DRF-RN-7-15 Log completo do ciclo

- Aplicabilidade: Todos.
- Enunciado: cada pendência DEVE ter log contendo: template selecionado, observações, analista criador, four-eyes (na criação quando exigido), timestamp de criação, webhooks emitidos, respostas recebidas, reanálise e decisão final. Retenção de 10 anos.

#### DRF-RN-7-16 Anti tipping-off na resposta ao cliente

- Aplicabilidade: Todos.
- Enunciado: após reanálise com decisão final (Aprovar ou Negar), a comunicação ao cliente DEVE respeitar anti tipping-off, usando status canônico (`APPROVED` ou `NOT_AUTHORIZED`) sem revelar motivo real.

## Regras canal-específicas

### PAR-RN-7-01 Exibição da pendência no Portal do Parceiro

- Aplicabilidade: Parceiro.
- Enunciado: o Portal do Parceiro DEVE exibir a pendência na lista de cadastros do parceiro com badge de status "Pendenciado", descrição do template e formulário de resposta (texto e upload opcional).

### PAR-RN-7-02 Parceiro como intermediário na resposta

- Aplicabilidade: Parceiro.
- Enunciado: no canal Parceiro, a resposta DEVE ser submetida pelo próprio parceiro, que contata o cliente fora do sistema (telefone, e-mail, presencial). A Guardline não intermedia essa comunicação.

### B2C-RN-7-01 Link seguro ao cliente

- Aplicabilidade: B2C.
- Enunciado: a pendência no canal B2C DEVE gerar link seguro com token embutido e validade configurável, enviado ao cliente por e-mail ou SMS pela Travelex. Formato exato do link pendente de definição, ver `registros/pendencias.md` `IDD-EVT-OPEN-004`.

### COM-RN-7-01 Resposta via CMP pelo Comercial

- Aplicabilidade: Comercial.
- Enunciado: no canal Comercial, a resposta à pendência DEVE ser submetida pelo próprio Comercial na CMP, após contato off-system com o cliente.

## Critérios de aceite universais

### DRF-CA-7-01 Template obrigatório

- Aplicabilidade: Todos.
- Dado que um analista crie pendência, quando submeter, então template específico DEVE estar selecionado; submissão sem template NÃO DEVE ser aceita.

### DRF-CA-7-02 Categoria registrada

- Aplicabilidade: Todos.
- Dado que uma pendência seja criada, quando persistida, então a categoria DEVE ser DOCUMENTO, INFORMAÇÃO ou ESCLARECIMENTO.

### DRF-CA-7-03 Webhook onboarding.pending

- Aplicabilidade: Todos.
- Dado que uma pendência seja criada, quando persistida, então webhook `onboarding.pending` DEVE ser emitido à Travelex em até 5 segundos.

### DRF-CA-7-04 Anti tipping-off no payload

- Aplicabilidade: Todos.
- Dado que o webhook de pendência seja emitido, quando o payload for inspecionado, então NÃO DEVE conter motivo real do hit nem score do caso.

### DRF-CA-7-05 Resposta retorna à fila de origem

- Aplicabilidade: Todos.
- Dado que a Guardline receba resposta via RF-PTL-005, quando processada, então o caso DEVE retornar à mesma fila que criou a pendência.

### DRF-CA-7-06 Four-eyes na reanálise

- Aplicabilidade: Todos.
- Dado que um analista avalie a resposta, quando decidir, então four-eyes obrigatório DEVE ser aplicado conforme Step 6.

### DRF-CA-7-07 Lembrete em 7 dias

- Aplicabilidade: Todos.
- Dado que uma pendência não tenha resposta em 7 dias, quando o cron de lembretes executar, então lembrete automático DEVE ser disparado à Travelex via webhook apropriado.

### DRF-CA-7-08 Lembrete urgente em 14 dias

- Aplicabilidade: Todos.
- Dado que uma pendência não tenha resposta em 14 dias, quando o cron executar, então lembrete urgente DEVE ser disparado.

### DRF-CA-7-09 Expiração em 30 dias

- Aplicabilidade: Todos.
- Dado que uma pendência permaneça sem resposta por 30 dias, quando o cron executar, então a pendência DEVE ser arquivada automaticamente com status "Pendência Expirada".

### DRF-CA-7-10 SLA preservado

- Aplicabilidade: Todos.
- Dado que um caso VIP receba pendência, quando o SLA for recalculado, então DEVE contar apenas o tempo ativo em fila, não o tempo de espera pela resposta.

### DRF-CA-7-11 Status externo Pendenciado

- Aplicabilidade: Todos.
- Dado que um caso esteja pendenciado, quando o status externo for consultado, então o valor DEVE ser "Pendenciado" (`PENDING`).

### DRF-CA-7-12 Log de ciclo completo

- Aplicabilidade: Todos.
- Dado que uma pendência seja concluída, quando o log for gravado, então DEVE conter template, observações, analista, webhooks emitidos, respostas, reanálise e decisão final, retido por 10 anos.

## Saída do step

Com reanálise concluída:

- Se aprovação: retorna ao Step 5 para execução da cadeia pós-aprovação.
- Se negação: retorna ao Step 5 com status `NOT_AUTHORIZED`.
- Se nova pendência: ciclo é reiniciado no próprio Step 7, com nova pendência criada.

Com expiração:

- Caso arquivado em "Pendência Expirada"; reativação exige nova solicitação a partir do Step 2.

## Cross-references

- DRNF: `INT-WHK-*` (webhooks), `SEG-RBAC-*` (four-eyes), `AUD-LOG-*` (log imutável), `LGP-RET-*` (retenção), `DEP-OPR-005` (comunicação ao cliente).
- IDD: `S4` (sequência de pendência), eventos em §6.
- Registros: pendências `H-15` (prazos de pendência), `H-17` (mensagens); incertezas `J-11` (fechamento em lote).
- Canais: `canais/parceiro/03_gaps_a_validar.md` GAP-006 (pendências múltiplas simultâneas); `canais/parceiro/copy/copy_deck.json` (PAR-COPY-PEN-*); `canais/parceiro/copy/matriz_anti_tipping_off.md`.
