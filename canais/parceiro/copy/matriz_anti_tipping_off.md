# Matriz anti tipping-off: Canal Parceiro

Onboarding Travelex Bank sobre plataforma Guardline.

Catálogo das classes de bloqueio e escalação do canal Parceiro, com mensagem exibida ao usuário (sempre genérica, por exigência regulatória), mensagem interna registrada no dossiê da CMP (específica, para auditoria), destino do fluxo e fundamento regulatório. Complementa `copy_deck.json`, que tem as strings genéricas reutilizáveis (PAR-COPY-BLOC-*); esta matriz amarra cada cenário concreto ao comportamento correto do sistema.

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
0.1|2026-04-17|Guardline|Versão inicial. 25 entradas cobrindo bloqueios e escalações de Steps 2, 4, 5, 6, 8 e 9.

## Escopo e relação com o copy deck

`copy_deck.json` contém as strings de interface (títulos, botões, mensagens genéricas). Esta matriz amarra cada cenário operacional de bloqueio ou escalação a:

- qual string genérica do copy deck é exibida ao usuário;
- qual submensagem complementar acompanha;
- qual mensagem interna (específica, real) vai ao dossiê da CMP;
- qual é o destino do fluxo (encerra jornada, deriva para mesa, orienta Sisbacen, exige aprovação de Diretoria);
- qual é o fundamento regulatório do anti tipping-off para esse caso.

A matriz é revisada com Travelex Compliance antes de qualquer implementação. Alterações exigem assinatura do revisor de Compliance no histórico de alterações.

## Princípios operacionais

1. Mensagem ao cliente ou ao parceiro é sempre genérica. Motivo real nunca aparece no payload da API nem na interface.
2. Dossiê interno na CMP recebe a mensagem específica para auditoria, visível apenas a papéis autorizados (Analista N1, Analista N2 PLD, Analista Fraude, Supervisor, Auditor), conforme segregação de RBAC do DRNF Seção 3.
3. Submensagem ao usuário orienta o próximo passo de forma que não revele a causa. Varia por canal de entrega (parceiro no portal, cliente em whitelabel).
4. Exceção regulatória explícita: BC Protege+ tem orientação ao Sisbacen por exigência do próprio Banco Central. É autorização expressa em norma, não uma quebra do princípio anti tipping-off.
5. Escalações (N1 Cadastro, N2 PLD, Fraude) não são bloqueios. O usuário recebe apenas a mensagem de "Em Análise" e o caso segue internamente.

## Grupo A. Bloqueios absolutos no Step 2

Cenários que encerram a jornada imediatamente após verificação bloqueante. Mensagem única genérica; derivação posterior a mesa varia por cenário.

### PAR-ATO-01 Óbito confirmado no CPF

- Verificação: consulta interna de óbito a partir do CPF.
- Step: Step 2 KYC Básico.
- Audiência: ambos.
- Mensagem exibida: `PAR-COPY-BLOC-01`.
- Submensagem: `PAR-COPY-BLOC-02` (parceiro) ou `PAR-COPY-BLOC-03` (cliente em whitelabel).
- Mensagem interna no dossiê: Bloqueio por óbito confirmado. CPF consta como falecido na base consultada.
- Destino do fluxo: encerra jornada. Caso fechado com status `BLOCKED`.
- Fundamento regulatório: CMN 3978/2020 (vedação de relação com titular falecido) e proteção de investigações de fraude post-mortem.
- Cross-reference: DRF Parceiro Step 2 RN06, DRNF `SEG-ATR-*`.

### PAR-ATO-02 Receita Federal retorna CPF Falecido

- Verificação: consulta Receita Federal.
- Step: Step 2 KYC Básico.
- Audiência: ambos.
- Mensagem exibida: `PAR-COPY-BLOC-01`.
- Submensagem: `PAR-COPY-BLOC-02` (parceiro) ou `PAR-COPY-BLOC-03` (cliente).
- Mensagem interna no dossiê: Bloqueio por status Receita Federal igual a Titular Falecido.
- Destino do fluxo: encerra jornada. Caso fechado com status `BLOCKED`.
- Fundamento regulatório: CMN 3978/2020.
- Cross-reference: DRF Parceiro Step 2 RN07.

### PAR-ATO-03 Receita Federal retorna CPF Suspenso

