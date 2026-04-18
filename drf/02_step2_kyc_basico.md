# DRF 2. Step 2, KYC Básico

Projeto de Onboarding Travelex Bank sobre plataforma Guardline.

Segundo step do pipeline. Trata da verificação inicial do documento do cliente (CPF ou CNPJ) contra seis fontes obrigatórias executadas em paralelo. Step bloqueante: qualquer restrição encerra a jornada com mensagem genérica conforme princípio anti tipping-off. Caminho de sucesso determina o `tipo_cadastro` canônico, que é preservado até o fim da jornada.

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
0.1|2026-04-17|Guardline|Versão inicial. 29 regras universais, 3 regras canal-específicas. 19 critérios de aceite. Tabela de timeouts e fallback por integração. Referência a PAR-ATO-01 a PAR-ATO-17 para detalhamento anti tipping-off.

## Resumo do step

O usuário ou o parceiro digita o CPF ou o CNPJ do cliente. O sistema valida o formato e o dígito verificador, depois executa em paralelo seis verificações: SOCC, óbito (somente CPF), Receita Federal, BadGuys SOCC, raiz CNPJ (somente CNPJ) e BC Protege+. Se qualquer verificação retornar restrição, a jornada é encerrada com mensagem genérica. Se todas passarem, o sistema determina o `tipo_cadastro` a partir do resultado do SOCC e prossegue para o Step 3.

## Objetivos

- Impedir onboarding de documento com restrição regulatória, óbito confirmado, bloqueio interno ou situação operacional impeditiva.
- Identificar a natureza do cadastro (novo, atualização, retomada ou filial) antes da coleta de dados.
- Preservar princípio anti tipping-off em todos os cenários de bloqueio, sem nunca revelar motivo real ao usuário.
- Carregar dados existentes do SOCC para pré-preenchimento quando cabível.

## Pré-requisitos

- Step 1 concluído, sessão ativa com `execution_id` atribuído e canal de origem associado.
- Iframe aberto com contexto enviado pelo Portal, pelo site Travelex ou pela CMP.
- Integrações SOCC (OPERTVX-1776), BadGuys SOCC (OPERTVX-1777) e BC Protege+ (OPERTVX-1765) disponíveis; fallback definido conforme §Timeouts e fallback.

## Regras universais

### Entrada e validação do documento

#### DRF-RN-2-01 Máscara dinâmica CPF e CNPJ

- Aplicabilidade: Todos.
- Enunciado: o campo de documento DEVE aplicar máscara dinâmica conforme quantidade de caracteres. Até 11 caracteres numéricos, aplica máscara CPF `XXX.XXX.XXX-XX`. A partir do 12º caractere, converte para máscara CNPJ alfanumérico `XX.XXX.XXX/XXXX-XX`, aceitando letras (A-Z) e números (0-9).

#### DRF-RN-2-02 Validação de dígito verificador em tempo real

- Aplicabilidade: Todos.
- Enunciado: a validação de dígito verificador DEVE ocorrer em tempo real. Para CPF, módulo 11 padrão. Para CNPJ alfanumérico, algoritmo adaptado conforme especificação da Receita Federal para o novo formato. Enquanto inválido, o botão de avanço permanece desabilitado.

#### DRF-RN-2-03 Filtro de caracteres por tipo de documento

- Aplicabilidade: Todos.
- Enunciado: para CPF, somente caracteres numéricos são aceitos; letras digitadas são ignoradas. Para CNPJ, letras maiúsculas (A-Z) e números são aceitos; caracteres especiais são ignorados; letras minúsculas são convertidas automaticamente para maiúsculas.

### Execução das verificações

#### DRF-RN-2-04 Seis verificações bloqueantes em paralelo

