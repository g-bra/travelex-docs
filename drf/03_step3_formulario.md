# DRF 3. Step 3, Formulário

Projeto de Onboarding Travelex Bank sobre plataforma Guardline.

Terceiro step do pipeline. Trata da coleta completa dos dados do cliente, estrutura societária, endereço, dados operacionais, upload de documentos e formulários regulatórios. É o step de maior volume funcional do fluxo. Pré-preenche campos disponíveis via SERPRO e SOCC e prepara o caso para a análise do motor no Step 4.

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
0.1|2026-04-17|Guardline|Versão inicial. 42 regras universais organizadas em 13 domínios de coleta, 6 regras canal-específicas e 17 critérios de aceite.

## Resumo do step

A partir do `tipo_cadastro` determinado no Step 2, o usuário ou parceiro preenche dados pessoais ou empresariais, representantes legais e UBO, endereço, dados operacionais, documentos e formulários regulatórios. Campos de SERPRO e SOCC vêm pré-preenchidos e são somente-leitura. Documentos passam por OCR e documentoscopia da Guardline. Divergências entre dados declarados e dados extraídos geram flags internas, sem bloquear a progressão. Concluída a revisão final, o usuário assina digitalmente e submete, disparando o Step 4.

## Objetivos

- Coletar e validar todos os dados cadastrais exigidos pelo perfil de cliente e pelo segmento.
- Resolver a cadeia societária até identificação da pessoa física beneficiária final.
- Obter todos os documentos comprobatórios, com tipificação e extração automática via OCR.
- Coletar formulários regulatórios aplicáveis (FATCA/CRS, KYC, GGIR) conforme perfil e relacionamento.
- Preparar o dossiê completo para alimentar o motor no Step 4.

## Pré-requisitos

- Step 2 concluído com `tipo_cadastro` determinado e dados pré-preenchidos do SOCC carregados na sessão.
- Canal de origem e perfil do cliente identificados.
- Integrações SERPRO, OPERTVX-1763 (CEP), OPERTVX-1764 (upload) disponíveis; OCR standard e OCR IA operacionais (Guardline).

## Domínios de coleta

Este step engloba treze domínios de dados. A ordem listada reflete dependência lógica, não necessariamente a ordem de navegação na interface, que é tratada por canal em `canais/<canal>/` e no projeto de design.

1. Tipo de cadastro e relacionamento.
2. Dados pessoais (PF).
3. Dados empresariais (PJ).
4. Representantes legais (PJ).
5. UBO, beneficiário final (PJ).
6. Endereço e contato.
7. Dados operacionais.
8. Upload de documentos.
9. Firmas e poderes (PJ).
10. Formulários regulatórios.
11. Biometria comportamental contínua.
12. Biometria facial (quando aplicável por canal).
13. Revisão e submissão.

## Regras universais

### Sessão e preservação

#### DRF-RN-3-01 Auto-save contínuo

- Aplicabilidade: Todos.
- Enunciado: o sistema DEVE executar auto-save após cada campo válido submetido. Dados preservados sobrevivem ao timeout de 15 minutos (DRF-RN-1-02) e à expiração da sessão de 24 horas (DRF-RN-1-01), formando a base da retomada `tipo_cadastro = RETOMADA`.

#### DRF-RN-3-02 Preservação de `tipo_cadastro`

- Aplicabilidade: Todos.
- Enunciado: o `tipo_cadastro` recebido do Step 2 DEVE ser preservado, sem ser editável pelo usuário. Ajustes condicionais do formulário (pré-preenchimento obrigatório, revisão compulsória, aproveitamento de dados da matriz em filial) decorrem desse valor conforme DRF-RN-2-22 a DRF-RN-2-27.

### Pré-preenchimento

#### DRF-RN-3-03 Campos de SERPRO e SOCC são somente-leitura

- Aplicabilidade: Todos.
- Enunciado: campos preenchidos automaticamente via SERPRO (nome, razão social, CNAE principal, nome solteiro da mãe, dados do QSA) ou SOCC (dados históricos) DEVEM ser exibidos como somente-leitura, com indicador visual de origem automática.

#### DRF-RN-3-04 Fallback de pré-preenchimento