- Verificação: consulta Receita Federal.
- Step: Step 2 KYC Básico.
- Audiência: ambos.
- Mensagem exibida: `PAR-COPY-BLOC-01`.
- Submensagem: `PAR-COPY-BLOC-02` (parceiro) ou `PAR-COPY-BLOC-03` (cliente).
- Mensagem interna no dossiê: Bloqueio por CPF em situação Suspensa na Receita Federal.
- Destino do fluxo: encerra jornada. Caso fechado com status `BLOCKED`.
- Fundamento regulatório: CMN 3978/2020.
- Cross-reference: DRF Parceiro Step 2 RN07.

### PAR-ATO-04 Receita Federal retorna CPF Cancelado

- Verificação: consulta Receita Federal.
- Step: Step 2 KYC Básico.
- Audiência: ambos.
- Mensagem exibida: `PAR-COPY-BLOC-01`.
- Submensagem: `PAR-COPY-BLOC-02` ou `PAR-COPY-BLOC-03`.
- Mensagem interna no dossiê: Bloqueio por CPF em situação Cancelada na Receita Federal.
- Destino do fluxo: encerra jornada. Caso fechado com status `BLOCKED`.
- Fundamento regulatório: CMN 3978/2020.
- Cross-reference: DRF Parceiro Step 2 RN07.

### PAR-ATO-05 Receita Federal retorna CPF Nulo

- Verificação: consulta Receita Federal.
- Step: Step 2 KYC Básico.
- Audiência: ambos.
- Mensagem exibida: `PAR-COPY-BLOC-01`.
- Submensagem: `PAR-COPY-BLOC-02` ou `PAR-COPY-BLOC-03`.
- Mensagem interna no dossiê: Bloqueio por CPF em situação Nula na Receita Federal.
- Destino do fluxo: encerra jornada. Caso fechado com status `BLOCKED`.
- Fundamento regulatório: CMN 3978/2020.
- Cross-reference: DRF Parceiro Step 2 RN07.

### PAR-ATO-06 Receita Federal retorna CNPJ Inapto

- Verificação: consulta Receita Federal.
- Step: Step 2 KYC Básico.
- Audiência: ambos.
- Mensagem exibida: `PAR-COPY-BLOC-01`.
- Submensagem: `PAR-COPY-BLOC-02` ou `PAR-COPY-BLOC-03`.
- Mensagem interna no dossiê: Bloqueio por CNPJ em situação Inapta na Receita Federal.
- Destino do fluxo: encerra jornada. Caso fechado com status `BLOCKED`.
- Fundamento regulatório: CMN 3978/2020.
- Cross-reference: DRF Parceiro Step 2 RN07A.

### PAR-ATO-07 Receita Federal retorna CNPJ Suspenso

- Verificação: consulta Receita Federal.
- Step: Step 2 KYC Básico.
- Audiência: ambos.
- Mensagem exibida: `PAR-COPY-BLOC-01`.
- Submensagem: `PAR-COPY-BLOC-02` ou `PAR-COPY-BLOC-03`.
- Mensagem interna no dossiê: Bloqueio por CNPJ em situação Suspensa na Receita Federal.
- Destino do fluxo: encerra jornada. Caso fechado com status `BLOCKED`.
- Fundamento regulatório: CMN 3978/2020.
- Cross-reference: DRF Parceiro Step 2 RN07A.

### PAR-ATO-08 Receita Federal retorna CNPJ Baixado

- Verificação: consulta Receita Federal.
- Step: Step 2 KYC Básico.
- Audiência: ambos.
- Mensagem exibida: `PAR-COPY-BLOC-01`.
- Submensagem: `PAR-COPY-BLOC-02` ou `PAR-COPY-BLOC-03`.
- Mensagem interna no dossiê: Bloqueio por CNPJ em situação Baixada na Receita Federal.
- Destino do fluxo: encerra jornada. Caso fechado com status `BLOCKED`.
- Fundamento regulatório: CMN 3978/2020.
- Cross-reference: DRF Parceiro Step 2 RN07A.

### PAR-ATO-09 Receita Federal retorna CNPJ Nulo

- Verificação: consulta Receita Federal.
- Step: Step 2 KYC Básico.
- Audiência: ambos.
- Mensagem exibida: `PAR-COPY-BLOC-01`.
- Submensagem: `PAR-COPY-BLOC-02` ou `PAR-COPY-BLOC-03`.
- Mensagem interna no dossiê: Bloqueio por CNPJ em situação Nula na Receita Federal.
- Destino do fluxo: encerra jornada. Caso fechado com status `BLOCKED`.
- Fundamento regulatório: CMN 3978/2020.
- Cross-reference: DRF Parceiro Step 2 RN07A.