- Aplicabilidade: Todos.
- Enunciado: após validação do documento, o sistema DEVE disparar em paralelo as seis verificações bloqueantes: SOCC, óbito (apenas CPF), Receita Federal, BadGuys SOCC, raiz CNPJ (apenas CNPJ) e BC Protege+. Resultados DEVEM ser consolidados antes de emitir parecer.

#### DRF-RN-2-05 Timeout global de 30 segundos

- Aplicabilidade: Todos.
- Enunciado: o conjunto das seis verificações DEVE concluir em até 30 segundos. Excedido o prazo, o sistema DEVE exibir mensagem de erro e permitir nova tentativa manual.

#### DRF-RN-2-06 Timeout, retry e fallback por integração

- Aplicabilidade: Todos.
- Enunciado: cada integração DEVE respeitar o timeout, retry e estratégia de fallback especificados na tabela §Timeouts e fallback. Falha em integração não-bloqueante gera flag correspondente e roteia o caso para REVIEW na mesa após Step 4. Falha em BC Protege+, única integração bloqueante sem fallback, impede avanço e exige nova tentativa.

#### DRF-RN-2-07 Ordem formal de avaliação

- Aplicabilidade: Todos.
- Enunciado: na consolidação, a prioridade de avaliação DEVE respeitar a ordem: (1) óbito e Receita Federal bloqueantes; (2) BadGuys ativo; (3) BC Protege+ com restrição; (4) SOCC bloqueado ou encerrado; (5) SOCC em análise; (6) divergência nome ou razão social; (7) caminho de sucesso com determinação de `tipo_cadastro`. Ordem de ida-e-volta ao BC Protege+ em relação ao Stage 1 do motor em Step 4 pendente de validação, ver `canais/parceiro/03_gaps_a_validar.md` GAP-011.

### Anti tipping-off

#### DRF-RN-2-08 Mensagem ao usuário sempre genérica

- Aplicabilidade: Todos.
- Enunciado: em qualquer cenário de bloqueio, o sistema DEVE exibir ao usuário mensagem genérica padrão (`PAR-COPY-BLOC-01` no canal Parceiro, equivalentes em B2C e Comercial). O motivo real NÃO DEVE ser revelado em nenhuma hipótese, exceto na exceção regulatória do BC Protege+ conforme DRF-RN-2-16.

#### DRF-RN-2-09 Detalhamento apenas no dossiê interno

- Aplicabilidade: Todos.
- Enunciado: o motivo real do bloqueio DEVE ser gravado no dossiê interno na CMP, acessível apenas a papéis autorizados (Analista N1, Analista N2 PLD, Analista Fraude, Supervisor, Auditor). Em nenhum canal ou payload externo o motivo é exposto. Cross-reference: `canais/parceiro/copy/matriz_anti_tipping_off.md` (PAR-ATO-01 a PAR-ATO-17).

### Bloqueios de compliance

#### DRF-RN-2-10 Bloqueio por óbito confirmado

- Aplicabilidade: Todos.
- Enunciado: CPF com óbito confirmado na verificação DEVE bloquear imediatamente a jornada. Caso fechado com status BLOCKED. Cross-reference: PAR-ATO-01.

#### DRF-RN-2-11 Bloqueio por situação Receita Federal impeditiva (CPF)

- Aplicabilidade: Todos.
- Enunciado: CPF com status Receita Federal igual a Falecido, Suspenso, Cancelado ou Nulo DEVE bloquear a jornada. Cross-reference: PAR-ATO-02 a PAR-ATO-05.

#### DRF-RN-2-12 Escalação por situação Receita Federal escalável (CPF)

- Aplicabilidade: Todos.
- Enunciado: CPF com status Pendente de Regularização ou titular menor de 18 anos NÃO DEVE ser bloqueado automaticamente. O caso DEVE ser escalado para fila N1 Cadastro, exibindo ao usuário status canônico "Em Análise". Cross-reference: PAR-ATO-16, PAR-ATO-17, `registros/incertezas.md` J-21.

