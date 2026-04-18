# versao: 0.1
# data: 2026-04-17
# status: Proposto
# autoria: Guardline
# fonte: drf/01_step1_entrada.md

# language: pt
@step:1 @canal:todos
Funcionalidade: Step 1, Entrada no fluxo de onboarding
  Cobre os critérios de aceite do Step 1 do DRF.
  Cada cenário é ancorado ao ID do critério de aceite correspondente.

  @DRF-CA-1-01
  Cenário: Sessão expira após 24 horas
    Dado que um caso de onboarding seja aberto
    Quando transcorrerem 24 horas a partir da abertura
    Então a sessão deve expirar
    E o caso deve ser marcado para retomada no próximo acesso

  @DRF-CA-1-02
  Cenário: Sessão expira por inatividade de 15 minutos
    Dado que um usuário esteja em sessão ativa
    Quando transcorrerem 15 minutos sem interação com qualquer campo
    Então a sessão deve expirar
    E os dados preenchidos até o último auto-save devem ser preservados

  @DRF-CA-1-03
  Esquema do Cenário: Associação automática ao canal de origem
    Dado que um caso seja criado a partir do canal "<canal>"
    Quando o sistema persistir o caso
    Então o canal de origem gravado deve ser "<codigo>"
    E o campo não deve ser editável pelo usuário
    Exemplos:
      | canal          | codigo |
      | B2C            | B2C    |
      | Comercial      | COM    |
      | Parceiro       | PAR    |

  @DRF-CA-1-04
  Cenário: Identificação ponta a ponta com execution_id
    Dado que um caso seja criado
    Quando o sistema responder à criação do caso
    Então um execution_id único deve ser retornado
    E esse execution_id deve ser usado em todas as chamadas subsequentes do mesmo caso

  @DRF-CA-1-05
  Esquema do Cenário: Impedimento de novo caso em documento bloqueado
    Dado que o documento informado conste no SOCC com status "<status>"
    Quando o usuário tentar abrir novo caso
    Então o sistema deve exibir mensagem genérica de bloqueio
    E nenhum caso novo deve ser criado
    Exemplos:
      | status      |
      | Bloqueado   |
      | Encerrado   |
      | Em análise  |

  @PAR-CA-1-01 @canal:parceiro
  Cenário: Painel do parceiro exibe três últimos cadastros
    Dado que o parceiro faça login no Portal
    Quando o painel for carregado
    Então os três últimos cadastros com o mesmo CNPJ do parceiro devem ser exibidos
    E cada cadastro deve mostrar nome do cliente, data e status canônico

  @PAR-CA-1-02 @canal:parceiro
  Cenário: Seleção de modo whitelabel gera link com validade
    Dado que o parceiro tenha selecionado Novo Cadastro
    Quando optar pelo modo link whitelabel e informar e-mail do cliente
    Então um link deve ser gerado com validade de 72 horas
    E o caso deve aparecer no painel com status "Aguardando cliente"

  @PAR-CA-1-03 @canal:parceiro
  Cenário: Seleção de modo iframe direto abre sessão
    Dado que o parceiro tenha selecionado Novo Cadastro
    Quando optar pelo modo iframe direto
    Então o iframe deve abrir com contexto partnerId, partnerName, actionType NEW e sessionToken
    E a sessão deve ser de 24 horas com auto-save ativo

  @PAR-CA-1-04 @canal:parceiro
  Cenário: Atualização cadastral com dados pré-preenchidos
    Dado que o parceiro busque cliente existente por CPF, CNPJ ou nome
    Quando selecionar o cliente nos resultados
    Então o iframe deve abrir em modo UPDATE
    E os dados existentes do SOCC devem estar pré-preenchidos

  @PAR-CA-1-05 @canal:parceiro
  Cenário: Segregação por carteira na busca
    Dado que o parceiro busque cliente por nome ou documento
    Quando os resultados forem apresentados
    Então a lista deve conter apenas clientes cujo cadastro no SOCC esteja vinculado ao CNPJ do parceiro autenticado

  @B2C-CA-1-01 @canal:b2c
  Cenário: Tipificação prévia no site Travelex
    Dado que o cliente acesse o site Travelex
    Quando concluir a tipificação (PF Residente, PJ Nacional, PF Não Residente ou PJ Estrangeira)
    Então o iframe deve ser aberto já no fluxo correspondente ao tipo informado

  @B2C-CA-1-02 @canal:b2c
  Cenário: Biometria obrigatória em B2C
    Dado que o cliente inicie o fluxo B2C
    Quando chegar ao momento previsto no Step 3
    Então a biometria facial deve ser obrigatória para prosseguir

  @B2C-CA-1-03 @canal:b2c
  Cenário: Retomada de carrinho abandonado
    Dado que o cliente abandone o cadastro antes da submissão
    Quando o intervalo configurado for excedido
    Então a Travelex deve disparar comunicação de retomada por e-mail ou WhatsApp

  @COM-CA-1-01 @canal:comercial
  Cenário: Fila ativa do comercial
    Dado que o comercial faça login na CMP
    Quando a fila ativa for carregada
    Então a lista deve conter apenas casos de parceiros do portfólio do comercial
    E deve indicar cadastros em andamento, pendências e alertas de Re-KYC
