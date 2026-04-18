# versao: 0.1
# data: 2026-04-17
# status: Proposto
# autoria: Guardline
# fonte: drf/07_step7_pendencias.md

# language: pt
@step:7 @canal:todos
Funcionalidade: Step 7, Pendências
  Cobre os critérios de aceite do Step 7 do DRF.

  @DRF-CA-7-01
  Cenário: Template obrigatório
    Dado que um analista crie pendência
    Quando submeter
    Então template específico deve estar selecionado
    E submissão sem template não deve ser aceita

  @DRF-CA-7-02
  Esquema do Cenário: Categoria registrada
    Dado que uma pendência seja criada com categoria "<categoria>"
    Quando persistida
    Então a categoria registrada deve ser "<categoria>"
    Exemplos:
      | categoria       |
      | DOCUMENTO       |
      | INFORMAÇÃO      |
      | ESCLARECIMENTO  |

  @DRF-CA-7-03
  Cenário: Webhook onboarding.pending
    Dado que uma pendência seja criada
    Quando persistida
    Então webhook onboarding.pending deve ser emitido à Travelex em até 5 segundos

  @DRF-CA-7-04
  Cenário: Anti tipping-off no payload
    Dado que o webhook de pendência seja emitido
    Quando o payload for inspecionado
    Então não deve conter motivo real do hit nem score do caso

  @DRF-CA-7-05
  Cenário: Resposta retorna à fila de origem
    Dado que a Guardline receba resposta via RF-PTL-005
    Quando processada
    Então o caso deve retornar à mesma fila que criou a pendência

  @DRF-CA-7-06
  Cenário: Four-eyes na reanálise
    Dado que um analista avalie a resposta
    Quando decidir
    Então four-eyes obrigatório deve ser aplicado conforme Step 6

  @DRF-CA-7-07
  Cenário: Lembrete em 7 dias
    Dado que uma pendência não tenha resposta em 7 dias
    Quando o cron de lembretes executar
    Então lembrete automático deve ser disparado à Travelex via webhook

  @DRF-CA-7-08
  Cenário: Lembrete urgente em 14 dias
    Dado que uma pendência não tenha resposta em 14 dias
    Quando o cron executar
    Então lembrete urgente deve ser disparado

  @DRF-CA-7-09
  Cenário: Expiração em 30 dias
    Dado que uma pendência permaneça sem resposta por 30 dias
    Quando o cron executar
    Então a pendência deve ser arquivada automaticamente com status "Pendência Expirada"

  @DRF-CA-7-10
  Cenário: SLA VIP preservado durante espera
    Dado que um caso VIP receba pendência
    Quando o SLA for recalculado
    Então deve contar apenas o tempo ativo em fila
    E não o tempo de espera pela resposta

  @DRF-CA-7-11
  Cenário: Status externo Pendenciado
    Dado que um caso esteja pendenciado
    Quando o status externo for consultado
    Então o valor retornado deve ser "Pendenciado"

  @DRF-CA-7-12
  Cenário: Log de ciclo completo
    Dado que uma pendência seja concluída
    Quando o log for gravado
    Então deve conter template, observações, analista, webhooks emitidos, respostas, reanálise e decisão final
    E deve ser retido por 10 anos
