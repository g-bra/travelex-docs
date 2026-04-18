# DRF 4. Step 4, Motor de decisão

Projeto de Onboarding Travelex Bank sobre plataforma Guardline.

Quarto step do pipeline. Trata da classificação automática de risco do caso após a submissão do formulário. Executa em três stages sequenciais (Blocking, Cadastro e PLD, Fraude), consulta bureaux externos em paralelo, aplica matriz de scoring por perfil e emite um dos três vereditos: ALLOW, REVIEW ou BLOCK. Opera sob governança de configuração descrita em DRNF Seção 10.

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
0.1|2026-04-17|Guardline|Versão inicial. 28 regras universais cobrindo stages, bureaux, matrizes de scoring, thresholds, ABR, sistema de 4 listas, PEP, sanções, VIP e log de decisão. 16 critérios de aceite.

## Resumo do step

Submetido pelo Step 3, o caso entra no motor FPP. O Stage 1 (Blocking) avalia restrições absolutas (R6 confirmado, hits em listas de Bloqueio). O Stage 2 (Cadastro e PLD) aplica a matriz de scoring por perfil (PF Nacional, PF Estrangeiro, PJ) sobre doze ou treze fatores, consultando bureaux externos em paralelo. O Stage 3 (Fraude) integra biometria comportamental e documental ao score. O score final determina o veredito: ALLOW (0-299), REVIEW (300-599) ou BLOCK (600+). Reclassificação manual é possível pelos analistas na mesa no Step 6 conforme alçadas.

## Objetivos

- Classificar automaticamente o risco do caso com base em regras parametrizáveis.
- Aplicar tratamento diferenciado para clientes com histórico positivo (GoodGuys) e com listas de Bloqueio e Permissão.
- Detectar fraude de alta severidade (R6) e encaminhar para a fila correspondente.
- Gerar log imutável de decisão auditável por 10 anos.

## Pré-requisitos

- Step 3 concluído com dossiê completo, flags acumuladas, biometria facial concluída (quando aplicável) e biometria comportamental ativa desde o Step 2.
- Bureaux disponíveis: Bigdata Corp, PH3A (par de fallback), DataRuder (R6), Nethone (biometria comportamental), GoodGuys SOCC (base positiva Travelex).
- Configuração vigente do motor (matrizes, pesos, listas) com snapshot numerado conforme DRNF `GOV-VER-*`.

## Regras universais

### Stages do motor

#### DRF-RN-4-01 Execução em três stages sequenciais

- Aplicabilidade: Todos.
- Enunciado: o motor DEVE executar os stages Blocking, Cadastro e PLD, Fraude nesta ordem. Interrupção em Blocking encerra o processamento sem cálculo de score dos stages seguintes.

#### DRF-RN-4-02 Stage 1, Blocking

- Aplicabilidade: Todos.
- Enunciado: o Stage 1 DEVE avaliar bloqueios absolutos: R6 confirmado em DataRuder, hits em lista de Bloqueio configurada (§Sistema de 4 listas), hits em sanções internacionais. Encerra com score 1000 e rota específica (Fraude para R6, N2 PLD para sanções, BLOCK automático para lista de Bloqueio).

#### DRF-RN-4-03 Stage 2, Cadastro e PLD

- Aplicabilidade: Todos.
- Enunciado: o Stage 2 DEVE aplicar a matriz de scoring correspondente ao perfil do cliente (PF Nacional, PF Estrangeiro ou PJ), consultando em paralelo os bureaux externos para obter pontuação por fator.

#### DRF-RN-4-04 Stage 3, Fraude

- Aplicabilidade: Todos.
- Enunciado: o Stage 3 DEVE integrar biometria comportamental Nethone, consistência documental (OCR, documentoscopia) e biometria facial (quando disponível por canal). Soma ao score final do caso.

### Bureaux

#### DRF-RN-4-05 Consultas em paralelo