- Aplicabilidade: Todos.
- Enunciado: quando SERPRO ou SOCC falha em retornar campo esperado, o campo DEVE se tornar editável com indicador de alerta. Preenchimento manual é obrigatório; divergências serão verificadas no Step 4.

### Tipo de cadastro e relacionamento

#### DRF-RN-3-05 Relacionamento Eventual ou Permanente

- Aplicabilidade: Todos.
- Enunciado: o cliente DEVE classificar a relação com a Travelex como Eventual ou Permanente. Relacionamento Permanente exige documentos complementares obrigatórios: Formulário KYC e Termo de Abertura de Conta.

#### DRF-RN-3-06 Tipo de Cliente para PJ

- Aplicabilidade: Todos (somente CNPJ).
- Enunciado: o cliente PJ DEVE selecionar Tipo de Cliente dentre os segmentos canônicos listados em `00_apresentacao.md` §Segmentos PJ. Segmentos VOSTRO ativam, no Step 4, risco ALTO automático e direcionamento para N2 PLD; os demais passam pelo cálculo completo do motor.

### Dados pessoais (PF)

#### DRF-RN-3-07 Dados de identificação via SERPRO

- Aplicabilidade: Todos.
- Enunciado: nome completo, nome solteiro da mãe e dados básicos de identificação DEVEM ser preenchidos automaticamente via SERPRO a partir do CPF.

#### DRF-RN-3-08 Idade mínima de 18 anos

- Aplicabilidade: Todos.
- Enunciado: para perfil PF padrão, a idade do titular DEVE ser igual ou superior a 18 anos completos. Menores são tratados pelo fluxo `kyc_minor`, cuja escalação ocorre no Step 2 conforme DRF-RN-2-12; a inclusão deste fluxo no MVP permanece sob validação, ver `registros/incertezas.md` J-21.

#### DRF-RN-3-09 Nacionalidade estrangeira ativa campos adicionais

- Aplicabilidade: Todos.
- Enunciado: nacionalidade diferente de brasileira DEVE ativar coleta de Passaporte, FATCA/CRS e (se aplicável) residência fiscal e endereço no país de origem.

#### DRF-RN-3-10 Autodeclaração de obrigação fiscal no exterior

- Aplicabilidade: Todos.
- Enunciado: todo cliente PF DEVE responder ao campo obrigatório "obrigação fiscal em outro país além do Brasil" (Sim ou Não). Resposta afirmativa ativa obrigação de FATCA/CRS, independentemente da nacionalidade. Relação OR entre esta autodeclaração e a nacionalidade estrangeira está sob confirmação, ver `canais/parceiro/03_gaps_a_validar.md` GAP-010.

#### DRF-RN-3-11 Patrimônio elevado

- Aplicabilidade: Todos.
- Enunciado: patrimônio declarado acima de R$5.000.000 DEVE ativar flag "patrimônio elevado" para monitoramento no motor. A relação entre patrimônio elevado e classificação VIP, e se o flag isolado dispara tratamento diferenciado, está pendente de decisão, ver `canais/parceiro/03_gaps_a_validar.md` GAP-009.

#### DRF-RN-3-12 Profissão via CBO

- Aplicabilidade: Todos.
- Enunciado: profissão DEVE ser selecionada a partir da Classificação Brasileira de Ocupações (CBO) com autocomplete. Código CBO alimenta fator de risco profissional do motor, conforme DRNF Seção 10.

### Dados empresariais (PJ)

#### DRF-RN-3-13 Dados empresariais via SERPRO

- Aplicabilidade: Todos (somente CNPJ).
- Enunciado: razão social, CNAE principal e dados cadastrais básicos DEVEM ser pré-preenchidos via SERPRO a partir do CNPJ, somente-leitura.

#### DRF-RN-3-14 Empresas recém-constituídas

- Aplicabilidade: Todos.
- Enunciado: empresa com menos de 6 meses desde a data de constituição DEVE gerar flag automática de risco, visível apenas internamente, sem bloqueio.

#### DRF-RN-3-15 Consistência entre regime tributário e porte

- Aplicabilidade: Todos.
- Enunciado: regime tributário MEI exige porte MEI; incompatibilidade DEVE bloquear o avanço até correção. Capital social incompatível com porte declarado (ex: capital acima de R$10 milhões com porte ME) DEVE gerar alerta interno.

