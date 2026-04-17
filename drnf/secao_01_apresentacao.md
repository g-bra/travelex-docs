# Documento de Requisitos Não Funcionais (DRNF)

**Projeto de Onboarding Travelex Bank sobre plataforma Guardline**

## Controle do documento

| Campo | Valor |
|---|---|
| Versão | 0.1 (rascunho inicial) |
| Data | 2026-04-15 |
| Status | Em elaboração |
| Autoria | Guardline |
| Destinatário | Travelex e equipes técnicas da Guardline |

## Histórico de alterações

| Versão | Data | Autor | Alterações |
|---|---|---|---|
| 0.1 | 2026-04-15 | Guardline | Versão inicial |

---

## 1. Apresentação

### 1.1 Objetivo

Este Documento de Requisitos Não Funcionais, doravante **DRNF**, consolida as qualidades de sistema, as obrigações operacionais, as garantias técnicas e os controles de segurança e conformidade exigidos para a plataforma de onboarding da Travelex Bank operada pela Guardline. O documento endereça o conjunto de requisitos que não definem funcionalidades de produto, já cobertos pelo Documento de Requisitos Funcionais (DRF) homônimo, mas sim os atributos que definem como essas funcionalidades devem existir, operar, falhar, evoluir e ser auditadas ao longo do ciclo de vida.

O DRNF tem três propósitos simultâneos. Primeiro, servir de contrato técnico entre Guardline e Travelex, explicitando a fronteira de responsabilidades, os padrões mínimos de engenharia e as obrigações mútuas. Segundo, orientar a implementação e a evolução interna da plataforma Guardline, fornecendo critérios objetivos para decisões arquiteturais, escolhas de tecnologia e priorização de trabalho técnico. Terceiro, sustentar auditorias e revisões regulatórias, apresentando de forma rastreável os controles adotados e seus vínculos com as normas aplicáveis.

### 1.2 Escopo e perímetro

O DRNF cobre todos os componentes de plataforma fornecidos pela Guardline à Travelex no contexto do projeto de onboarding, nomeadamente:

- ONP (Onboarding Platform): iframe embedado no frontend da Travelex ou acessado por link público com identidade visual Travelex.
- FPP (Fraud Prevention Platform): motor de decisão responsável pela pontuação e pelo roteamento de casos.
- CMP (Case Manager Platform): mesa operacional na qual analistas, supervisores e gerentes executam four-eyes, decisões e pendências.
- Kevin IA: serviço de geração automática de narrativa como insumo ao N2 PLD.
- OCR IA: serviço de tipificação automática de documentos societários e extração de firmas e poderes.
- As APIs REST e os webhooks que expõem essas funcionalidades.
- A infraestrutura de operação, observabilidade, backup, recuperação e telemetria associadas.

O DRNF também estipula requisitos direcionados à Travelex, ou seja, garantias e comportamentos que a contraparte deve entregar para que a plataforma Guardline opere conforme especificado. Esses requisitos aparecem consolidados na Seção 6 (Dependências da Travelex) e atravessam outras seções quando pertinente. A Guardline não prescreve a implementação interna dos sistemas Travelex (SOCC, Matera, Change, IB Reais, SAGA/GDAE, NAT, TEDCIP), mas estabelece os contratos de interface, os SLAs de resposta e os comportamentos exigidos dessas interfaces.

Bureaux e provedores externos consumidos pela Guardline (por exemplo, BigData Corp, PH3A, DataRuder, Nethone, BC Protege+, listas de sanções) são tratados como dependências da Guardline, e os requisitos de disponibilidade e resiliência associados a eles aparecem na Seção 8 (Disponibilidade, resiliência e continuidade).

### 1.3 Precedência e autoridade

**O DRNF é canônico para todos os requisitos não funcionais do projeto. Em caso de conflito entre este documento, o DRF, os tickets do Jira (épico OPERTVX-1760 e descendentes), comentários de especificação, apresentações e qualquer outro artefato do projeto, o DRNF prevalece. Divergências identificadas entre o DRNF e demais artefatos DEVEM ser reconciliadas mediante atualização dos artefatos subordinados, e não o contrário.**