- Aplicabilidade: Todos.
- Enunciado: as consultas aos bureaux externos DEVEM ser disparadas em paralelo. Consolidação de resultados ocorre antes do cálculo final de score.

#### DRF-RN-4-06 Par Bigdata e PH3A com fallback recíproco

- Aplicabilidade: Todos.
- Enunciado: Bigdata Corp e PH3A DEVEM operar como par de fallback: se um falha, o outro assume a consulta. Se ambos falharem, o caso DEVE ser roteado para REVIEW na mesa N1 Cadastro.

#### DRF-RN-4-07 Sócios e UBO em bureaux

- Aplicabilidade: Todos.
- Enunciado: cada representante PF e cada UBO PF identificados no Step 3 DEVEM passar individualmente pelas consultas a Bigdata, PH3A, DataRuder e pelas listas internas GoodGuys e BadGuys. Sem limite de número de sócios.

### Matrizes de scoring

#### DRF-RN-4-08 Três matrizes canônicas

- Aplicabilidade: Todos.
- Enunciado: o motor DEVE aplicar uma entre três matrizes conforme perfil: PF Nacional (12 fatores, total 1000 pontos), PF Estrangeiro (13 fatores, total 1000), PJ (13 fatores, total 1000). Todas são parametrizáveis em runtime sob governança DRNF Seção 10.

#### DRF-RN-4-09 Níveis de risco por fator

- Aplicabilidade: Todos.
- Enunciado: cada fator DEVE operar em três níveis de risco: Baixo (0% do peso), Médio (50%), Alto (100%). Não há normalização adicional. O score final é soma direta dos pontos dos fatores.

#### DRF-RN-4-10 Matriz PF Nacional

- Aplicabilidade: Todos.
- Enunciado: a matriz PF Nacional DEVE cobrir consistência cadastral, PEP, mídias negativas, histórico Travelex, risco por CEP, profissão de risco, processos judiciais, compatibilidade renda versus volume, Nethone, consistência documental (OCR), biometria facial, BC Protege+ e restrições, nas proporções definidas em DRNF Seção 10.

#### DRF-RN-4-11 Matriz PF Estrangeiro

- Aplicabilidade: Todos.
- Enunciado: a matriz PF Estrangeiro DEVE adicionar risco-país e FATCA/CRS em relação à PF Nacional, ajustando os pesos dos demais fatores para manter total em 1000.

#### DRF-RN-4-12 Matriz PJ

- Aplicabilidade: Todos.
- Enunciado: a matriz PJ DEVE cobrir situação cadastral CNPJ, CNAE de risco, tempo de constituição, estrutura societária, PEP nos sócios ou UBO, listas restritivas, risco por CEP, processos judiciais, mídia adversa, risco geográfico operacional, regime tributário e porte, consistência documental (OCR IA) e restrições.

### Thresholds de decisão

#### DRF-RN-4-13 Thresholds padrão

- Aplicabilidade: Todos.
- Enunciado: o score final consolidado DEVE ser comparado aos thresholds canônicos: 0 a 299 ALLOW, 300 a 599 REVIEW, 600 ou superior BLOCK. Limites são inclusivos pelo piso e exclusivos pelo topo, exceto a faixa final.

#### DRF-RN-4-14 Workflow permissivo GoodGuys

- Aplicabilidade: Todos.
- Enunciado: quando GoodGuys SOCC retorna positivo, thresholds alternativos PODEM ser aplicados (0 a 399 ALLOW, 400 a 699 REVIEW, 700 ou superior BLOCK), conforme parâmetro de ativação sob governança DRNF Seção 10. Critério de ativação pendente, ver `registros/pendencias.md` H-03.

### Sistema de 4 listas

#### DRF-RN-4-15 Lista de Bloqueio

- Aplicabilidade: Todos.
- Enunciado: hit em Lista de Bloqueio DEVE bloquear o caso independentemente do score, com prioridade máxima sobre todas as demais regras. Roteamento para rota específica conforme origem do hit.