#### DRF-RN-3-16 Natureza jurídica Sociedade Estrangeira

- Aplicabilidade: Todos.
- Enunciado: natureza jurídica igual a Sociedade Estrangeira DEVE ativar derivação automática para análise manual pela mesa após Step 4, independentemente do score.

#### DRF-RN-3-17 Capital aberto

- Aplicabilidade: Todos.
- Enunciado: empresa com capital aberto DEVE exigir documentos adicionais (SA com capital aberto), conforme §Upload de documentos.

### Representantes legais (PJ)

#### DRF-RN-3-18 Sem limite de representantes

- Aplicabilidade: Todos (somente CNPJ).
- Enunciado: o sistema DEVE aceitar número ilimitado de representantes legais, suportando cadeias societárias complexas. Ao menos um representante é obrigatório.

#### DRF-RN-3-19 Soma de participações até 100%

- Aplicabilidade: Todos.
- Enunciado: a soma dos percentuais de participação declarados (PF mais PJ) NÃO DEVE exceder 100%. Sistema DEVE impedir inclusão de novo representante que viole este limite.

#### DRF-RN-3-20 Verificação individual de representante PF

- Aplicabilidade: Todos.
- Enunciado: cada representante PF cadastrado DEVE passar individualmente pelas verificações de bureaux externos no Step 4 (Bigdata, PH3A, DataRuder), com resultados ponderados no score final do caso.

#### DRF-RN-3-21 Representante PJ e derivação ao UBO

- Aplicabilidade: Todos.
- Enunciado: representante classificado como PJ DEVE disparar análise recursiva de UBO até identificação da pessoa física final. PJ estrangeira em qualquer nível DEVE derivar o caso para análise manual da mesa.

### UBO, beneficiário final

#### DRF-RN-3-22 Resolução via QSA e OCR IA

- Aplicabilidade: Todos (somente CNPJ).
- Enunciado: a cadeia societária DEVE ser resolvida automaticamente combinando consulta ao QSA via SERPRO e extração de dados dos documentos societários via OCR IA. Cross-check automático entre as duas fontes; divergências geram flag interna.

#### DRF-RN-3-23 Recursão até pessoa física final

- Aplicabilidade: Todos.
- Enunciado: a resolução DEVE percorrer a cadeia até identificar pessoa física em todos os ramos. Sócio PJ que não possa ser resolvido automaticamente DEVE resultar em pendência para que o cliente ou parceiro envie os documentos societários do sócio PJ.

#### DRF-RN-3-24 Verificação individual de UBO PF

- Aplicabilidade: Todos.
- Enunciado: cada pessoa física identificada como UBO DEVE passar individualmente pelas verificações de bureaux externos no Step 4.

#### DRF-RN-3-25 PJ estrangeira na cadeia e mesa manual

- Aplicabilidade: Todos.
- Enunciado: PJ estrangeira em qualquer nível da cadeia DEVE derivar o caso para análise manual da mesa após Step 4, pois a resolução automática de QSA estrangeiro não está no escopo do sistema.

### Endereço e contato

#### DRF-RN-3-26 CEP com auto-complete Guardline

- Aplicabilidade: Todos.
- Enunciado: o preenchimento do CEP DEVE disparar consulta ao endpoint de CEP e auto-completar Logradouro, Bairro, Cidade e UF. Responsabilidade pela consulta e por sua classificação interna de risco é da Guardline, conforme esclarecimento formalizado em `canais/parceiro/04_scope_creep_gap.md` ESC-CREEP-002. OPERTVX-1763, originalmente proposto pela Travelex para este escopo, é tratado conforme aquela seção.

#### DRF-RN-3-27 Classificação interna de risco por CEP oculta ao usuário

- Aplicabilidade: Todos.
- Enunciado: a classificação de risco geográfico derivada do CEP DEVE alimentar o motor no Step 4, porém NÃO DEVE ser exibida ao usuário em nenhum canal ou payload externo.

#### DRF-RN-3-28 Endereço no país de origem para estrangeiro

- Aplicabilidade: Todos.
- Enunciado: nacionalidade estrangeira DEVE ativar campos obrigatórios de endereço no país de origem (logradouro, cidade, estado ou província, código postal, país), além do endereço no Brasil quando aplicável.

