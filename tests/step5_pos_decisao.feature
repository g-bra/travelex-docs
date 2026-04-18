# versao: 0.1
# data: 2026-04-17
# status: Proposto
# autoria: Guardline
# fonte: drf/05_step5_pos_decisao.md

# language: pt
@step:5 @canal:todos
Funcionalidade: Step 5, Pós-decisão
  Cobre os critérios de aceite do Step 5 do DRF.

  @DRF-CA-5-01
  Cenário: VDO obrigatório antes da ativação
    Dado que um caso chegue ao Step 5 com veredito ALLOW
    Quando a ativação for solicitada
    Então o VDO deve ter sido concluído antes
    E a ativação não deve prosseguir sem VDO

  @DRF-CA-5-02
  Cenário: VDO VOSTRO por N2 PLD
    Dado que o caso seja de segmento VOSTRO
    Quando o VDO for executado
    Então deve ser executado por N2 PLD com limite majorado conforme porte
    E o risco deve ser ALTO automático

  @DRF-CA-5-03
  Cenário: Correntista em Matera via 1766
    Dado que o tipo de conta seja Correntista
    Quando a abertura for disparada
    Então a chamada deve ser para OPERTVX-1766 com payload conforme especificação

  @DRF-CA-5-04
  Cenário: Não correntista em TEDCIP
    Dado que o tipo de conta seja Não Correntista
    Quando a abertura for disparada
    Então flag específica deve ser gravada no SOCC
    E OPERTVX-1769 deve ser acionado para criar conta TEDCIP

  @DRF-CA-5-05
  Cenário: Webhook approved para ALLOW
    Dado que um caso ALLOW seja concluído
    Quando o processamento terminar
    Então webhook onboarding.approved deve ser emitido
    E o payload deve incluir URL do dossiê PDF

  @DRF-CA-5-06
  Cenário: Webhook rejected sem motivo
    Dado que um caso BLOCK seja concluído
    Quando o webhook for emitido
    Então o status deve ser NOT_AUTHORIZED
    E o payload não deve conter motivo real do bloqueio

  @DRF-CA-5-07
  Cenário: Dossiê gerado automaticamente
    Dado que o Step 5 conclua com ALLOW ou BLOCK
    Quando o processamento terminar
    Então dossiê PDF deve ser gerado automaticamente
    E deve ter hash SHA-256 e ser retido por 10 anos

  @DRF-CA-5-08
  Cenário: Orquestração interna Travelex
    Dado que a Travelex receba webhook onboarding.approved
    Quando processar
    Então deve orquestrar internamente a cadeia subsequente (SOCC, Matera ou TEDCIP ou NAT, IB, canais)
    E a Guardline não deve invocar os endpoints individualmente

  @DRF-CA-5-09
  Cenário: Fallback SOCC Registro com flag
    Dado que SOCC Registro falhe após 3 retries
    Quando o fallback for aplicado
    Então o caso deve prosseguir com flag específica no dossiê
    E deve aparecer na CMP para reprocessamento manual

  @DRF-CA-5-10
  Cenário: IB PF via 1771
    Dado que o cliente seja PF correntista aprovado
    Quando a liberação de IB for disparada
    Então a chamada deve ser para OPERTVX-1771

  @DRF-CA-5-11
  Cenário: IB PJ via 1772
    Dado que o cliente seja PJ correntista aprovado
    Quando a liberação de IB for disparada
    Então a chamada deve ser para OPERTVX-1772

  @DRF-CA-5-12
  Cenário: Primeiro acesso com alteração de senha
    Dado que o cliente acesse o IB pela primeira vez
    Quando informar a senha temporária
    Então o sistema deve exigir alteração de senha antes de liberar operações

  @DRF-CA-5-13
  Cenário: Entrada automática em ciclo de Re-KYC
    Dado que um caso ALLOW seja concluído
    Quando o dossiê for gerado
    Então o ciclo de Re-KYC deve ser iniciado automaticamente com prazo conforme nível de risco
