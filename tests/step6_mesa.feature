# versao: 0.1
# data: 2026-04-17
# status: Proposto
# autoria: Guardline
# fonte: drf/06_step6_mesa.md

# language: pt
@step:6 @canal:todos
Funcionalidade: Step 6, Mesa de decisão
  Cobre os critérios de aceite do Step 6 do DRF.

  @DRF-CA-6-01
  Esquema do Cenário: Roteamento automático por tipo de hit
    Dado que um caso REVIEW chegue à mesa com hit tipo "<tipo>"
    Quando o tipo de hit for identificado
    Então o caso deve ser roteado automaticamente para a fila "<fila>"
    Exemplos:
      | tipo                     | fila         |
      | divergência documental   | N1 Cadastro  |
      | BC Protege hit           | N1 Cadastro  |
      | empresa SA               | N1 Cadastro  |
      | PEP                      | N1 Cadastro  |
      | sanções                  | N2 PLD       |
      | mídias negativas PLD     | N2 PLD       |
      | atividade sensível ABR   | N2 PLD       |
      | R6 DataRuder             | Fraude       |
      | biometria suspeita       | Fraude       |
      | fraude documental        | Fraude       |

  @DRF-CA-6-02
  Cenário: Hits múltiplos e filas simultâneas
    Dado que um caso dispare hits em múltiplas filas
    Quando o roteamento for processado
    Então o caso deve entrar em cada fila aplicável
    E a decisão final deve ser consolidada antes do retorno ao Step 5

  @DRF-CA-6-03
  Cenário: Four-eyes impedido para mesmo usuário
    Dado que um analista tente aprovar seu próprio parecer como four-eyes
    Quando a ação for processada
    Então o sistema deve recusar a operação em nível de banco
    E não apenas em UI

  @DRF-CA-6-04
  Cenário: Pendenciar encerra fila ativa
    Dado que um analista selecione Pendenciar
    Quando a pendência for confirmada
    Então o caso deve sair da fila ativa
    E deve gerar gatilho para o Step 7

  @DRF-CA-6-05
  Cenário: Kevin IA gerado automaticamente
    Dado que um caso chegue em N2 PLD
    Quando o analista abrir o caso
    Então a narrativa Kevin IA deve estar gerada e disponível para consulta

  @DRF-CA-6-06
  Cenário: Edição de narrativa com versão
    Dado que o analista edite a narrativa Kevin IA
    Quando salvar
    Então o log deve conter versão anterior, versão nova e identificação do analista

  @DRF-CA-6-07
  Cenário: Reclassificação com justificativa
    Dado que um analista reclassifique o score
    Quando submeter sem justificativa textual
    Então o sistema deve recusar a operação

  @DRF-CA-6-08
  Cenário: VIP com SLA 4 horas
    Dado que um caso VIP entre em qualquer fila
    Quando 4 horas transcorrerem sem decisão final
    Então alerta deve ser disparado ao supervisor da fila

  @DRF-CA-6-09
  Cenário: PEP em N1 sem BLOCK
    Dado que PEP seja identificado
    Quando o caso for roteado
    Então deve ir para N1 Cadastro
    E não deve haver BLOCK automático

  @DRF-CA-6-10
  Cenário: Status externo Em Análise
    Dado que um caso esteja em qualquer fila da mesa
    Quando o status externo for consultado
    Então o valor retornado deve ser "Em Análise"
    E não deve expor fila ou analista

  @DRF-CA-6-11
  Cenário: VDO VOSTRO por N2
    Dado que o caso seja VOSTRO e chegue à mesa
    Quando o VDO for definido
    Então deve ser feito por N2 PLD com limite majorado conforme porte
    E sem uso do SAGA/GDAE

  @DRF-CA-6-12
  Cenário: Log de decisão com trilha completa
    Dado que a mesa emita decisão final
    Quando o log for gravado
    Então deve conter fila, analista, four-eyes, ação, justificativa quando aplicável, versão Kevin IA quando aplicável, e timestamp
    E deve ser retido por 10 anos