#### DRF-RN-3-29 Celular com DDI obrigatório

- Aplicabilidade: Todos.
- Enunciado: o campo celular DEVE incluir código DDI; formato armazenado em E.164. DDI padrão inicial é +55 (Brasil), ajustável conforme nacionalidade.

### Dados operacionais

#### DRF-RN-3-30 Compatibilidade entre volume e capacidade financeira

- Aplicabilidade: Todos.
- Enunciado: o volume estimado mensal declarado DEVE ser cruzado com a renda mensal (PF) ou o faturamento anual (PJ). Incompatibilidade DEVE gerar flag interna para alimentar o motor no Step 4.

#### DRF-RN-3-31 Compatibilidade entre faturamento e porte (PJ)

- Aplicabilidade: Todos.
- Enunciado: faturamento anual declarado DEVE ser cruzado com o porte; divergência material (ex: faturamento acima de R$4,8 milhões com porte ME) DEVE gerar alerta interno.

#### DRF-RN-3-32 Propósito determina documentos adicionais

- Aplicabilidade: Todos.
- Enunciado: o propósito da operação cambial declarado DEVE determinar documentos complementares exigidos na §Upload de documentos.

### Upload de documentos

#### DRF-RN-3-33 Formatos e tamanho aceitos

- Aplicabilidade: Todos.
- Enunciado: formatos aceitos DEVEM ser PDF, JPG e PNG. Tamanho máximo por arquivo DEVE ser 8 MB.

#### DRF-RN-3-34 OCR e documentoscopia como responsabilidade Guardline

- Aplicabilidade: Todos.
- Enunciado: o processamento de OCR (standard para documentos de identificação, IA para documentos societários) e a documentoscopia de documentos de identificação SÃO responsabilidade Guardline. A camada Travelex no OPERTVX-1764 restringe-se a recebimento e armazenamento seguro; detalhamento em `canais/parceiro/04_scope_creep_gap.md` ESC-CREEP-001.

#### DRF-RN-3-35 Divergência OCR versus declarado

- Aplicabilidade: Todos.
- Enunciado: divergência entre dados extraídos por OCR e dados declarados no formulário DEVE gerar flag interna para análise pela mesa no Step 6. Divergência NÃO DEVE bloquear o avanço do usuário.

#### DRF-RN-3-36 Documento ilegível e revisão manual

- Aplicabilidade: Todos.
- Enunciado: quando o OCR não consegue processar um documento, o caso DEVE ser marcado para revisão manual na mesa, preservando o arquivo para análise humana.

#### DRF-RN-3-37 Matriz de documentos por perfil e segmento

- Aplicabilidade: Todos.
- Enunciado: a lista de documentos obrigatórios DEVE ser definida conforme perfil do cliente, relacionamento (Eventual ou Permanente), nacionalidade e segmento PJ. Detalhamento em §Matriz de documentos.

### Firmas e poderes (PJ)

#### DRF-RN-3-38 Ltda com cross-check automático

- Aplicabilidade: Todos (Ltda).
- Enunciado: para sociedades Ltda, a extração automática de firmas e poderes via OCR IA DEVE ser cruzada com o QSA; aprovação ou reprovação da matriz ocorre automaticamente, sem intervenção manual.

#### DRF-RN-3-39 SA com derivação manual

- Aplicabilidade: Todos (SA).
- Enunciado: para sociedades SA, a matriz extraída via OCR IA DEVE ser enviada à fila N1 Cadastro para validação humana antes da continuidade do fluxo.

### Formulários regulatórios

#### DRF-RN-3-40 FATCA/CRS por nacionalidade ou autodeclaração

- Aplicabilidade: Todos.
- Enunciado: o formulário FATCA/CRS DEVE ser obrigatório em pelo menos um dos cenários: nacionalidade estrangeira (DRF-RN-3-09) ou autodeclaração de obrigação fiscal no exterior (DRF-RN-3-10). A relação entre os dois gatilhos (OR esperado, AND não aceitável) está em validação, ver GAP-010.

#### DRF-RN-3-41 KYC complementar para Permanente

- Aplicabilidade: Todos.
- Enunciado: o Formulário KYC DEVE ser obrigatório quando o relacionamento declarado for Permanente.

#### DRF-RN-3-42 GGIR por segmento PJ

