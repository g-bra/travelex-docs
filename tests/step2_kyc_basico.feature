# versao: 0.1
# data: 2026-04-17
# status: Proposto
# autoria: Guardline
# fonte: drf/02_step2_kyc_basico.md

# language: pt
@step:2 @canal:todos
Funcionalidade: Step 2, KYC Básico e seis verificações bloqueantes
  Cobre os critérios de aceite do Step 2 do DRF.

  @DRF-CA-2-01
  Esquema do Cenário: Máscara dinâmica aplicada corretamente
    Dado que o usuário digite "<entrada>" no campo de documento
    Quando a quantidade de caracteres atingir o limite
    Então a máscara aplicada deve ser "<mascara>"
    Exemplos:
      | entrada          | mascara            |
      | 12345678901      | XXX.XXX.XXX-XX     |
      | 12345678901234   | XX.XXX.XXX/XXXX-XX |

  @DRF-CA-2-02
  Cenário: Botão de avanço desabilitado para dígito verificador inválido
    Dado que o usuário digite documento com dígito verificador inválido
    Quando tentar avançar
    Então o botão de verificação deve permanecer desabilitado
    E mensagem de erro inline deve ser exibida

  @DRF-CA-2-03
  Cenário: Seis verificações disparadas em paralelo
    Dado que o documento seja válido e confirmado pelo usuário
    Quando o sistema processar
    Então SOCC, óbito, Receita Federal, BadGuys, raiz CNPJ e BC Protege devem ser consultados em paralelo
    E a decisão deve aguardar a consolidação de todas ou o timeout global de 30 segundos

  @DRF-CA-2-04
  Cenário: Bloqueio por óbito com mensagem genérica
    Dado que a verificação de óbito confirme falecimento
    Quando os resultados forem consolidados
    Então o sistema deve exibir mensagem genérica
    E o motivo real não deve ser revelado ao usuário

  @DRF-CA-2-05
  Esquema do Cenário: Bloqueio por situação Receita Federal impeditiva (CPF)
    Dado que o status Receita Federal do CPF seja "<status>"
    Quando os resultados forem consolidados
    Então o sistema deve exibir mensagem genérica
    E a jornada deve ser encerrada
    Exemplos:
      | status     |
      | Falecido   |
      | Suspenso   |
      | Cancelado  |
      | Nulo       |

  @DRF-CA-2-06
  Esquema do Cenário: Escalação de CPF em situação escalável
    Dado que a situação do CPF seja "<situacao>"
    Quando os resultados forem consolidados
    Então o status canônico exibido deve ser "Em Análise"
    E o caso deve ser derivado para a fila N1 Cadastro
    Exemplos:
      | situacao                    |
      | Pendente de Regularização   |
      | Menor de 18 anos            |

  @DRF-CA-2-07
  Esquema do Cenário: Bloqueio por situação Receita Federal impeditiva (CNPJ)
    Dado que o status Receita Federal do CNPJ seja "<status>"
    Quando os resultados forem consolidados
    Então o sistema deve exibir mensagem genérica
    E a jornada deve ser encerrada
    Exemplos:
      | status    |
      | Inapto    |
      | Suspenso  |
      | Baixado   |
      | Nulo      |

  @DRF-CA-2-08
  Cenário: Bloqueio por divergência com Receita Federal
    Dado que o nome ou razão social declarado divirja do retornado pela Receita Federal
    Quando os resultados forem consolidados
    Então o sistema deve bloquear a jornada com mensagem genérica
    E os campos divergentes devem ser registrados em log

  @DRF-CA-2-09
  Cenário: Bloqueio por BadGuys ativo
    Dado que o documento esteja em BadGuys SOCC com status Ativo
    Quando os resultados forem consolidados
    Então o sistema deve bloquear a jornada

  @DRF-CA-2-10
  Cenário: Bloqueio por BC Protege+ com orientação ao Sisbacen
    Dado que o BC Protege+ retorne restrição de abertura de conta
    Quando os resultados forem consolidados
    Então o sistema deve exibir mensagem genérica acompanhada de orientação específica ao Sisbacen

  @DRF-CA-2-11
  Esquema do Cenário: Bloqueio por SOCC Bloqueado ou Encerrado com derivação
    Dado que o SOCC retorne status "<status>"
    Quando os resultados forem consolidados
    Então o sistema deve exibir mensagem genérica
    E o caso deve ser derivado para a fila N1 Cadastro
    Exemplos:
      | status     |
      | Bloqueado  |
      | Encerrado  |

  @DRF-CA-2-12
  Cenário: Impedimento por SOCC Em Análise
    Dado que o SOCC retorne status Em Análise
    Quando os resultados forem consolidados
    Então o sistema deve impedir abertura de novo caso
    E deve exibir mensagem específica orientando contato com canal apropriado

  @DRF-CA-2-13
  Cenário: Cadastro novo quando SOCC não encontra
    Dado que todas as verificações passem e o SOCC não encontre o documento
    Quando os resultados forem consolidados
    Então o tipo_cadastro deve ser CADASTRO_NOVO
    E o caso deve prosseguir para o Step 3 sem pré-preenchimento

  @DRF-CA-2-14
  Cenário: Atualização obrigatória quando SOCC Ativo maior que 12 meses
    Dado que as verificações passem e o SOCC retorne Ativo com última atualização há mais de 12 meses
    Quando os resultados forem consolidados
    Então o tipo_cadastro deve ser ATUALIZACAO_OBRIGATORIA
    E os dados do SOCC devem estar pré-preenchidos

  @DRF-CA-2-15
  Cenário: Atualização padrão quando SOCC Ativo menor ou igual a 12 meses
    Dado que as verificações passem e o SOCC retorne Ativo com última atualização há 12 meses ou menos
    Quando os resultados forem consolidados
    Então o tipo_cadastro deve ser ATUALIZACAO

  @DRF-CA-2-16
  Cenário: Retomada quando SOCC Parcial
    Dado que as verificações passem e o SOCC retorne status Parcial
    Quando os resultados forem consolidados
    Então o tipo_cadastro deve ser RETOMADA
    E os dados já salvos devem ser carregados

  @DRF-CA-2-17
  Cenário: Jornada simplificada para filial com matriz existente
    Dado que o CNPJ seja de filial cuja raiz corresponda a matriz no SOCC
    Quando os resultados forem consolidados
    Então o tipo_cadastro deve ser JORNADA_SIMPLIFICADA
    E o rito deve ser cadastro novo completo sem herança automática da matriz

  @DRF-CA-2-18
  Cenário: Fallback em integração não-bloqueante
    Dado que uma integração entre SOCC, óbito, Receita Federal, BadGuys ou raiz CNPJ falhe após retries
    Quando os resultados forem consolidados
    Então o sistema deve prosseguir com flag correspondente
    E o caso deve ser roteado para REVIEW no Step 4

  @DRF-CA-2-19
  Cenário: Indisponibilidade bloqueante de BC Protege+
    Dado que o BC Protege+ esteja indisponível após retries
    Quando a falha for identificada
    Então o sistema deve exibir mensagem de erro
    E não deve permitir avanço