### PAR-ATO-10 Divergência entre nome ou razão social declarado e Receita Federal

- Verificação: cruzamento entre dado informado no iframe e retorno da Receita Federal.
- Step: Step 2 KYC Básico.
- Audiência: ambos.
- Mensagem exibida: `PAR-COPY-BLOC-01`.
- Submensagem: `PAR-COPY-BLOC-02` ou `PAR-COPY-BLOC-03`.
- Mensagem interna no dossiê: Bloqueio por divergência entre valor declarado e retorno Receita Federal. Campos divergentes registrados em log.
- Destino do fluxo: encerra jornada. Caso fechado com status `BLOCKED`.
- Fundamento regulatório: CMN 3978/2020 (integridade cadastral); indicador forte de tentativa de fraude.
- Cross-reference: DRF Parceiro Step 2 RN07B.

### PAR-ATO-11 BadGuys SOCC com status Ativo

- Verificação: consulta OPERTVX-1777 (lista restritiva interna Travelex).
- Step: Step 2 KYC Básico.
- Audiência: ambos.
- Mensagem exibida: `PAR-COPY-BLOC-01`.
- Submensagem: `PAR-COPY-BLOC-02` ou `PAR-COPY-BLOC-03`.
- Mensagem interna no dossiê: Bloqueio por documento em lista BadGuys SOCC com status Ativo. Detalhes preservados (nome, tipo, data de inclusão, observação) apenas no dossiê.
- Destino do fluxo: encerra jornada. Caso fechado com status `BLOCKED`.
- Fundamento regulatório: CMN 3978/2020; política interna Travelex de vedação a contrapartes com histórico adverso.
- Cross-reference: DRF Parceiro Step 2 RN08, OPERTVX-1777.

### PAR-ATO-12 BC Protege+ com restrição de abertura de conta

- Verificação: consulta SOAP ao SRC do Banco Central via sistema JD Travelex (OPERTVX-1765, decisão D-002).
- Step: Step 2 KYC Básico.
- Audiência: ambos.
- Mensagem exibida: `PAR-COPY-BLOC-01`.
- Submensagem: variação específica autorizada pela própria regulação do Banco Central. Orientação: "Entre em contato com o Banco Central por meio do Sisbacen para liberar a abertura de conta." Texto exato a ser revisado por Travelex Compliance e cadastrado como `PAR-COPY-BLOC-04` em iteração futura do copy deck.
- Mensagem interna no dossiê: Bloqueio por restrição de abertura de conta no BC Protege+. Retorno do SRC preservado no dossiê para auditoria.
- Destino do fluxo: encerra jornada. NÃO há derivação a N1 Cadastro. Caso fechado com status `BLOCKED` e flag específica de BC Protege+.
- Fundamento regulatório: exigência direta do Banco Central via regulação do SRC. A orientação ao Sisbacen é prevista pela norma e não viola anti tipping-off.
- Cross-reference: DRF Parceiro Step 2 RN09 e RN12A, OPERTVX-1765, `registros/decisoes.md` D-002.

### PAR-ATO-13 SOCC com status Bloqueado

- Verificação: consulta OPERTVX-1776 (golden record Travelex).
- Step: Step 2 KYC Básico.
- Audiência: ambos.
- Mensagem exibida: `PAR-COPY-BLOC-01`.
- Submensagem: `PAR-COPY-BLOC-02` ou `PAR-COPY-BLOC-03`.
- Mensagem interna no dossiê: Bloqueio por status SOCC igual a Bloqueado. Histórico do bloqueio preservado no dossiê.
- Destino do fluxo: mensagem genérica ao usuário e derivação automática do caso para fila N1 Cadastro para análise adicional.
- Fundamento regulatório: CMN 3978/2020 (avaliação caso a caso de clientes previamente bloqueados).
- Cross-reference: DRF Parceiro Step 2 RN10, RN12A, OPERTVX-1776.

### PAR-ATO-14 SOCC com status Encerrado

- Verificação: consulta OPERTVX-1776.
- Step: Step 2 KYC Básico.
- Audiência: ambos.
- Mensagem exibida: `PAR-COPY-BLOC-01`.
- Submensagem: `PAR-COPY-BLOC-02` ou `PAR-COPY-BLOC-03`.
- Mensagem interna no dossiê: Bloqueio por status SOCC igual a Encerrado. Motivo original do encerramento preservado no dossiê.
- Destino do fluxo: mensagem genérica e derivação automática para N1 Cadastro, para avaliar se reabertura é cabível.
- Fundamento regulatório: CMN 3978/2020.
- Cross-reference: DRF Parceiro Step 2 RN10, RN12A, OPERTVX-1776.