- Aplicabilidade: Todos.
- Enunciado: os formulários GGIR DEVEM ser exigidos conforme segmento PJ, respeitando a matriz em §Matriz de documentos (FR28 para Corretora de Câmbio, FR43 para Agência de Turismo, Remessadora e Facilitadora, FR50 e FR51 para Fundos de Ativos Virtuais, FR32 para Bets).

### Revisão e submissão

#### DRF-RN-3-43 Revisão final em modo leitura

- Aplicabilidade: Todos.
- Enunciado: antes da submissão, todas as seções preenchidas DEVEM ser exibidas em modo leitura, com possibilidade de retorno para edição pontual sem perda de dados.

#### DRF-RN-3-44 Opt-in declaratório com registro

- Aplicabilidade: Todos.
- Enunciado: a submissão DEVE ser precedida de opt-in declaratório registrado com timestamp, hash do conteúdo, IP e geolocalização. Este registro vale como consentimento digital para os fins de LGPD (DRNF `LGP-BSL-005`).

## Regras do canal Parceiro

### PAR-RN-3-01 Biometria facial obrigatória no modo whitelabel

- Aplicabilidade: Parceiro (modo whitelabel).
- Enunciado: no fluxo whitelabel, a biometria facial (Liveness, Antispoof e Facematch) DEVE ocorrer antes da revisão final (DRF-RN-3-43). Política de repetição em caso de falha pendente de definição, ver `canais/parceiro/03_gaps_a_validar.md` GAP-002.

### PAR-RN-3-02 Ausência de biometria no modo iframe direto

- Aplicabilidade: Parceiro (modo iframe).
- Enunciado: no modo iframe direto, em que o parceiro preenche pelo cliente, NÃO DEVE haver biometria facial. O motor opera o Stage 3 (Fraude) no Step 4 sem componente de biometria facial, com ponderação ajustada conforme DRNF Seção 10.

### PAR-RN-3-03 Visibilidade sempre exibida de VIP e figura pública

- Aplicabilidade: Parceiro.
- Enunciado: os campos "Cliente VIP" e "Cliente é figura pública" DEVEM ser exibidos sempre ao parceiro, independentemente do patrimônio declarado. Tratamento VIP em SLA 4h segue as regras do motor no Step 4.

## Regras do canal B2C

### B2C-RN-3-01 Biometria facial obrigatória sempre

- Aplicabilidade: B2C.
- Enunciado: todo cliente B2C DEVE passar por biometria facial antes da revisão final, conforme B2C-RN-1-02.

### B2C-RN-3-02 Visibilidade condicional de VIP e figura pública

- Aplicabilidade: B2C.
- Enunciado: os campos "Cliente VIP" e "Cliente é figura pública" DEVEM ser exibidos ao cliente somente quando o patrimônio declarado for superior a R$5.000.000.

## Regras do canal Comercial

### COM-RN-3-01 Ausência de biometria facial

- Aplicabilidade: Comercial.
- Enunciado: no canal Comercial, NÃO DEVE haver biometria facial, pois o cliente não está presente no momento do cadastro. Stage 3 do motor opera sem componente de biometria facial.

## Matriz de documentos

### Documentos base PF

- Documento de identificação (RG, CNH ou Passaporte): obrigatório. Processamento com OCR standard e documentoscopia.
- Comprovante de endereço: obrigatório, com emissão máxima de 90 dias.
- Comprovante de renda: obrigatório (holerite, declaração de imposto de renda, extrato bancário ou pró-labore).

### Documentos base PJ, todos os segmentos

- Contrato Social: obrigatório, última alteração consolidada.
- Estatuto Social: obrigatório quando aplicável ao tipo societário.
- Ata de eleição de diretores e administradores: obrigatória.
- Procuração: condicional, quando houver representante por procuração.
- Documento de identificação do administrador e do UBO: obrigatório.
- Demonstração financeira (balanço e DRE): obrigatória, último exercício.
- Formulário KYC: condicional, obrigatório quando relacionamento for Permanente.
- Termo de Abertura de Conta: obrigatório quando relacionamento for Permanente.

### Documentos adicionais por segmento PJ