#### DRF-RN-2-13 Bloqueio por situação Receita Federal impeditiva (CNPJ)

- Aplicabilidade: Todos.
- Enunciado: CNPJ com status Inapto, Suspenso, Baixado ou Nulo DEVE bloquear a jornada. Demais status prosseguem. Cross-reference: PAR-ATO-06 a PAR-ATO-09.

#### DRF-RN-2-14 Bloqueio por divergência entre declarado e Receita Federal

- Aplicabilidade: Todos.
- Enunciado: divergência entre nome completo (PF) ou razão social (PJ) declarado e o retornado pela Receita Federal DEVE bloquear a jornada. Campos divergentes registrados em log para auditoria. Cross-reference: PAR-ATO-10.

#### DRF-RN-2-15 Bloqueio por BadGuys ativo

- Aplicabilidade: Todos.
- Enunciado: documento em lista BadGuys SOCC (OPERTVX-1777) com status Ativo DEVE bloquear a jornada. Cross-reference: PAR-ATO-11.

#### DRF-RN-2-16 Bloqueio por BC Protege+ com orientação ao Sisbacen

- Aplicabilidade: Todos.
- Enunciado: restrição de abertura de conta retornada pelo BC Protege+ DEVE bloquear a jornada. Em exceção autorizada pela própria norma do Banco Central, a mensagem PODE conter orientação explícita ao cliente para acessar o Sisbacen e solicitar liberação. Consulta feita via sistema JD da Travelex (OPERTVX-1765) conforme decisão D-002. PJ tem somente o CNPJ consultado; sócios não entram neste step. Cross-reference: PAR-ATO-12, `registros/decisoes.md` D-002, `registros/contradicoes.md` I-02.

#### DRF-RN-2-17 Bloqueio por SOCC Bloqueado ou Encerrado com derivação a N1

- Aplicabilidade: Todos.
- Enunciado: status SOCC igual a Bloqueado ou Encerrado DEVE encerrar a jornada com mensagem genérica ao usuário e, adicionalmente, derivar automaticamente o caso para a fila N1 Cadastro para análise posterior. Cross-reference: PAR-ATO-13, PAR-ATO-14.

#### DRF-RN-2-18 Impedimento operacional por SOCC Em Análise

- Aplicabilidade: Todos.
- Enunciado: status SOCC igual a Em Análise indica caso concorrente em andamento e DEVE impedir a abertura de novo cadastro. Não é bloqueio por compliance, é controle operacional. Mensagem específica orienta contato com canal apropriado (comercial no canal Parceiro, atendimento no canal B2C). Janela de 24 horas para reabertura após conclusão do caso anterior está sob validação, ver `registros/incertezas.md` J-03. Cross-reference: PAR-ATO-15, `registros/pendencias.md` H-21.

### Fallback de integração

#### DRF-RN-2-19 Integrações indisponíveis geram flag e roteamento a REVIEW

- Aplicabilidade: Todos.
- Enunciado: quando SOCC, verificação de óbito, Receita Federal, BadGuys ou raiz CNPJ estiverem indisponíveis após retries, o sistema DEVE prosseguir com flag correspondente (`socc_nao_verificado`, `obito_nao_verificado`, `rf_nao_verificada`, `badguys_nao_verificado`, `raiz_cnpj_nao_verificada`) e rotear o caso para REVIEW na mesa após o Step 4, para análise manual dos itens não verificados.

#### DRF-RN-2-20 BC Protege+ é bloqueante sem fallback

- Aplicabilidade: Todos.
- Enunciado: indisponibilidade do BC Protege+ após retries NÃO DEVE permitir avanço na jornada. Sistema DEVE exibir mensagem de erro e permitir nova tentativa manual em momento posterior. Consulta é obrigatória por exigência regulatória do Banco Central.

### Determinação de `tipo_cadastro`

#### DRF-RN-2-21 Determinação a partir do SOCC

