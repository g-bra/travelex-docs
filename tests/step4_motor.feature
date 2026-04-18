# versao: 0.1
# data: 2026-04-17
# status: Proposto
# autoria: Guardline
# fonte: drf/04_step4_motor.md

# language: pt
@step:4 @canal:todos
Funcionalidade: Step 4, Motor de decisão FPP
  Cobre os critérios de aceite do Step 4 do DRF.

  @DRF-CA-4-01
  Cenário: Três stages executados em ordem
    Dado que um caso seja submetido pelo Step 3
    Quando o motor processar
    Então os três stages Blocking, Cadastro e PLD, Fraude devem ser executados nessa ordem
    E Stage 2 ou 3 não deve iniciar se Stage 1 encerrar o caso

  @DRF-CA-4-02
  Cenário: R6 gera BLOCK com score 1000
    Dado que o DataRuder retorne R6 confirmado
    Quando o Stage 1 processar
    Então o score final deve ser 1000
    E o caso deve ser roteado para a fila Fraude no Step 6

  @DRF-CA-4-03
  Cenário: Sanções escalam a N2 PLD sem BLOCK
    Dado que um bureau retorne hit em lista de sanções internacionais
    Quando o motor consolidar
    Então o caso deve ser roteado para N2 PLD
    E não deve haver BLOCK automático mesmo com score inferior a 600

  @DRF-CA-4-04
  Esquema do Cenário: Thresholds padrão aplicados
    Dado que GoodGuys não retorne positivo e o score calculado seja "<score>"
    Quando o motor consolidar
    Então o veredito deve ser "<veredito>"
    Exemplos:
      | score | veredito |
      | 0     | ALLOW    |
      | 299   | ALLOW    |
      | 300   | REVIEW   |
      | 599   | REVIEW   |
      | 600   | BLOCK    |
      | 1000  | BLOCK    |

  @DRF-CA-4-05
  Esquema do Cenário: GoodGuys positivo ativa thresholds permissivos
    Dado que GoodGuys SOCC retorne positivo e o parâmetro de workflow permissivo esteja ligado e o score seja "<score>"
    Quando o motor consolidar
    Então o veredito deve ser "<veredito>"
    Exemplos:
      | score | veredito |
      | 0     | ALLOW    |
      | 399   | ALLOW    |
      | 400   | REVIEW   |
      | 699   | REVIEW   |
      | 700   | BLOCK    |

  @DRF-CA-4-06
  Cenário: Lista de Bloqueio prevalece sobre score
    Dado que o caso esteja em Lista de Bloqueio
    Quando o motor consolidar
    Então o veredito deve ser BLOCK independentemente do score calculado

  @DRF-CA-4-07
  Cenário: Lista de Permissão aprova independente de score
    Dado que o caso esteja em Lista de Permissão e não em Lista de Bloqueio
    Quando o motor consolidar
    Então o veredito deve ser ALLOW independentemente do score calculado

  @DRF-CA-4-08
  Cenário: Lista de Revisão sobrescreve ALLOW
    Dado que o caso esteja em Lista de Revisão e o score seja inferior a 300
    Quando o motor consolidar
    Então o veredito deve ser REVIEW

  @DRF-CA-4-09
  Cenário: PEP escala N1 Cadastro sem BLOCK
    Dado que PEP seja identificado no Stage 2
    Quando o motor consolidar
    Então o caso deve ser escalado para N1 Cadastro no Step 6
    E não deve haver BLOCK automático

  @DRF-CA-4-10
  Cenário: VIP com SLA 4 horas
    Dado que o cliente seja classificado como VIP
    Quando o caso for roteado ao Step 6
    Então o SLA da fila de destino deve ser de 4 horas

  @DRF-CA-4-11
  Cenário: Atividade proibida bloqueia no Stage 1
    Dado que a atividade declarada esteja classificada como proibida pela ABR
    Quando o Stage 1 processar
    Então o veredito deve ser BLOCK
    E o motivo deve ser registrado no dossiê interno

  @DRF-CA-4-12
  Cenário: Segmento VOSTRO recebe risco ALTO automático
    Dado que o cliente esteja em segmento VOSTRO
    Quando o Stage 2 processar
    Então a classificação de risco deve ser ALTO automática
    E o caso deve ser roteado para N2 PLD no Step 6

  @DRF-CA-4-13
  Cenário: Fallback Bigdata para PH3A
    Dado que Bigdata Corp falhe ou exceda o timeout
    Quando a consulta for processada
    Então PH3A deve assumir a consulta
    E se ambos falharem o caso deve ser roteado para REVIEW em N1 Cadastro

  @DRF-CA-4-14
  Cenário: Log de decisão imutável
    Dado que o motor conclua o cálculo
    Quando o veredito for emitido
    Então o log deve conter score por fator, peso, nível, versão de configuração, execution_id, trace_id, request_id e timestamp
    E deve ser gravado em repositório imutável com retenção de 10 anos

  @DRF-CA-4-15
  Cenário: Reclassificação com log em cascata
    Dado que um analista reclassifique o score no Step 6
    Quando confirmar a reclassificação
    Então o log deve conter score anterior, novo score, justificativa textual, analista e timestamp
    E o dossiê do caso deve refletir a alteração

  @DRF-CA-4-16
  Cenário: Sócios e UBOs passam por bureaux individualmente
    Dado que o caso PJ tenha múltiplos representantes e UBOs PF
    Quando o motor processar
    Então cada representante e UBO deve passar individualmente pelos bureaux externos
    E os resultados devem ser agregados ao score do caso