Segmento|Documentos adicionais
---|---
CNR Comum|Nenhum
Fundo de Investimento|Regulamento do Fundo, Ata de Administração, Documento de identificação do Administrador
CNR Instituição Financeira|Registro ou autorização no mercado financeiro
Correspondente Cambial|Nenhum
Corretora de Câmbio (VOSTRO)|GGIR-FR28, Certidão de registro no BC como IF autorizada
Trading (VOSTRO)|Registro Siscomex, lista de principais fornecedores, Balancete
Agência de Turismo (VOSTRO)|GGIR-FR43
Remessadora (VOSTRO)|GGIR-FR43
Facilitadora (VOSTRO)|GGIR-FR43
Fundos de Ativos Virtuais (VOSTRO)|GGIR-FR50, GGIR-FR51, Regulamento do Fundo
Bets (VOSTRO)|GGIR-FR32

### Documentos condicionais por perfil

Condição|Documento
---|---
Nacionalidade estrangeira|Passaporte, Formulário FATCA/CRS
Autodeclaração de obrigação fiscal no exterior = Sim|Formulário FATCA/CRS
Relacionamento Permanente|Formulário KYC, Termo de Abertura de Conta
Capital aberto (SA)|Documentos adicionais específicos (a detalhar)

## Critérios de aceite universais

### DRF-CA-3-01 Auto-save e retomada

- Aplicabilidade: Todos.
- Dado que o usuário preencha campos e a sessão expire por inatividade, quando retornar na próxima sessão, então o formulário DEVE abrir em modo RETOMADA com dados preservados e posicionamento no último campo salvo.

### DRF-CA-3-02 Campos SERPRO como somente-leitura

- Aplicabilidade: Todos.
- Dado que dados do SERPRO estejam disponíveis para o documento, quando a seção correspondente for exibida, então os campos auto-preenchidos DEVEM ser somente-leitura com indicador visual de origem automática.

### DRF-CA-3-03 Fallback SERPRO torna campo editável

- Aplicabilidade: Todos.
- Dado que a consulta SERPRO falhe para um campo, quando a seção for exibida, então o campo DEVE se tornar editável com indicador de alerta para preenchimento manual.

### DRF-CA-3-04 Relacionamento Permanente exige KYC e Termo

- Aplicabilidade: Todos.
- Dado que o cliente selecione relacionamento Permanente, quando avançar para a seção de documentos, então Formulário KYC e Termo de Abertura de Conta DEVEM ser exibidos como obrigatórios.

### DRF-CA-3-05 Idade mínima para PF padrão

- Aplicabilidade: Todos.
- Dado que o cliente seja PF com menos de 18 anos, quando o sistema calcular a idade a partir da data de nascimento, então o fluxo `kyc_minor` DEVE ser acionado e a escalação à fila N1 Cadastro DEVE ocorrer, conforme DRF-RN-2-12.

### DRF-CA-3-06 FATCA/CRS por OR de gatilhos

- Aplicabilidade: Todos.
- Dado que o cliente seja estrangeiro ou declare obrigação fiscal no exterior, quando chegar à seção de formulários regulatórios, então o Formulário FATCA/CRS DEVE ser obrigatório.

### DRF-CA-3-07 Sem limite de representantes legais

- Aplicabilidade: Todos.
- Dado que o usuário adicione representantes legais, quando a lista for validada, então o sistema DEVE aceitar número ilimitado de entradas, desde que soma de participações seja menor ou igual a 100% e haja ao menos um representante.

### DRF-CA-3-08 Soma de participações maior que 100%

- Aplicabilidade: Todos.
- Dado que o usuário tente adicionar representante que faria a soma de participações exceder 100%, quando tentar confirmar, então o sistema DEVE impedir a inclusão e exibir mensagem inline.

### DRF-CA-3-09 UBO com resolução automática

- Aplicabilidade: Todos.
- Dado que a cadeia societária possa ser resolvida por QSA combinado com OCR IA, quando a seção UBO for processada, então o UBO DEVE ser identificado automaticamente sem solicitar documentos adicionais.

### DRF-CA-3-10 UBO com sócio PJ não-resolvido

- Aplicabilidade: Todos.
- Dado que a cadeia contenha sócio PJ que não pode ser resolvido automaticamente, quando a seção UBO for processada, então o sistema DEVE criar pendência de upload de documentos societários do sócio PJ, encerrando a jornada atual com retorno ao Step 7 após envio.

