# versao: 0.1
# data: 2026-04-17
# status: Proposto
# autoria: Guardline
# fonte: drf/09_encerramento.md

# language: pt
@step:9 @canal:todos
Funcionalidade: Step 9, Encerramento de relacionamento
  Cobre os critérios de aceite do Step 9 do DRF.

  @DRF-CA-9-01
  Esquema do Cenário: Três cenários distintos
    Dado que um encerramento seja solicitado com cenário "<cenario>"
    Quando o caso for criado
    Então deve ser classificado como "<cenario>"
    Exemplos:
      | cenario                  |
      | Voluntário               |
      | Compulsório              |
      | Desinteresse Comercial   |

  @DRF-CA-9-02
  Cenário: Encerramento voluntário via canal de atendimento
    Dado que o cliente solicite encerramento voluntário
    Quando o pedido for registrado na CMP
    Então deve ter vindo de canal de atendimento Travelex (telefone, e-mail, Portal do Parceiro ou CMP)

  @DRF-CA-9-03
  Cenário: Encerramento compulsório com evidência
    Dado que o analista inicie encerramento compulsório
    Quando submeter
    Então evidência documentada deve estar anexada ou referenciada

  @DRF-CA-9-04
  Cenário: Encerramento por desinteresse com justificativa
    Dado que um comercial ou parceiro inicie encerramento por desinteresse
    Quando submeter
    Então justificativa textual obrigatória deve estar preenchida

  @DRF-CA-9-05
  Cenário: N1 Cadastro valida operações
    Dado que o encerramento chegue à fila N1
    Quando o analista avaliar
    Então deve verificar operações pendentes, saldos em aberto e contratos vigentes antes de aprovar

  @DRF-CA-9-06
  Cenário: N2 PLD valida obrigações
    Dado que o encerramento chegue à fila N2 PLD
    Quando o analista avaliar
    Então deve verificar obrigações regulatórias e investigações em andamento antes de aprovar

  @DRF-CA-9-07
  Cenário: Suspensão por pendência
    Dado que N1 ou N2 identifiquem pendência
    Quando a encontrarem
    Então o encerramento deve ser suspenso
    E o solicitante deve ser notificado sem revelar motivo real quando o cenário for compulsório

  @DRF-CA-9-08
  Cenário: Cancelamento via endpoint único
    Dado que N1 e N2 aprovem o encerramento
    Quando a Guardline acionar a Travelex
    Então a chamada deve ser feita via OPERTVX-ENC-01
    E SOCC, Matera e Change devem ser cancelados em chamada atômica

  @DRF-CA-9-09
  Esquema do Cenário: SOCC Encerrado com motivo
    Dado que o cancelamento seja executado para cenário "<cenario>"
    Quando o SOCC for atualizado
    Então o status deve ser "Encerrado"
    E o motivo deve ser "<cenario>"
    Exemplos:
      | cenario                  |
      | Voluntário               |
      | Compulsório              |
      | Desinteresse Comercial   |

  @DRF-CA-9-10
  Cenário: Mensagem genérica em encerramento compulsório
    Dado que o encerramento seja compulsório
    Quando a comunicação for enviada ao cliente
    Então deve conter texto genérico sem revelar motivo real

  @DRF-CA-9-11
  Cenário: Dossiê gerado
    Dado que o encerramento seja efetivado
    Quando concluído
    Então dossiê PDF deve ser gerado com cenário, motivo, evidências, aprovações N1 e N2, timeline e hash SHA-256

  @DRF-CA-9-12
  Cenário: Retenção 10 anos
    Dado que um encerramento seja efetivado
    Quando o sistema registrar
    Então os dados devem ser preservados por no mínimo 10 anos

  @DRF-CA-9-13
  Cenário: Reativação como novo onboarding
    Dado que um cliente encerrado deseje reativar
    Quando solicitar
    Então deve iniciar novo onboarding completo a partir do Step 2
    E o histórico anterior permanece acessível apenas para auditoria

  @DRF-CA-9-14
  Cenário: Segregação de visibilidade preservada
    Dado que um encerramento ocorra em carteira específica
    Quando outros comerciais ou parceiros acessarem a CMP
    Então não devem ver esse encerramento