#### DRF-RN-4-16 Lista de Permissão

- Aplicabilidade: Todos.
- Enunciado: hit em Lista de Permissão DEVE aprovar o caso independentemente do score, exceto quando o caso também está em Lista de Bloqueio (que prevalece).

#### DRF-RN-4-17 Lista de Monitoramento

- Aplicabilidade: Todos.
- Enunciado: hit em Lista de Monitoramento NÃO DEVE alterar o veredito. Adiciona flag para monitoramento pós-aprovação.

#### DRF-RN-4-18 Lista de Revisão

- Aplicabilidade: Todos.
- Enunciado: hit em Lista de Revisão DEVE forçar veredito REVIEW, mesmo quando o score estaria na faixa ALLOW. Sobrescreve ALLOW mas não BLOCK.

### R6 e sanções

#### DRF-RN-4-19 R6 confirmado com score 1000 e fila Fraude

- Aplicabilidade: Todos.
- Enunciado: R6 confirmado por DataRuder no Stage 1 DEVE atribuir score 1000 e rotear o caso para a fila Fraude no Step 6, classificado como fraude grave.

#### DRF-RN-4-20 Sanções internacionais escalam a N2 PLD

- Aplicabilidade: Todos.
- Enunciado: hit em listas de sanções (CSNU, OFAC, HMT, OFSI, UN, EU) NÃO DEVE bloquear automaticamente. Caso DEVE ser escalado para a fila N2 PLD no Step 6, mesmo que o score estaria na faixa ALLOW.

### PEP e VIP

#### DRF-RN-4-21 PEP sem bloqueio automático

- Aplicabilidade: Todos.
- Enunciado: PEP (direto ou relacionado) identificado NÃO DEVE bloquear automaticamente. Caso DEVE ser encaminhado para análise em N1 Cadastro, com alçada da Diretoria PLD conforme CMN 3978/2020.

#### DRF-RN-4-22 Classificação VIP independente de PEP

- Aplicabilidade: Todos.
- Enunciado: VIP e PEP são classificações independentes. Cliente classificado como VIP (patrimônio acima de R$5.000.000 ou figura pública declarada) DEVE operar sob SLA 4 horas na mesa no Step 6, sem implicar classificação PEP automática nem vice-versa.

### Classificação ABR

#### DRF-RN-4-23 Atividades proibidas bloqueiam

- Aplicabilidade: Todos.
- Enunciado: atividades classificadas como proibidas pela ABR DEVEM bloquear o caso totalmente no Stage 1. Lista operacional sob governança de Travelex Compliance.

#### DRF-RN-4-24 Atividades sensíveis escalam com alto risco

- Aplicabilidade: Todos.
- Enunciado: atividades classificadas como sensíveis DEVEM escalar o caso para N2 PLD com risco ALTO.

#### DRF-RN-4-25 Atividades especiais com flag específica

- Aplicabilidade: Todos.
- Enunciado: atividades classificadas como especiais (PEP direto ou indireto, PSAV, contas CCME, pesca comercial, entre outras) DEVEM escalar para N2 PLD com risco ALTO e flag "especial atenção".

### VOSTRO automático

#### DRF-RN-4-26 VOSTRO com risco ALTO

- Aplicabilidade: Todos.
- Enunciado: clientes em segmentos VOSTRO (Corretora de Câmbio, Trading, Agência de Turismo, Remessadora, Facilitadora, Fundos de Ativos Virtuais, Bets) DEVEM receber classificação de risco ALTO automática no Stage 2, sem passar pelo cálculo completo da matriz PJ. Roteamento para N2 PLD no Step 6.

### Log de decisão

#### DRF-RN-4-27 Log imutável de score