## Grupo B. Situações operacionais e escalações no Step 2

### PAR-ATO-15 SOCC com status Em análise

- Verificação: consulta OPERTVX-1776.
- Step: Step 2 KYC Básico.
- Audiência: ambos.
- Mensagem exibida: específica para esta situação, distinta da genérica de bloqueio por compliance. Texto proposto: "Identificamos que já existe um cadastro em análise para este documento." A ser cadastrada como string específica em iteração futura do copy deck (candidata a `PAR-COPY-ENT-14` ou `PAR-COPY-KYC-11`, a decidir).
- Submensagem: ao parceiro, "Entre em contato com seu gestor comercial." Ao cliente em whitelabel, "Entre em contato com o estabelecimento onde você iniciou o cadastro."
- Mensagem interna no dossiê: Novo cadastro impedido por caso prévio em análise. `execution_id` do caso anterior preservado.
- Destino do fluxo: encerra a jornada atual sem novo caso. Janela de 24h proposta para reabertura após conclusão do anterior, conforme `registros/incertezas.md` J-03.
- Fundamento regulatório: não é bloqueio por compliance, é controle operacional para evitar cadastros concorrentes.
- Cross-reference: DRF Parceiro Step 2 RN11, `registros/pendencias.md` H-21, `registros/incertezas.md` J-03.

### PAR-ATO-16 Receita Federal retorna CPF Pendente de Regularização

- Verificação: consulta Receita Federal.
- Step: Step 2 KYC Básico.
- Audiência: parceiro (caso segue para mesa, usuário-cliente vê apenas Em Análise).
- Mensagem exibida: `PAR-COPY-MES-01` ("Em Análise"), não `PAR-COPY-BLOC-01`.
- Submensagem: nenhuma neste momento; parceiro acompanha status pelo portal.
- Mensagem interna no dossiê: Escalação por CPF em situação Pendente de Regularização na Receita Federal. Analista N1 avalia possibilidade de prosseguir após comprovação de regularização.
- Destino do fluxo: deriva para fila N1 Cadastro; não bloqueia automaticamente.
- Fundamento regulatório: CMN 3978/2020, aplicação de abordagem baseada em risco.
- Cross-reference: DRF Parceiro Step 2 RN07.

### PAR-ATO-17 Receita Federal retorna titular menor de 18 anos

- Verificação: data de nascimento inferida da resposta Receita Federal.
- Step: Step 2 KYC Básico.
- Audiência: parceiro.
- Mensagem exibida: `PAR-COPY-MES-01`.
- Submensagem: nenhuma.
- Mensagem interna no dossiê: Escalação por titular menor de 18 anos. N1 Cadastro avalia necessidade de representação legal ou redireciona a fluxo `kyc_minor` (incerteza J-21 sobre inclusão no MVP).
- Destino do fluxo: deriva para fila N1 Cadastro.
- Fundamento regulatório: CMN 3978/2020; Estatuto da Criança e do Adolescente.
- Cross-reference: DRF Parceiro Step 2 RN07, `registros/incertezas.md` J-21.

## Grupo C. Bloqueios e escalações no motor (Step 4)

### PAR-ATO-18 R6 confirmado em DataRuder

- Verificação: Stage 1 do motor (Blocking) consulta DataRuder (Resolução 6) retorna hit ativo.
- Step: Step 4 motor de decisão.
- Audiência: parceiro.
- Mensagem exibida: `PAR-COPY-MOT-02` ("Não Autorizado").
- Submensagem: `PAR-COPY-BLOC-02`.
- Mensagem interna no dossiê: Bloqueio por R6 confirmado. Classificado como fraude. Score final 1000, fila Fraude aciona four-eyes pós-bloqueio para auditoria.
- Destino do fluxo: encerra com status `BLOCKED` e classificação de fraude. Caso passa por fila Fraude para auditoria e registro, sem possibilidade de desbloqueio automático.
- Fundamento regulatório: Resolução 6 do Conselho Monetário Nacional sobre cadastro restritivo de envolvimento em fraude.
- Cross-reference: DRF Parceiro Step 4 Stage 1, DRNF `SEG-ATR-*`.