A responsabilidade pela manutenção do DRNF pertence à Guardline. Alterações estruturais (inclusão, exclusão ou revisão substantiva de requisitos numerados) seguem o processo de gestão de mudança de documentos técnicos da Guardline, com versionamento rastreável e trilha de revisões registrada no histórico de alterações no início deste arquivo.

Requisitos deste DRNF que dependem de dados, análises ou regras cujo domínio cauteloso pertence à Travelex (por exemplo, composição específica de matrizes de risco, thresholds de hit, critérios de ABR) são apresentados com defaults de engenharia razoáveis e marcados como parametrizáveis. A definição operacional final desses valores é de responsabilidade da Travelex, e as pendências correspondentes estão consolidadas no Anexo H (Pendências a alinhar com Travelex).

### 1.4 Convenções

#### 1.4.1 Verbos normativos

Os seguintes verbos, quando grafados em caixa alta, carregam significado normativo preciso e são os únicos admitidos neste documento para expressar obrigatoriedade:

| Verbo | Equivalente RFC 2119 | Significado |
|---|---|---|
| DEVE | MUST | Obrigação absoluta. O não atendimento constitui desvio do contrato técnico. |
| NÃO DEVE | MUST NOT | Proibição absoluta. |
| DEVERIA | SHOULD | Forte recomendação. O desvio exige justificativa técnica documentada e ciência formal da contraparte quando aplicável. |
| NÃO DEVERIA | SHOULD NOT | Forte desaconselhamento, nas mesmas condições de DEVERIA. |
| PODE | MAY | Opcional, sem compromisso. |

Fora desses casos, os verbos são empregados com sentido descritivo usual e não carregam peso normativo. Formulações como "recomenda-se", "sugere-se", "é desejável", "seria ideal" NÃO DEVEM aparecer em requisitos numerados.

#### 1.4.2 Identificação de requisitos

Cada requisito numerado possui identificador estável no padrão `AREA-SUBTEMA-NUM`, onde:

- `AREA` é a abreviação da seção principal (por exemplo, `SEG` para Segurança, `INT` para Contratos de integração, `DEP` para Dependências da Travelex, `PRF` para Performance, `DSP` para Disponibilidade, `AUD` para Auditoria, `GOV` para Governança de configuração, `LGP` para Privacidade e LGPD).
- `SUBTEMA` é a abreviação da subseção ou subsistema (por exemplo, `MTLS`, `WHK`, `LOG`, `CFG`).
- `NUM` é a numeração incremental de três dígitos, sem lacunas.

IDs são estáveis entre versões do DRNF. Requisitos removidos ficam marcados como deprecados no histórico de alterações, sem reuso do ID. Referências cruzadas usam o formato `ID` ou `ID (seção X.Y)`.

#### 1.4.3 Unidades, percentis e formatos

- Tempo: segundos (s), milissegundos (ms), minutos (min), horas (h), dias.
- Datas: ISO 8601 no formato `YYYY-MM-DD` para campos de data sem hora. Timestamps DEVEM usar `YYYY-MM-DDTHH:MM:SS.sss+00:00`, em UTC com offset explícito e precisão obrigatória de milissegundos. Exemplo canônico: `2026-04-15T10:45:00.123+00:00`. A grafia `Z` como atalho para `+00:00` NÃO DEVE ser utilizada em contratos, payloads, webhooks, eventos PostMessage e logs do projeto.
- Latência: expressa em percentis (P50, P95, P99). Quando uma seção menciona apenas um número sem qualificador, subentende-se P95.
- Taxas: requisições por segundo (RPS) ou transações por segundo (TPS), conforme o contexto.
- Percentuais: grafia com vírgula como separador decimal (por exemplo, "99,9%").
- Monetários: strings no padrão `"8500.00"` para interoperabilidade, conforme o contrato de API descrito na Seção 5.
- Identificação: CPF e CNPJ aceitos apenas em dígitos (sem pontuação) em interfaces internas; a máscara é responsabilidade das camadas de apresentação.
- Telefone: formato E.164 (`+5511999998888`) em APIs e em armazenamento; a máscara local é responsabilidade das camadas de apresentação.

#### 1.4.4 Formato das seções

Cada seção normativa do DRNF é estruturada em duas camadas:

1. Abertura em prosa, de um a três parágrafos, contextualizando o tema, as decisões de design e as relações com outras seções.
2. Núcleo normativo, composto por requisitos numerados em tabela ou em lista, cada um com ID estável, descrição atômica e verbo normativo explícito.

Subseções adicionais (Justificativa, Dependências, Aderência regulatória) PODEM ser acrescentadas quando reforcem a compreensão e a auditabilidade.

### 1.5 Fora de escopo

Os temas a seguir NÃO são tratados neste DRNF e seguem governança separada:

- Acessibilidade segundo WCAG. A plataforma adota boas práticas de acessibilidade alinhadas ao Design System da Guardline, mas a conformidade formal com níveis WCAG não é objeto deste DRNF.
- Governança de modelos de inteligência artificial (FPP, Kevin IA, OCR IA): Aspectos como explicabilidade, detecção de drift, controle de viés, auditoria de modelo e responsabilidade humana em cadeia de decisão são tratados em documento separado. O DRNF reconhece que decisões automatizadas DEVEM manter four-eyes humano conforme a Seção 9 (Auditoria e forense), mas não estabelece aqui o framework completo de governança de IA.
- Suporte e operação regular: Canais de abertura de chamado, SLAs por severidade de suporte, horários de atendimento, rotação de plantão, escalação por canal comercial e demais aspectos operacionais estão cobertos em documento separado, a ser formalizado pela Guardline e acordado com a Travelex. O DRNF trata apenas de notificação de incidente com impacto em segurança, privacidade ou disponibilidade, no Anexo G (Incidente).
- Catálogo completo de erros: O DRNF lista os códigos de erro já consolidados (Seção 5) e sinaliza, no Anexo K (Aprofundamentos futuros), a normalização de um catálogo completo por domínio como trabalho subsequente.
- Certificações externas exigíveis: O DRNF não estipula obrigação contratual de certificações específicas (por exemplo, SOC 2 Type II, ISO 27001, ISO 27701, PCI DSS), embora a Guardline mantenha aderência voluntária aos padrões de mercado aplicáveis. Eventuais exigências formais constarão de anexo contratual separado.
- Consentimento LGPD versionado: A mecânica de revalidação de consentimento em novas versões de termos não é normatizada aqui. O DRNF exige apenas que todo consentimento coletado seja armazenado com timestamp, hash, IP e geolocalização, conforme Seção 4 (Privacidade e LGPD).
- Volumetria e dimensionamento quantitativo: Os SLAs de latência por endpoint e de tempo fim a fim são definidos no DRNF, mas os alvos absolutos de throughput (TPS, onboardings por dia, concorrência de analistas na CMP) dependem de informação ainda a ser consolidada com a Travelex e estão listados no Anexo J (Incertezas abertas).

### 1.6 Glossário

Termos técnicos e siglas específicos do projeto, definidos uma única vez nesta seção e utilizados em todo o DRNF sem redefinição posterior:

| Termo | Definição |
|---|---|
| ABR | Abordagem Baseada em Risco. Política de classificação de atividades econômicas em proibidas, sensíveis e especiais, com efeito sobre elegibilidade, risco atribuído e roteamento de mesa. |
| API Guardline | Conjunto de endpoints REST expostos pela Guardline à Travelex para orquestração do onboarding. Detalhado na Seção 5. |
| API Travelex | Conjunto de endpoints REST expostos pela Travelex à Guardline para acesso a SOCC, Matera, Change, IB Reais, SAGA/GDAE, NAT, TEDCIP e demais sistemas internos Travelex. Detalhado na Seção 6. |
| Bureaux | Provedores externos de dados consumidos pela Guardline no pipeline de decisão: BigData Corp, PH3A, DataRuder, Nethone, GoodGuys SOCC, BadGuys SOCC, BC Protege+, listas de sanções, Receita Federal, Correios, ViaCEP. |
| CMP | Case Manager Platform. Plataforma operacional Guardline na qual analistas, supervisores e gerentes executam decisões de mesa, four-eyes e pendências. |
| Controlador | Termo LGPD. Pessoa jurídica responsável pelas decisões sobre o tratamento de dados pessoais. No contexto deste projeto, a Travelex atua como controladora. |
| Dossiê PDF v1 | Documento consolidado por caso, gerado automaticamente pela Guardline ao final da decisão, contendo dados cadastrais, documentos, sócios, resultado do motor, scores por stage, consultas externas, timeline cronológica, decisão final e justificativas. Integridade preservada por hash SHA-256. |
| execution_id | Identificador único atribuído pela Guardline a cada execução de onboarding. Usado em APIs, webhooks, logs e telemetria. |
| FPP | Fraud Prevention Platform. Motor de decisão Guardline que pontua casos em escala de 0 a 1000, aplica as listas de Bloqueio, Permissão, Monitoramento e Revisão e determina os desfechos ALLOW, REVIEW ou BLOCK. |
| Four-eyes | Controle operacional que exige a participação de dois usuários distintos (analista e gerente, ou N2 PLD e Supervisor PLD) em toda decisão de mesa. O par é registrado em log imutável e, no caso de N2 PLD, a restrição é aplicada em nível de banco de dados. |
| HMAC-SHA256 | Código de autenticação de mensagem baseado em SHA-256, empregado para assinar payloads de webhook e garantir integridade de payload. Detalhado na Seção 5. |
| Kevin IA | Serviço Guardline que gera narrativa automática consolidando dados do caso como insumo ao N2 PLD. A decisão permanece humana. |
| MFA | Multi-factor authentication. Autenticação multifator obrigatória para acesso à CMP. Detalhada na Seção 3. |
| mTLS | Mutual Transport Layer Security. Autenticação mútua em nível de transporte, na qual ambas as partes da conexão apresentam e validam certificados. |
| ONP | Onboarding Platform. Componente Guardline renderizado em iframe no frontend Travelex ou em link público com identidade visual Travelex, responsável pela coleta de dados, documentos e biometria do cliente. |
| OCR IA | Serviço Guardline que tipifica automaticamente documentos societários (contrato social, ata, procuração), extrai dados estruturados e compõe a matriz de firmas e poderes. |
| Operador | Termo LGPD. Pessoa jurídica que realiza o tratamento de dados pessoais em nome do controlador. No contexto deste projeto, a Guardline atua como operadora. |
| PLD | Prevenção à Lavagem de Dinheiro. Conjunto de obrigações regulatórias derivadas da CMN 3978/2020, da BCB 277/2022 e de normas complementares. |
| PSAV | Prestador de Serviços de Ativos Virtuais. Categoria regulatória relevante para classificação ABR como atividade especial. |
| Re-KYC e Re-KYB | Reexecução periódica do processo de Know Your Customer ou Know Your Business sobre cliente já aprovado, em prazos determinados pelo nível de risco atribuído. |
| request_id | Identificador único atribuído a cada requisição HTTP, propagado em logs e nas respostas. Detalhado nas Seções 5 e 6. |
| SOCC | Sistema de Onboarding e Cadastro Centralizado. Golden record da Travelex para dados cadastrais de clientes. |
| trace_id | Identificador único atribuído a cada fluxo de onboarding, propagado end-to-end por todos os sistemas envolvidos (Guardline, Travelex, bureaux), permitindo rastreamento distribuído. Detalhado nas Seções 5 e 6 e no Anexo A. |
| VDO | Verificação Documental Obrigatória. Etapa de definição de limite operacional executada antes da ativação da conta. Para clientes VOSTRO, é realizada por N2 PLD com limite majorado; para os demais, é calculada pelo N1 Cadastro via SAGA/GDAE. |
| VOSTRO | Categoria de cliente PJ com risco intrínseco alto (corretoras de câmbio, trading, remessadoras, facilitadoras, agências de turismo, fundos de investimento em ativos virtuais, bets). Recebe classificação automática de risco ALTO e tratamento específico no motor e no VDO. |
| Webhook | Callback HTTP assíncrono emitido pela Guardline para endpoint exposto pela Travelex, notificando eventos de ciclo de vida do onboarding. Detalhado na Seção 5. |

Demais siglas regulatórias seguem grafia e significado consolidados no mercado e são expandidas na primeira ocorrência quando estiverem fora de uso corrente no contexto do texto.