- Aplicabilidade: Todos.
- Enunciado: concluídas as verificações sem bloqueio, o sistema DEVE determinar o `tipo_cadastro` canônico a partir do resultado do SOCC, conforme as regras DRF-RN-2-23 a DRF-RN-2-27.

#### DRF-RN-2-22 Preservação de `tipo_cadastro` durante toda a jornada

- Aplicabilidade: Todos.
- Enunciado: o `tipo_cadastro` definido neste step DEVE ser preservado sem alteração durante os Steps 3 a 8, servindo como dado canônico para comportamentos condicionais do formulário, do motor, da mesa e dos ciclos de renovação.

#### DRF-RN-2-23 Cadastro novo quando SOCC não encontra

- Aplicabilidade: Todos.
- Enunciado: SOCC sem resultado para o documento DEVE resultar em `tipo_cadastro = CADASTRO_NOVO`. Nenhum dado é pré-preenchido no Step 3.

#### DRF-RN-2-24 Atualização obrigatória quando SOCC ativo há mais de 12 meses

- Aplicabilidade: Todos.
- Enunciado: SOCC Ativo com última atualização há mais de 12 meses DEVE resultar em `tipo_cadastro = ATUALIZACAO_OBRIGATORIA`. Dados do SOCC são pré-preenchidos e a revisão de todas as seções é obrigatória no Step 3.

#### DRF-RN-2-25 Atualização padrão quando SOCC ativo há 12 meses ou menos

- Aplicabilidade: Todos.
- Enunciado: SOCC Ativo com última atualização há 12 meses ou menos DEVE resultar em `tipo_cadastro = ATUALIZACAO`. Dados do SOCC são pré-preenchidos; cliente ou parceiro atualiza apenas o que mudou.

#### DRF-RN-2-26 Retomada quando SOCC parcial

- Aplicabilidade: Todos.
- Enunciado: SOCC status Parcial DEVE resultar em `tipo_cadastro = RETOMADA`. Dados previamente salvos são carregados e o cadastro retoma a partir do último campo preenchido. Comportamento do motor em caso de retomada que já passou por Stage 2 ou 3 anterior pendente, ver `canais/parceiro/03_gaps_a_validar.md` GAP-014.

#### DRF-RN-2-27 Jornada simplificada para filial com matriz existente

- Aplicabilidade: Todos.
- Enunciado: CNPJ cuja raiz corresponda a matriz já existente no SOCC DEVE resultar em `tipo_cadastro = JORNADA_SIMPLIFICADA`. Apesar da denominação, a filial DEVE seguir rito de cadastro novo completo, pois representação legal e documentos financeiros podem diferir da matriz. Dados da matriz servem apenas como referência consultiva.

### Verificação de raiz CNPJ

#### DRF-RN-2-28 Verificação da raiz CNPJ para detecção de filial

- Aplicabilidade: Todos (somente CNPJ).
- Enunciado: para documento CNPJ, o sistema DEVE verificar os primeiros 8 dígitos (raiz) contra o SOCC Travelex para identificar se a matriz existe. A responsabilidade da consulta é Travelex via endpoint no SOCC, conforme decisão D-004. Endpoint técnico ainda pendente de formalização, ver `registros/pendencias.md` H-13.
- Cross-reference: `registros/decisoes.md` D-004, `registros/pendencias.md` H-13.

#### DRF-RN-2-29 Rito de cadastro novo completo para filial

- Aplicabilidade: Todos (somente CNPJ, quando raiz encontra matriz).
- Enunciado: filial identificada pela verificação de raiz NÃO DEVE herdar automaticamente representação legal nem documentos financeiros da matriz. Rito é cadastro novo completo, conforme DRF-RN-2-27.

## Regras do canal Parceiro

### PAR-RN-2-01 Digitação do documento no modo iframe