### PAR-ATO-19 Hit em lista de sanções internacionais (CSNU, OFAC, HMT, OFSI, UN, EU)

- Verificação: bureaux Bigdata Corp e PH3A.
- Step: Step 4 motor (Stage 1 detecta, mas não bloqueia automaticamente).
- Audiência: parceiro (usuário vê apenas Em Análise).
- Mensagem exibida: `PAR-COPY-MES-01`.
- Submensagem: nenhuma.
- Mensagem interna no dossiê: Escalação N2 PLD por hit em lista de sanções. Listas positivas registradas individualmente (CSNU, OFAC, HMT, OFSI, UN, EU). Decisão final cabe a N2 PLD com Supervisor PLD (four-eyes).
- Destino do fluxo: deriva para fila N2 PLD. Não bloqueia automaticamente.
- Fundamento regulatório: CMN 3978/2020; obrigações internacionais de sanções exigem avaliação humana antes de bloqueio.
- Cross-reference: DRF Parceiro Step 4 Stage 1, DRNF Anexo C.

## Grupo D. Decisão final (Step 5 e Step 6)

### PAR-ATO-20 BLOCK automático por score 600 ou superior

- Verificação: motor FPP finaliza Stage 2 e Stage 3 com score total na faixa de BLOCK.
- Step: Step 5 pós-decisão (direto do motor, sem passar pela mesa).
- Audiência: parceiro.
- Mensagem exibida: `PAR-COPY-MOT-02` ("Não Autorizado").
- Submensagem: `PAR-COPY-BLOC-02`.
- Mensagem interna no dossiê: BLOCK automático por score. Score final, contribuição de cada fator e versão de configuração do motor preservados conforme DRNF `AUD-LOG-*`.
- Destino do fluxo: encerra com status `NOT_AUTHORIZED`. Webhook `onboarding.rejected` emitido à Travelex.
- Fundamento regulatório: CMN 3978/2020; abordagem baseada em risco com trilha de auditoria.
- Cross-reference: DRF Parceiro Step 4, Step 5, DRNF `AUD-LOG-*`, IDD `INT-WHK-*`.

### PAR-ATO-21 Negação pela mesa (N1 Cadastro, N2 PLD ou Fraude)

- Verificação: decisão manual de analista mais aprovação em four-eyes.
- Step: Step 6 mesa; retorna a Step 5 para efetivação.
- Audiência: parceiro.
- Mensagem exibida: `PAR-COPY-MOT-02` ("Não Autorizado").
- Submensagem: `PAR-COPY-BLOC-02`.
- Mensagem interna no dossiê: Decisão de mesa registrada com identificação de analista, supervisor e justificativa textual. Kevin IA preserva narrativa para N2 PLD, quando aplicável.
- Destino do fluxo: encerra com status `NOT_AUTHORIZED`. Webhook emitido.
- Fundamento regulatório: CMN 3978/2020; four-eyes enforced em BD conforme DRNF `SEG-RBAC-005`.
- Cross-reference: DRF Parceiro Step 6, DRNF `AUD-LOG-004`.

## Grupo E. Ciclo de vida (Step 8 e Step 9)

### PAR-ATO-22 Re-KYC vencido

- Verificação: monitoramento automático do prazo de renovação (3 anos baixo, 2 anos médio, 1 ano alto ou VOSTRO).
- Step: Step 8 Re-KYC.
- Audiência: parceiro e cliente.
- Mensagem exibida ao usuário: `PAR-COPY-REK-02` ("Vencido") no portal do parceiro; ao cliente, via e-mail ou SMS da Travelex, texto a ser detalhado em iteração posterior do copy deck.
- Submensagem: CTA `PAR-COPY-REK-03` ("Iniciar atualização") no portal.
- Mensagem interna no dossiê: Re-KYC vencido em [data]. Alertas enviados em [lista de datas]. Solicitação de bloqueio de conta encaminhada à Diretoria Travelex para aprovação formal.
- Destino do fluxo: não bloqueia automaticamente. Requer aprovação da Diretoria Travelex para efetivar bloqueio. Até lá, conta permanece operacional com flag de vencimento.
- Fundamento regulatório: CMN 3978/2020 (periodicidade de atualização cadastral); BCB 277/2022.
- Cross-reference: DRF Parceiro Step 8 RN21 a RN23, `registros/pendencias.md` H-02.

### PAR-ATO-23 Encerramento compulsório