- Aplicabilidade: Todos.
- Enunciado: o motor DEVE registrar log imutável contendo score por fator, peso aplicado, nível de risco do fator, versão da configuração, data, hora, execution_id, trace_id, request_id. Retenção mínima de 10 anos conforme DRNF `AUD-LOG-*` e `LGP-RET-*`.

#### DRF-RN-4-28 Reclassificação posterior pela mesa

- Aplicabilidade: Todos.
- Enunciado: analistas N1 Cadastro e N2 PLD PODEM reclassificar o score de casos atribuídos à sua fila no Step 6, dentro de alçadas definidas pela Diretoria PLD, com registro em log imutável contendo score inicial, novo score, justificativa textual, identificação do analista e timestamp.

## Regras canal-específicas

### PAR-RN-4-01 Ausência de biometria facial no Stage 3 em modo iframe

- Aplicabilidade: Parceiro (modo iframe).
- Enunciado: no modo iframe direto, o fator Biometria facial do Stage 3 NÃO DEVE ser considerado no cálculo. Ponderação dos demais fatores do Stage 3 é ajustada conforme matriz vigente, sem redistribuição automática ao Stage 2.

### COM-RN-4-01 Ausência de biometria facial e biometria comportamental reduzida

- Aplicabilidade: Comercial.
- Enunciado: no canal Comercial, sem cliente presente, o Stage 3 opera sem biometria facial. Biometria comportamental via Nethone é coletada apenas do comercial operando a CMP, com peso ajustado conforme governança DRNF Seção 10.

## Critérios de aceite universais

### DRF-CA-4-01 Three stages em ordem

- Aplicabilidade: Todos.
- Dado que um caso seja submetido pelo Step 3, quando o motor processar, então os três stages DEVEM ser executados na ordem Blocking, Cadastro e PLD, Fraude, sem que o Stage 2 ou 3 inicie se o Stage 1 encerra o caso.

### DRF-CA-4-02 R6 gera BLOCK com score 1000

- Aplicabilidade: Todos.
- Dado que o DataRuder retorne R6 confirmado, quando o Stage 1 processar, então o score final DEVE ser 1000 e o caso DEVE ser roteado para a fila Fraude no Step 6.

### DRF-CA-4-03 Sanções escalam a N2 PLD sem BLOCK

- Aplicabilidade: Todos.
- Dado que um bureau retorne hit em lista de sanções internacionais, quando o motor consolidar, então o caso DEVE ser roteado para N2 PLD sem BLOCK automático, mesmo que o score total seja inferior a 600.

### DRF-CA-4-04 Thresholds padrão aplicados

- Aplicabilidade: Todos.
- Dado que GoodGuys não retorne positivo, quando o score for calculado, então 0-299 DEVE gerar ALLOW, 300-599 REVIEW, 600+ BLOCK.

### DRF-CA-4-05 GoodGuys positivo ativa thresholds permissivos

- Aplicabilidade: Todos.
- Dado que GoodGuys SOCC retorne positivo e o parâmetro de ativação do workflow permissivo esteja ligado, quando o score for calculado, então 0-399 DEVE gerar ALLOW, 400-699 REVIEW, 700+ BLOCK.

### DRF-CA-4-06 Lista de Bloqueio prevalece

- Aplicabilidade: Todos.
- Dado que o caso esteja em Lista de Bloqueio, quando o motor consolidar, então o veredito DEVE ser BLOCK independentemente do score calculado.

### DRF-CA-4-07 Lista de Permissão aprova

- Aplicabilidade: Todos.
- Dado que o caso esteja em Lista de Permissão e não em Lista de Bloqueio, quando o motor consolidar, então o veredito DEVE ser ALLOW independentemente do score calculado.

### DRF-CA-4-08 Lista de Revisão sobrescreve ALLOW

- Aplicabilidade: Todos.
- Dado que o caso esteja em Lista de Revisão e score inferior a 300, quando o motor consolidar, então o veredito DEVE ser REVIEW.

### DRF-CA-4-09 PEP escala N1 Cadastro sem BLOCK