- Aplicabilidade: Parceiro (modo iframe direto).
- Enunciado: no modo iframe direto, o parceiro DEVE digitar o documento do cliente a partir de dados fornecidos pelo cliente (presencial, telefone, documento físico). Responsabilidade pela precisão dos dados de entrada é do parceiro; divergências em verificações posteriores são tratadas conforme DRF-RN-2-14.

### PAR-RN-2-02 Digitação do documento no modo whitelabel

- Aplicabilidade: Parceiro (modo whitelabel).
- Enunciado: no modo whitelabel, o próprio cliente DEVE digitar o documento em seu dispositivo. Comportamento de verificação e consolidação é idêntico ao modo iframe, exceto pela presença de biometria facial ao final do Step 3.

### PAR-RN-2-03 Contato em caso de bloqueio ou impedimento operacional

- Aplicabilidade: Parceiro.
- Enunciado: submensagem exibida ao usuário em caso de bloqueio ou impedimento operacional DEVE orientar contato conforme canal. Ao parceiro no iframe direto, orientar contato com gestor comercial Travelex. Ao cliente no whitelabel, orientar contato com o estabelecimento onde iniciou o cadastro. Cross-reference: `PAR-COPY-BLOC-02`, `PAR-COPY-BLOC-03`.

## Critérios de aceite universais

### DRF-CA-2-01 Máscara dinâmica aplicada corretamente

- Aplicabilidade: Todos.
- Dado que o usuário digite caracteres no campo de documento, quando a quantidade atingir 11 caracteres numéricos, então a máscara CPF DEVE ser aplicada; a partir do 12º, a máscara CNPJ alfanumérico.

### DRF-CA-2-02 Botão de avanço desabilitado para documento inválido

- Aplicabilidade: Todos.
- Dado que o usuário digite documento com dígito verificador inválido, quando tentar avançar, então o botão de verificação DEVE permanecer desabilitado e mensagem de erro inline DEVE ser exibida.

### DRF-CA-2-03 Seis verificações disparadas em paralelo

- Aplicabilidade: Todos.
- Dado que o documento seja válido e o usuário confirme, quando o sistema processar, então as seis verificações DEVEM ser disparadas simultaneamente e a decisão DEVE aguardar a consolidação de todas elas ou do timeout global.

### DRF-CA-2-04 Bloqueio por óbito com mensagem genérica

- Aplicabilidade: Todos.
- Dado que a verificação de óbito confirme falecimento, quando os resultados forem consolidados, então o sistema DEVE exibir mensagem genérica (`PAR-COPY-BLOC-01` ou equivalente) e NÃO DEVE revelar o motivo ao usuário.

### DRF-CA-2-05 Bloqueio por Receita Federal impeditiva (CPF)

- Aplicabilidade: Todos.
- Dado que o status Receita Federal do CPF seja Falecido, Suspenso, Cancelado ou Nulo, quando os resultados forem consolidados, então o sistema DEVE exibir mensagem genérica e encerrar a jornada.

### DRF-CA-2-06 Escalação de CPF em situação escalável

- Aplicabilidade: Todos.
- Dado que o status do CPF seja Pendente de Regularização ou o titular seja menor de 18 anos, quando os resultados forem consolidados, então o sistema DEVE exibir status canônico "Em Análise" ao usuário e derivar o caso para a fila N1 Cadastro.

### DRF-CA-2-07 Bloqueio por Receita Federal impeditiva (CNPJ)

- Aplicabilidade: Todos.
- Dado que o status Receita Federal do CNPJ seja Inapto, Suspenso, Baixado ou Nulo, quando os resultados forem consolidados, então o sistema DEVE exibir mensagem genérica e encerrar a jornada.

### DRF-CA-2-08 Bloqueio por divergência com Receita Federal

- Aplicabilidade: Todos.
- Dado que o nome ou a razão social declarado divirja do retornado pela Receita Federal, quando os resultados forem consolidados, então o sistema DEVE bloquear a jornada com mensagem genérica; campos divergentes DEVEM ser registrados em log.

