# Registro de contradições

Inconsistências identificadas entre fontes (DRF publicado, RNF anterior, tickets Jira do épico OPERTVX-1760, documentação derivada). Consolida o antigo DRNF Anexo I. Cada entrada registra a divergência, as fontes conflitantes, a posição canônica adotada pelo DRNF e a ação subsequente esperada.

A numeração `I-*` é preservada da versão anterior (DRNF Anexo I até 0.2).

## Controle do documento

| Campo | Valor |
|---|---|
| Versão | 0.1 |
| Data | 2026-04-17 |
| Status | Em elaboração |
| Autoria | Guardline |

## Histórico de alterações

| Versão | Data | Autor | Alterações |
|---|---|---|---|
| 0.1 | 2026-04-17 | Guardline | Versão inicial. Consolidação do antigo DRNF Anexo I (21 contradições I-01..I-21 da versão 0.2). |


## DRNF

### Divergências entre DRF, RNF anterior e tickets Jira

| # | Divergência | Fontes conflitantes | Posição DRNF | Ação |
|---|---|---|---|---|
| I-01 | Timeouts inconsistentes no Step 2 | DRF Step 2 diz "timeout máximo 30s para todas as verificações". Timeouts individuais listados somam mais que 30s em execução sequencial. RNF anterior lista valores que divergem dos do Step 2. | Convenção do DRNF (`DEP-FBK-001` e Seção 8.6): timeout individual por bureau e timeout global do pipeline, com valores em adendo. O "30s total" do DRF DEVE ser reinterpretado como teto do pipeline paralelo. | Reconciliar DRF e RNF anterior. |
| I-02 | BC Protege+ bloqueante versus REVIEW | DRF Step 2 afirma bloqueante e proíbe prosseguimento sem resposta positiva. Macro da Jornada Parceiro menciona "REVIEW automático em qualquer falha de integração". | Posição DRNF (`DEP-FBK-002`, `DSP-BUR-003`): BC Protege+ é bloqueante na verificação inicial. A regra da macro Parceiro se aplica a endpoints com fallback gracioso, não a bloqueantes. | Corrigir texto da macro Parceiro. Rota do BC Protege+ decidida em `decisoes.md` D-002 (via Travelex JD). |
| I-03 | Factor 11 biometria, mais 50 ou mais 70 pontos | DRF Step 3 menciona "mais 70 pontos" para faixa 70 a 89% em um trecho. DRF Step 4 define "Factor 11 = máx 50 pontos" em matriz oficial. | Posição DRNF: o valor oficial é o da matriz do Step 4 (máx 50 pontos). O "mais 70" no Step 3 é lapso a corrigir. | Corrigir DRF Step 3. |
| I-04 | Sobreposição entre classificações PEP e VIP | Compliance PLD diz "PEP e VIP são classificações independentes". Fluxograma de mesa mostra PEP podendo ter SLA 4h, mesmo SLA de VIP, gerando ambiguidade. | Posição DRNF: manter independência semântica. SLA 4h aplica-se a qualquer caso VIP e, separadamente, a casos PEP quando assim configurado por compliance, sem que isso signifique equivalência das classificações. | Esclarecer DRF em redação. |
| I-05 | Limites de idade para menor | ABR define "bloqueio para menores de 16 anos sem representação". DRF Step 3 ativa fluxo menor com data de nascimento abaixo de 18 anos. | Posição DRNF: idade 16 a 17 com representante é permitida; abaixo de 16 é bloqueio total conforme ABR. O fluxo `kyc_minor` cobre 16 a 17, com terminologia explícita em adendo. | Esclarecer DRF. |
| I-06 | RF-API-005 e RF-API-006 | DRF cita integrações como componentes do Step 5 mas marca como "a definir". Nenhum ticket Jira no lote analisado cobre integralmente essas integrações. | Posição DRNF: integrações pendentes em `DEP-API-002` e consolidadas em `pendencias.md` H-09. | Travelex formalizar contratos. |
| I-07 | OPERTVX-1771 (IB PF) com ticket vazio | Ticket Jira contém apenas cabeçalhos, sem descrição funcional. | Posição DRNF: aguarda preenchimento. Até lá, item em `pendencias.md` H-11 (por proximidade semântica) ou dedicado. | Travelex preencher ticket. |
| I-08 | OPERTVX-1772 (IB PJ) fora do lote | Referenciado no DRF Comercial como liberação de IB PJ, mas não figura no lote de 10 tickets analisados. | Posição DRNF: aguarda confirmação da Travelex sobre existência ou criação do ticket. Item em `pendencias.md` H-11. | Travelex confirmar ou criar. |
| I-09 | Score "soma direta sempre 1000" | DRF declara "score = soma direta sem normalização" e "matrizes somam 1000 pontos no máximo". Ambiguidade sobre se score saturado em 1000 é obrigatório ou teto teórico. | Posição DRNF: o total máximo por matriz é 1000. Score concreto é a soma efetiva dos fatores aplicados ao caso e pode ser inferior ao teto. A leitura "sempre 1000" é incorreta. | Esclarecer DRF. |
| I-10 | CNR-IF versus Correspondente | Segmentos PJ listam CNR-IF (Instituição Financeira) e Correspondente separadamente. A figura regulatória de correspondente bancário é operada por IF, criando ambiguidade funcional. | Posição DRNF: os dois segmentos permanecem distintos por tratamento regulatório específico. A explicitação do critério cabe à Diretoria PLD em adendo. | Diretoria PLD esclarecer critério. |
| I-11 | Balanço obrigatório para PJ | Documentos comuns PJ incluem "balancete do último exercício". Empresas MEI não possuem balanço obrigatório em sua constituição. | Posição DRNF: balancete obrigatório apenas para os segmentos PJ onde se aplica, com exceção explícita a MEI e outros regimes simplificados. | Esclarecer DRF. |
| I-12 | VDO VOSTRO "não passa pelo cálculo" | Um trecho afirma "VOSTRO não passa VDO". Outro afirma "VDO obrigatório antes da ativação para todos". | Posição DRNF: VOSTRO não passa pelo cálculo SAGA/GDAE, pois recebe VDO majorado pelo N2 PLD com tabela de porte. VDO existe, só é calculado por caminho distinto. | Esclarecer DRF. |
| I-13 | Filial: jornada "simplificada" versus "novo completo" | DRF descreve em um ponto "jornada simplificada de filial" e em outro "rito de cadastro novo completo". | Posição DRNF: se filial exige cadastro novo completo, o adjetivo "simplificada" é enganoso. Adotar "rito de cadastro novo com herança de dados de matriz quando aplicável". | Corrigir terminologia no DRF. |
| I-14 | Reanálise de pendência: fila de origem ou pipeline | DRF menciona, em pontos distintos, "volta à fila de origem" e "reprocessamento pelo motor FPP antes de voltar à mesa". | Posição DRNF: reanálise retorna à fila de origem com four-eyes novamente. Reprocessamento no motor FPP é cenário distinto (alteração cadastral em Re-KYC). | Esclarecer DRF. |
| I-15 | Sessão 24h versus link whitelabel 72h versus validade de link 7 dias | Três janelas distintas aparecem sem hierarquia clara. | Posição DRNF (`SEG-TKN-005..008`): validade de link 7 dias padrão (configurável); sessão ativa 24h a partir da primeira abertura; link whitelabel 72h quando aplicável. As janelas se sobrepõem conforme cenário; a mais restritiva prevalece. | Alinhamento já refletido no DRNF. |
| I-16 | Texto dos tickets Jira sobre retry | OPERTVX-1777 (BadGuys) menciona "retry X vezes" sem especificar X. | Posição DRNF (Seção 8.6 e `DEP-FBK-001`): número de retries e backoff em adendo. | Travelex formalizar valores. |
| I-17 | Endpoints e autenticação em OPERTVX-1767 e 1768 | RN02 a RN04 marcados com placeholder "Endpoint e Autenticação" sem conteúdo. | Posição DRNF: requisitos consolidados em `DEP-API-001`, `DEP-API-006`. | Travelex complementar ticket. |
| I-18 | OPERTVX-1762 sem timeout total para orquestração | Ticket descreve 6 a 7 consultas paralelas sem definir timeout total. | Posição DRNF (`DEP-FBK-001`, `DSP-BUR-001`): timeout total em adendo, alinhado ao teto do pipeline em I-01. | Travelex formalizar valor. |
| I-19 | OPERTVX-1764 sem definição de retenção de documentos | Ticket não define retenção específica de documentos em S3 nem tratamento de arquivos corrompidos. | Posição DRNF (`LGP-RET-001`): retenção 10 anos aplica-se a documentos. Tratamento de arquivos corrompidos em `SEG-DVC-001` (bloqueio) e em processo operacional do Anexo G. | Travelex revisar ticket. |
| I-20 | Assimetria entre PLD e Cadastro na taxonomia de analistas | PLD aparece no DRF com dois níveis de analista (N1 e N2), além do Supervisor PLD para four-eyes. Cadastro aparece com apenas um nível (N1) e um Gerente de Cadastro para four-eyes. Em todas as referências do DRF, não há registro de Analista N2 Cadastro. A assimetria pode ser design proposital ou omissão. | Posição DRNF: operar em MVP com a taxonomia atual do DRF (N1 Cadastro e Gerente), marcada como provisória; registrar o caso como pendência H-29 para decisão bilateral com Travelex. A tabela de atores humanos do IDD §2.3.1 registra a linha de N2 Cadastro como Incerto. | Alinhamento bilateral com Travelex. |
| I-21 | Quantidade de segmentos PJ em documentação derivada | Dossiês de digestão iniciais do DRF e a primeira redação da tabela de atores humanos do IDD trataram PJ como tendo 11 segmentos. O Resumo Executivo do DRF, entretanto, enumera 15 jornadas em 4 tipos, com 12 entradas PJ ("PJ Comum" mais os 11 específicos). A leitura de 11 sub-conta "PJ Comum". | Posição DRNF: adotar a contagem do Resumo Executivo como autoritativa, tratando PJ como 12 segmentos. Semântica exata de "PJ Comum" versus os 11 específicos é pendência H-28. | Corrigir documentação derivada (IDD §2.3.1 já atualizado). |

## IDD

Não há contradições intrínsecas originadas no IDD nesta versão. Itens classificados como contradições aparecem, quando existirem, em tabela análoga abaixo.

## Resolução e acompanhamento

Cada entrada é acompanhada até sua reconciliação ou até sua migração para `pendencias.md` (quando depender de definição externa) ou `incertezas.md` (quando a incerteza persistir). O acompanhamento ocorre no ciclo de revisão mensal da Guardline sobre a consolidação DRF e DRNF, com comunicação à Travelex nos marcos pertinentes.
