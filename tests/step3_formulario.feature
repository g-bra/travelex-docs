# versao: 0.1
# data: 2026-04-17
# status: Proposto
# autoria: Guardline
# fonte: drf/03_step3_formulario.md

# language: pt
@step:3 @canal:todos
Funcionalidade: Step 3, Formulário de coleta
  Cobre os critérios de aceite do Step 3 do DRF (13 domínios de coleta).

  @DRF-CA-3-01
  Cenário: Auto-save e retomada
    Dado que o usuário preencha campos e a sessão expire por inatividade
    Quando retornar na próxima sessão
    Então o formulário deve abrir em tipo_cadastro RETOMADA
    E os dados preservados devem estar posicionados no último campo salvo

  @DRF-CA-3-02
  Cenário: Campos SERPRO como somente-leitura
    Dado que dados do SERPRO estejam disponíveis para o documento
    Quando a seção correspondente for exibida
    Então os campos auto-preenchidos devem ser somente-leitura
    E devem exibir indicador visual de origem automática

  @DRF-CA-3-03
  Cenário: Fallback SERPRO torna campo editável
    Dado que a consulta SERPRO falhe para um campo
    Quando a seção for exibida
    Então o campo deve se tornar editável
    E deve exibir indicador de alerta para preenchimento manual

  @DRF-CA-3-04
  Cenário: Relacionamento Permanente exige KYC e Termo
    Dado que o cliente selecione relacionamento Permanente
    Quando avançar para a seção de documentos
    Então Formulário KYC e Termo de Abertura de Conta devem ser exibidos como obrigatórios

  @DRF-CA-3-05
  Cenário: Idade mínima para PF padrão
    Dado que o cliente seja PF com menos de 18 anos
    Quando o sistema calcular a idade a partir da data de nascimento
    Então o fluxo kyc_minor deve ser acionado
    E a escalação à fila N1 Cadastro deve ocorrer

  @DRF-CA-3-06
  Esquema do Cenário: FATCA/CRS por OR de gatilhos
    Dado que o cliente possua característica "<gatilho>"
    Quando chegar à seção de formulários regulatórios
    Então o Formulário FATCA/CRS deve ser obrigatório
    Exemplos:
      | gatilho                                   |
      | Nacionalidade estrangeira                 |
      | Autodeclaração de obrigação fiscal exterior |

  @DRF-CA-3-07
  Cenário: Sem limite de representantes legais
    Dado que o usuário adicione representantes legais
    Quando a lista for validada
    Então o sistema deve aceitar número ilimitado de entradas
    E deve haver ao menos um representante

  @DRF-CA-3-08
  Cenário: Soma de participações maior que 100 porcento
    Dado que o usuário tente adicionar representante que faria a soma exceder 100 porcento
    Quando tentar confirmar
    Então o sistema deve impedir a inclusão
    E deve exibir mensagem inline

  @DRF-CA-3-09
  Cenário: UBO com resolução automática
    Dado que a cadeia societária possa ser resolvida por QSA combinado com OCR IA
    Quando a seção UBO for processada
    Então o UBO deve ser identificado automaticamente sem solicitar documentos adicionais

  @DRF-CA-3-10
  Cenário: UBO com sócio PJ não-resolvido
    Dado que a cadeia contenha sócio PJ que não pode ser resolvido automaticamente
    Quando a seção UBO for processada
    Então o sistema deve criar pendência de upload de documentos societários do sócio PJ

  @DRF-CA-3-11
  Cenário: Auto-complete de CEP
    Dado que o usuário preencha CEP válido
    Quando o CEP for consultado
    Então logradouro, bairro, cidade e UF devem ser auto-preenchidos em campos somente-leitura

  @DRF-CA-3-12
  Cenário: CEP não encontrado
    Dado que o CEP preenchido não seja encontrado
    Quando a resposta for processada
    Então os campos de endereço devem se tornar editáveis
    E devem exibir indicador de alerta

  @DRF-CA-3-13
  Cenário: Endereço estrangeiro obrigatório
    Dado que o cliente seja PF com nacionalidade estrangeira
    Quando avançar para a seção de endereço
    Então os campos de endereço no país de origem devem ser exibidos como obrigatórios

  @DRF-CA-3-14
  Esquema do Cenário: Upload de documento acima do limite ou com formato inválido
    Dado que o usuário tente anexar arquivo com "<caracteristica>"
    Quando o upload for processado
    Então o sistema deve rejeitar o arquivo com mensagem de erro apropriada
    Exemplos:
      | caracteristica                |
      | tamanho superior a 8 MB       |
      | formato diferente de PDF/JPG/PNG |

  @DRF-CA-3-15
  Cenário: Divergência OCR sem bloquear
    Dado que o OCR extraia dados que divergem dos declarados no formulário
    Quando o documento for processado
    Então o sistema deve gerar flag interna para análise na mesa
    E não deve bloquear o usuário

  @DRF-CA-3-16
  Cenário: Firmas e poderes Ltda automático
    Dado que a empresa seja Ltda e o Contrato Social passe por OCR IA
    Quando o cross-check com QSA for executado
    Então a matriz de firmas e poderes deve ser aprovada ou reprovada automaticamente

  @DRF-CA-3-17
  Cenário: Firmas e poderes SA manual
    Dado que a empresa seja SA
    Quando o cross-check com QSA for concluído
    Então a matriz de firmas e poderes deve ser enviada à fila N1 Cadastro para validação humana