### DRF-CA-2-09 Bloqueio por BadGuys ativo

- Aplicabilidade: Todos.
- Dado que o documento esteja em BadGuys SOCC com status Ativo, quando os resultados forem consolidados, então o sistema DEVE bloquear a jornada.

### DRF-CA-2-10 Bloqueio por BC Protege+ com orientação ao Sisbacen

- Aplicabilidade: Todos.
- Dado que o BC Protege+ retorne restrição de abertura, quando os resultados forem consolidados, então o sistema DEVE exibir mensagem genérica acompanhada de orientação específica ao Sisbacen, conforme exceção regulatória autorizada.

### DRF-CA-2-11 Bloqueio por SOCC Bloqueado ou Encerrado

- Aplicabilidade: Todos.
- Dado que o SOCC retorne status Bloqueado ou Encerrado, quando os resultados forem consolidados, então o sistema DEVE exibir mensagem genérica ao usuário e derivar automaticamente o caso para a fila N1 Cadastro.

### DRF-CA-2-12 Impedimento por SOCC Em Análise

- Aplicabilidade: Todos.
- Dado que o SOCC retorne status Em Análise, quando os resultados forem consolidados, então o sistema DEVE exibir mensagem específica de caso concorrente, impedir abertura de novo caso e orientar o canal apropriado por contexto de origem.

### DRF-CA-2-13 Cadastro novo quando SOCC não encontra

- Aplicabilidade: Todos.
- Dado que as seis verificações passem e o SOCC não encontre o documento, quando os resultados forem consolidados, então o `tipo_cadastro` DEVE ser `CADASTRO_NOVO`, sem pré-preenchimento, e o caso DEVE prosseguir para o Step 3.

### DRF-CA-2-14 Atualização obrigatória quando SOCC Ativo >12 meses

- Aplicabilidade: Todos.
- Dado que as seis verificações passem e o SOCC retorne status Ativo com última atualização há mais de 12 meses, quando os resultados forem consolidados, então o `tipo_cadastro` DEVE ser `ATUALIZACAO_OBRIGATORIA` com pré-preenchimento dos dados do SOCC.

### DRF-CA-2-15 Atualização padrão quando SOCC Ativo ≤12 meses

- Aplicabilidade: Todos.
- Dado que as seis verificações passem e o SOCC retorne status Ativo com última atualização há 12 meses ou menos, quando os resultados forem consolidados, então o `tipo_cadastro` DEVE ser `ATUALIZACAO` com pré-preenchimento dos dados do SOCC.

### DRF-CA-2-16 Retomada quando SOCC Parcial

- Aplicabilidade: Todos.
- Dado que as seis verificações passem e o SOCC retorne status Parcial, quando os resultados forem consolidados, então o `tipo_cadastro` DEVE ser `RETOMADA` com carregamento dos dados salvos e posicionamento no último campo preenchido.

### DRF-CA-2-17 Jornada simplificada para filial com matriz existente

- Aplicabilidade: Todos (somente CNPJ).
- Dado que o CNPJ seja de filial cuja raiz corresponda a matriz já no SOCC, quando os resultados forem consolidados, então o `tipo_cadastro` DEVE ser `JORNADA_SIMPLIFICADA`, com rito de cadastro novo completo, sem herança automática de representação legal ou documentos financeiros.

### DRF-CA-2-18 Fallback em integração não-bloqueante

- Aplicabilidade: Todos.
- Dado que uma integração entre SOCC, óbito, Receita Federal, BadGuys ou raiz CNPJ falhe após retries, quando os resultados forem consolidados, então o sistema DEVE prosseguir com flag correspondente e rotear o caso para REVIEW no Step 4.

### DRF-CA-2-19 Indisponibilidade bloqueante de BC Protege+