- Verificação: Compliance ou motor identifica irregularidade grave (atividade proibida, sanção, fraude confirmada, descumprimento regulatório).
- Step: Step 9 encerramento.
- Audiência: parceiro e cliente.
- Mensagem exibida: "Informamos que seu relacionamento com o Travelex Bank foi encerrado. Para mais informações, entre em contato com nosso atendimento." Candidata a string no copy deck em iteração futura, como `PAR-COPY-ENC-01` ou equivalente.
- Submensagem: nenhuma além do texto acima.
- Mensagem interna no dossiê: Encerramento compulsório por [motivo]. Aprovação N1 Cadastro e N2 PLD registradas com identificação e timestamp. Dossiê preservado por no mínimo 10 anos.
- Destino do fluxo: encerra com status `CLOSED`. Contas desativadas em SOCC, Matera e IB via endpoint único OPERTVX-ENC-01. Reativação exige novo onboarding completo.
- Fundamento regulatório: CMN 3978/2020; LGPD art. 7 para retenção mínima por obrigação legal.
- Cross-reference: DRF Encerramento RN09 a RN17, DRNF `SEG-RBAC-*`, `AUD-LOG-*`.

### PAR-ATO-24 Encerramento voluntário a pedido do cliente

- Verificação: cliente solicita encerramento via canal de atendimento (telefone, e-mail, portal do parceiro ou comercial).
- Step: Step 9 encerramento.
- Audiência: parceiro e cliente.
- Mensagem exibida: "Confirmamos o encerramento do seu relacionamento com o Travelex Bank." Texto completo a ser detalhado no copy deck em iteração futura.
- Submensagem: nenhuma.
- Mensagem interna no dossiê: Encerramento voluntário a pedido do cliente. Aprovação N1 Cadastro (ausência de operações pendentes) e N2 PLD (ausência de obrigações regulatórias pendentes) registradas.
- Destino do fluxo: encerra com status `CLOSED`, motivo "Voluntário". Se houver pendências operacionais, encerramento fica suspenso até resolução.
- Fundamento regulatório: LGPD arts. 7, 16, 18; CMN 3978/2020 para retenção posterior ao encerramento.
- Cross-reference: DRF Encerramento RN01 a RN08.

### PAR-ATO-25 Encerramento por desinteresse comercial

- Verificação: comercial Travelex ou parceiro identifica inatividade prolongada ou desalinhamento estratégico e solicita encerramento na CMP com justificativa textual obrigatória.
- Step: Step 9 encerramento.
- Audiência: parceiro e cliente.
- Mensagem exibida: "Informamos que seu relacionamento com o Travelex Bank foi encerrado por inatividade. Para reativar, entre em contato com nosso atendimento." Texto completo a ser detalhado no copy deck.
- Submensagem: nenhuma.
- Mensagem interna no dossiê: Encerramento por desinteresse comercial. Justificativa textual registrada. Aprovação N1 Cadastro (inatividade confirmada) e N2 PLD (obrigações regulatórias) registradas.
- Destino do fluxo: encerra com status `CLOSED`, motivo "Desinteresse comercial". Critério exato de inatividade pendente (proposta 12 meses), ver `registros/pendencias.md`.
- Fundamento regulatório: LGPD art. 15 (liberdade de término de tratamento); CMN 3978/2020 (retenção).
- Cross-reference: DRF Encerramento RN18 a RN25, `registros/pendencias.md` H-08.

## Consistência e governança

1. Qualquer alteração nos textos (mensagens ao usuário e submensagens) exige revisão de Travelex Compliance antes de entrar em produção. Mudanças no dossiê interno exigem revisão adicional de Auditoria.
2. Strings genéricas reutilizadas (`PAR-COPY-BLOC-01`, `PAR-COPY-BLOC-02`, `PAR-COPY-BLOC-03`, `PAR-COPY-MES-01`, `PAR-COPY-MOT-02`) são centralizadas em `copy_deck.json` para garantir que uma correção em um ponto se propague para todos os cenários que usam a mesma string.
3. Para os cenários com strings específicas ainda não cadastradas no copy deck (BC Protege Sisbacen, SOCC Em análise, Encerramentos), as redações exatas serão revisadas bilateralmente com Travelex Compliance e cadastradas em versão 0.2 deste arquivo e do copy deck simultaneamente.
4. Tradução para en-US e es segue o mesmo calendário do copy deck.
5. Cada mudança na redação ao usuário final precisa ser refletida no `_history` do copy deck e no "Histórico de alterações" deste arquivo, mantendo trilha paralela auditável.