### DRF-CA-3-11 Auto-complete de CEP

- Aplicabilidade: Todos.
- Dado que o usuário preencha CEP válido, quando o CEP for consultado, então logradouro, bairro, cidade e UF DEVEM ser auto-preenchidos em campos somente-leitura.

### DRF-CA-3-12 CEP não encontrado

- Aplicabilidade: Todos.
- Dado que o CEP preenchido não seja encontrado na base, quando a resposta for processada, então os campos de endereço DEVEM se tornar editáveis com indicador de alerta.

### DRF-CA-3-13 Endereço estrangeiro obrigatório

- Aplicabilidade: Todos.
- Dado que o cliente seja PF com nacionalidade estrangeira, quando avançar para a seção de endereço, então os campos de endereço no país de origem DEVEM ser exibidos como obrigatórios.

### DRF-CA-3-14 Upload de documento acima do limite

- Aplicabilidade: Todos.
- Dado que o usuário tente anexar arquivo com tamanho superior a 8 MB ou formato diferente de PDF, JPG ou PNG, quando o upload for processado, então o sistema DEVE rejeitar o arquivo com mensagem de erro apropriada e não DEVE avançar.

### DRF-CA-3-15 Divergência OCR sem bloquear

- Aplicabilidade: Todos.
- Dado que o OCR extraia dados que divergem dos declarados no formulário, quando o documento for processado, então o sistema DEVE gerar flag interna para análise na mesa e NÃO DEVE bloquear o usuário.

### DRF-CA-3-16 Firmas e poderes Ltda automático

- Aplicabilidade: Todos.
- Dado que a empresa seja Ltda e o Contrato Social passe por OCR IA, quando o cross-check com QSA for executado, então a matriz de firmas e poderes DEVE ser aprovada ou reprovada automaticamente, sem intervenção manual.

### DRF-CA-3-17 Firmas e poderes SA manual

- Aplicabilidade: Todos.
- Dado que a empresa seja SA, quando o cross-check com QSA for concluído, então a matriz de firmas e poderes DEVE ser enviada à fila N1 Cadastro para validação humana antes da submissão ao motor.

## Saída do step

Ao final do Step 3:

- Dossiê completo com dados cadastrais, estrutura societária, endereço, dados operacionais, documentos, formulários regulatórios e opt-in declaratório.
- No canal Parceiro whitelabel e no canal B2C: biometria facial concluída.
- Flags internas acumuladas (patrimônio elevado, empresa recém-constituída, divergências OCR, sócio PJ sem resolução automática, entre outras) prontas para ponderar o score no Step 4.
- Caso submetido ao motor de decisão para execução do Step 4.

## Cross-references

- DRNF: `INT-*` (contratos de integração e upload), `SEG-CRP-*` (criptografia em repouso), `SEG-LOG-*` (logs de formulário), `LGP-BSL-*` (base legal de coleta), `LGP-MIN-*` (minimização), `LGP-RET-*` (retenção), Seção 10 (governança do motor para fatores originados neste step).
- IDD: `EP-GL-*` (API Guardline para submissão), OPERTVX-1763 (CEP, sob esclarecimento de escopo conforme ESC-CREEP-002), OPERTVX-1764 (upload de documentos, sob esclarecimento conforme ESC-CREEP-001).
- Registros: pendências `H-03` (thresholds GoodGuys relacionados a patrimônio e histórico), `H-17` (mensagens para casos escalados); contradições `I-03` (fator 11 biometria no scoring); incertezas `J-05` (padrão de mascaramento de PII); aprofundamentos `K.2` (governança de modelos de IA, em especial OCR IA).
- Canais: `canais/parceiro/03_gaps_a_validar.md` GAP-002 (biometria whitelabel fallida), GAP-009 (patrimônio elevado isolado), GAP-010 (FATCA OR vs AND), GAP-014 (retomada que já passou pelo motor); `canais/parceiro/04_scope_creep_gap.md` ESC-CREEP-001 (OCR) e ESC-CREEP-002 (CEP); `canais/parceiro/copy/copy_deck.json` (strings PAR-COPY-FOR-*).
- Gaps adjacentes ativos: observações gerais sobre segmentos PJ `H-28` e sobre representante legal do menor `J-21`.