- Aplicabilidade: Todos.
- Dado que o BC Protege+ esteja indisponível após retries, quando a falha for identificada, então o sistema DEVE exibir mensagem de erro e NÃO DEVE permitir avanço; nova tentativa manual é permitida em momento posterior.

## Timeouts e fallback

Resumo operacional das integrações bloqueantes deste step. Detalhamento de SLO e retentativa em `drnf/secao_08_disponibilidade_resiliencia_continuidade.md`.

Integração|Timeout individual|Retries|Estratégia em falha
---|---|---|---
SOCC (OPERTVX-1776)|10s|2 com intervalo 3s|Flag `socc_nao_verificado`, roteia a REVIEW
Verificação de óbito|10s|2 com intervalo 3s|Flag `obito_nao_verificado`, roteia a REVIEW
Receita Federal|15s|2 com intervalo 5s|Flag `rf_nao_verificada`, roteia a REVIEW
BadGuys SOCC (OPERTVX-1777)|5s|1|Flag `badguys_nao_verificado`, roteia a REVIEW
Raiz CNPJ (CNPJ)|5s|1|Flag `raiz_cnpj_nao_verificada`, trata como sem matriz existente
BC Protege+ (OPERTVX-1765)|20s|2 com intervalo 5s|NÃO PROSSEGUE. Exibe erro, nova tentativa manual

## Saída do step

### Saídas bloqueadas

- Bloqueio por compliance (DRF-RN-2-10 a DRF-RN-2-17): caso encerra com status `BLOCKED`. Derivação automática a N1 Cadastro apenas nos casos de SOCC Bloqueado ou Encerrado (DRF-RN-2-17).
- Impedimento operacional por SOCC Em Análise (DRF-RN-2-18): caso não é criado; mensagem específica orienta contato.

### Saídas em análise

- Escalação por Receita Federal escalável (DRF-RN-2-12): status canônico "Em Análise", caso vai para N1 Cadastro sem passar pelo Step 3 do cliente.

### Saídas de sucesso

- `CADASTRO_NOVO`, `ATUALIZACAO_OBRIGATORIA`, `ATUALIZACAO`, `RETOMADA` ou `JORNADA_SIMPLIFICADA`: prossegue para Step 3 com tipo canônico determinado e dados pré-preenchidos (quando aplicável).

## Cross-references

- DRNF: `INT-*` (contratos de integração), `SEG-ATR-*` (detecção de anomalia), `LGP-RET-*` (retenção de logs de bloqueio), `DSP-BUR-*` (fallback e circuit breaker), `DSP-REF-*` (refresh de listas restritivas).
- IDD: `EP-TVX-001` (SOCC consulta via OPERTVX-1776), `EP-TVX-016` (BC Protege+ via JD, OPERTVX-1765), `EP-TVX-020` (Raiz CNPJ, pendente de formalização), `BUR-002` (Receita Federal direto, D-003), `S1` (sequência ALLOW de referência).
- Registros: decisões `D-002` (BC Protege+ via JD Travelex), `D-003` (Receita Federal direta Guardline), `D-004` (Raiz CNPJ como consulta ao SOCC); pendências `H-13` (formalização do endpoint de raiz CNPJ), `H-17` (mensagens por classe de bloqueio), `H-21` (concorrência e unicidade); contradições `I-02` (BC Protege bloqueante versus REVIEW, reconciliada); incertezas `J-03` (concorrência de onboarding), `J-21` (representante legal do menor).
- Canais: `canais/parceiro/copy/matriz_anti_tipping_off.md` (PAR-ATO-01 a PAR-ATO-17 para detalhamento por cenário); `canais/parceiro/copy/copy_deck.json` (strings PAR-COPY-KYC-* para entrada de documento e PAR-COPY-BLOC-* para mensagens de bloqueio).
- Gaps abertos: `GAP-011` (ordem de execução BC Protege+ no pipeline), `GAP-014` (retomada que já passou pelo motor).