- Aplicabilidade: Todos.
- Dado que PEP seja identificado no Stage 2, quando o motor consolidar, então o caso DEVE ser escalado para N1 Cadastro no Step 6, sem BLOCK automático.

### DRF-CA-4-10 VIP com SLA 4 horas

- Aplicabilidade: Todos.
- Dado que o cliente seja classificado como VIP, quando o caso for roteado ao Step 6, então o SLA da fila de destino DEVE ser de 4 horas, independentemente de haver ou não hits PLD.

### DRF-CA-4-11 Atividade proibida bloqueia

- Aplicabilidade: Todos.
- Dado que a atividade declarada esteja classificada como proibida pela ABR, quando o Stage 1 processar, então o veredito DEVE ser BLOCK com registro do motivo no dossiê interno.

### DRF-CA-4-12 Segmento VOSTRO recebe risco ALTO automático

- Aplicabilidade: Todos.
- Dado que o cliente esteja em segmento VOSTRO, quando o Stage 2 processar, então a classificação de risco DEVE ser ALTO automático e o caso DEVE ser roteado para N2 PLD no Step 6.

### DRF-CA-4-13 Fallback Bigdata PH3A

- Aplicabilidade: Todos.
- Dado que Bigdata Corp falhe ou demore além do timeout, quando a consulta for processada, então PH3A DEVE assumir a consulta. Se ambos falharem, o caso DEVE ser roteado para REVIEW em N1 Cadastro.

### DRF-CA-4-14 Log de decisão imutável

- Aplicabilidade: Todos.
- Dado que o motor conclua o cálculo, quando o veredito for emitido, então o log DEVE conter score por fator, peso, nível, versão de configuração, execution_id, trace_id, request_id e timestamp, gravado em repositório imutável com retenção de 10 anos.

### DRF-CA-4-15 Reclassificação com log em cascata

- Aplicabilidade: Todos.
- Dado que um analista reclassifique o score no Step 6, quando confirmar a reclassificação, então o log DEVE conter score anterior, novo score, justificativa textual, analista, timestamp, e o dossiê do caso DEVE refletir a alteração.

### DRF-CA-4-16 Sócio e UBO em bureaux

- Aplicabilidade: Todos.
- Dado que o caso PJ tenha múltiplos representantes e UBOs PF, quando o motor processar, então cada um deles DEVE passar individualmente pelos bureaux externos, com os resultados agregados ao score do caso.

## Saída do step

Três destinos possíveis:

- ALLOW: caso segue para Step 5 Pós-Decisão para ativação.
- REVIEW: caso segue para Step 6 Mesa, com roteamento automático para N1 Cadastro, N2 PLD ou Fraude conforme tipo de hit.
- BLOCK: caso segue para Step 5 com veredito `NOT_AUTHORIZED`.

Em todos os casos, o log de decisão é gravado imutavelmente e o caso carrega a configuração vigente do motor (snapshot) para reprocessamento histórico conforme DRNF `GOV-VER-*`.

## Cross-references

- DRNF: Seção 10 (governança de configuração do motor), `AUD-LOG-*` (log imutável), `AUD-CFG-*` (snapshot de configuração), `GOV-VER-*` (versionamento), `LGP-RET-*` (retenção), Anexo I (contradições relativas a scoring).
- IDD: `S1` (sequência ALLOW de referência), `S2` (sequência BLOCK), `BUR-*` (catálogo de bureaux).
- Registros: pendências `H-03` (thresholds GoodGuys), `H-04` (critérios de hit N1 e N2), `H-05` (alçadas de reclassificação); contradições `I-03` (fator 11 biometria); aprofundamentos `K.2` (governança de IA, explicabilidade).
- Canais: `canais/parceiro/03_gaps_a_validar.md` GAP-009 (patrimônio elevado isolado), GAP-013 (normalização do score Nethone), GAP-014 (retomada que já passou pelo motor).
