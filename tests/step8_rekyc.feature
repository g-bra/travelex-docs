# versao: 0.1
# data: 2026-04-17
# status: Proposto
# autoria: Guardline
# fonte: drf/08_step8_rekyc.md

# language: pt
@step:8 @canal:todos
Funcionalidade: Step 8, Re-KYC e Re-KYB
  Cobre os critérios de aceite do Step 8 do DRF.

  @DRF-CA-8-01
  Esquema do Cenário: Prazos por nível de risco
    Dado que um caso seja aprovado com nível de risco "<nivel>"
    Quando o prazo de renovação for atribuído
    Então deve ser "<prazo>" a partir da data de aprovação
    Exemplos:
      | nivel    | prazo   |
      | Baixo    | 3 anos  |
      | Médio    | 2 anos  |
      | Alto     | 1 ano   |
      | VOSTRO   | 1 ano   |

  @DRF-CA-8-02
  Cenário: Alerta 90 dias antes do vencimento (Baixo)
    Dado que um cliente de risco Baixo esteja 90 dias antes do vencimento
    Quando o cron de alertas executar
    Então webhook onboarding.rekyc_reminder deve ser disparado à Travelex

  @DRF-CA-8-03
  Cenário: Alerta 30 dias antes (Alto ou VOSTRO)
    Dado que um cliente de risco Alto ou VOSTRO esteja 30 dias antes do vencimento
    Quando o cron executar
    Então webhook deve ser disparado

  @DRF-CA-8-04
  Cenário: Renovação percorre pipeline completo
    Dado que o cliente inicie a renovação
    Quando avançar
    Então o caso deve percorrer Steps 2, 3, 4 e 5 com dados pré-preenchidos do SOCC

  @DRF-CA-8-05
  Cenário: Novo score recalculado
    Dado que a renovação conclua o Step 4
    Quando o motor processar
    Então um novo score deve ser emitido
    E pode alterar o nível de risco e o próximo prazo de renovação

  @DRF-CA-8-06
  Cenário: Biometria na renovação whitelabel
    Dado que a renovação ocorra no canal B2C ou via whitelabel no Parceiro
    Quando chegar ao Step 3
    Então biometria facial deve ser executada

  @DRF-CA-8-07
  Cenário: Vencimento sem bloqueio automático
    Dado que um cadastro vença sem renovação concluída
    Quando o sistema detectar
    Então marcador de vencimento deve ser registrado
    E webhook onboarding.rekyc_expired deve ser emitido
    E bloqueio de operação não deve ocorrer sem aprovação da Diretoria Travelex

  @DRF-CA-8-08
  Cenário: Bloqueio registrado com motivo canônico
    Dado que a Diretoria Travelex aprove o bloqueio
    Quando registrado
    Então o SOCC deve conter motivo "KYC_EXPIRADO" e timestamp
    E o cliente não deve conseguir operar câmbio

  @DRF-CA-8-09
  Cenário: Desbloqueio automático pós-renovação
    Dado que o cliente bloqueado por KYC_EXPIRADO complete nova renovação com aprovação
    Quando o Step 5 concluir
    Então o bloqueio deve ser removido automaticamente do SOCC

  @DRF-CA-8-10
  Cenário: Vencimento de documento individual
    Dado que um documento com validade própria vença
    Quando o cron detectar
    Então solicitação específica de troca deve ser emitida
    E não deve abrir ciclo completo de Re-KYC

  @DRF-CA-8-11
  Cenário: Histórico de alterações preservado
    Dado que qualquer alteração cadastral seja aprovada
    Quando persistida
    Então o histórico deve conter dados anteriores, dados novos e timestamp
    E nova versão do dossiê deve ser gerada com hash próprio
