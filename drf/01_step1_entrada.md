# DRF 1. Step 1, Entrada

Projeto de Onboarding Travelex Bank sobre plataforma Guardline.

Primeiro step do pipeline. Trata da entrada do usuário (cliente, parceiro ou comercial) no fluxo de onboarding, da tipificação e contextualização do caso, da geração de sessão e do acesso ao iframe ou ao link whitelabel. Não executa verificações de compliance; isso ocorre no Step 2.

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
0.1|2026-04-17|Guardline|Versão inicial. 5 regras universais, 9 regras Parceiro, 5 regras B2C, 4 regras Comercial. 5 critérios de aceite universais e 9 canal-específicos.

## Resumo do step

O usuário entra no fluxo de onboarding pelo ponto de contato do seu canal (Portal Parceiro, site Travelex ou CMP Guardline). O sistema tipifica o caso, cria sessão, associa-o ao canal de origem e habilita o iframe ou o link whitelabel, conforme modo selecionado. Nenhuma consulta bloqueante a bureaux ocorre neste step.

## Objetivos

- Garantir entrada autenticada e contextualizada no fluxo.
- Associar corretamente o caso ao canal de origem (B2C, Comercial ou Parceiro) e, no caso do Parceiro, ao CNPJ do parceiro e aos comerciais vinculados.
- Habilitar sessão com validade e auto-save adequados à duração prevista do preenchimento.
- Disponibilizar modo de cadastro adequado ao canal (iframe, link whitelabel ou acesso direto à CMP).

## Pré-requisitos

- Instância single-tenant Travelex provisionada conforme DRNF `ARQ-TNT-*`.
- No caso do Parceiro: parceiro cadastrado no SOCC e associado a um comercial Travelex, consulta disponível via OPERTVX-1761.
- No caso do B2C: site Travelex operacional com função de tipificação de cliente anterior ao embed do iframe.
- No caso do Comercial: comercial autenticado na CMP Guardline com papel autorizado.

## Regras universais

### DRF-RN-1-01 Sessão de 24 horas com auto-save

- Aplicabilidade: Todos.
- Enunciado: a sessão de onboarding DEVE ter validade de 24 horas a partir da abertura do iframe ou da entrada no fluxo, com auto-save contínuo a cada alteração de campo submetida.
- Cross-reference: DRNF `INT-IFR-*`, `SEG-TKN-*`.

### DRF-RN-1-02 Timeout de inatividade de 15 minutos

- Aplicabilidade: Todos.
- Enunciado: a sessão DEVE encerrar por inatividade após 15 minutos sem interação do usuário. O caso é marcado como `tipo_cadastro = RETOMADA` (status SOCC Parcial) e pode ser retomado no próximo acesso, conforme Step 2.
- Cross-reference: DRNF `SEG-TKN-*`.

### DRF-RN-1-03 Associação automática do caso ao canal de origem

- Aplicabilidade: Todos.
- Enunciado: todo caso aberto DEVE carregar o canal de origem (`B2C`, `COM` ou `PAR`) de forma automática, não editável pelo usuário. Essa informação é usada para roteamento, visibilidade e segregação ao longo do pipeline.
- Cross-reference: DRNF `AUD-LOG-*`, IDD `INT-TRC-*`.

### DRF-RN-1-04 Identificação ponta a ponta do caso

- Aplicabilidade: Todos.
- Enunciado: cada caso novo recebe um `execution_id` único gerado pela Guardline, usado em todas as chamadas de API, eventos e logs a partir da entrada no fluxo. O `trace_id` acompanha toda a jornada e é propagado a sistemas Travelex e a bureaux.
- Cross-reference: DRNF `INT-TRC-*`.

### DRF-RN-1-05 Bloqueio de novo caso para documento em estado impeditivo

- Aplicabilidade: Todos.
- Enunciado: documento em status SOCC Bloqueado, Encerrado ou Em análise NÃO DEVE permitir abertura de novo caso. Mensagem genérica é exibida ao usuário, conforme matriz anti tipping-off. Detalhamento do comportamento por tipo de status no Step 2.
- Cross-reference: `canais/<canal>/copy/matriz_anti_tipping_off.md` (PAR-ATO-13, PAR-ATO-14, PAR-ATO-15).

## Regras do canal Parceiro

### PAR-RN-1-01 Entrada pelo Portal do Parceiro

- Aplicabilidade: Parceiro.
- Enunciado: o parceiro DEVE acessar o fluxo pelo Portal do Parceiro mantido pela Travelex, com autenticação própria. O Portal é o único ponto de entrada para o canal Parceiro.
- Cross-reference: IDD `EP-GL-*` (API Status), DRNF `SEG-MTLS-*`.

### PAR-RN-1-02 Dois modos de cadastro

- Aplicabilidade: Parceiro.
- Enunciado: o parceiro PODE selecionar entre dois modos ao iniciar um novo cadastro: iframe direto, em que o parceiro preenche pelo Portal sem biometria do cliente, ou link whitelabel, em que o cliente preenche sozinho em seu próprio dispositivo com biometria facial obrigatória.
- Cross-reference: `canais/parceiro/design/whitelabel_customabilidade.md`.

### PAR-RN-1-03 Link whitelabel com validade configurável

- Aplicabilidade: Parceiro.
- Enunciado: o link whitelabel DEVE ter validade configurável, com valor padrão de 72 horas a partir do envio. Após expirado, o link é invalidado e não pode ser reutilizado. Comportamento em caso de reenvio ao mesmo cliente pendente de definição, ver `canais/parceiro/03_gaps_a_validar.md` GAP-003.
- Cross-reference: IDD `RF-PTL-002`.

### PAR-RN-1-04 Segregação de visibilidade por carteira do parceiro

- Aplicabilidade: Parceiro.
- Enunciado: o parceiro DEVE ver apenas casos cujo CNPJ do parceiro na consulta SOCC coincida com o seu próprio. A segregação é aplicada em toda consulta de listagem e detalhe, via filtro na API de status (RF-PTL-003).
- Cross-reference: IDD `EP-GL-*` (API Status), `registros/pendencias.md` (requisito candidato `SEG-SEG-001` no DRNF).

### PAR-RN-1-05 Painel com últimos cadastros

- Aplicabilidade: Parceiro.
- Enunciado: o Portal DEVE exibir ao parceiro autenticado os três últimos cadastros realizados por ele, com nome do cliente, data de submissão e status externo canônico conforme §Apresentação.
- Cross-reference: IDD `RF-PTL-003`.

### PAR-RN-1-06 Associação automática parceiro-comerciais

- Aplicabilidade: Parceiro.
- Enunciado: ao abrir iframe ou gerar link whitelabel, o sistema DEVE consultar OPERTVX-1761 para associar automaticamente o parceiro aos comerciais Travelex vinculados. Esta associação é transparente ao parceiro (não visível no Portal) e é usada para roteamento e segregação na CMP.
- Cross-reference: IDD `EP-TVX-017`, OPERTVX-1761, `registros/incertezas.md` `IDD-EPT-TVX-OPEN-003`.

### PAR-RN-1-07 Contexto enviado ao iframe

- Aplicabilidade: Parceiro.
- Enunciado: ao abrir o iframe, o Portal DEVE enviar à Guardline o contexto mínimo contendo `partnerId` (CNPJ do parceiro), `partnerName`, `actionType` (`NEW` ou `UPDATE`), `clientDocumentId` (apenas quando `UPDATE`) e `sessionToken`. Contextos adicionais são regidos pelo contrato da API Guardline.
- Cross-reference: IDD `EP-GL-001`, DRNF `INT-IFR-*`.

### PAR-RN-1-08 Busca de cliente para atualização

- Aplicabilidade: Parceiro.
- Enunciado: ao optar por atualização cadastral, o parceiro DEVE poder buscar cliente existente por CPF, CNPJ ou nome (mínimo 3 caracteres). Resultados DEVEM incluir apenas clientes vinculados ao CNPJ do parceiro (PAR-RN-1-04).
- Cross-reference: IDD `RF-PTL-003`.

### PAR-RN-1-09 Comercial Travelex como co-responsável no modelo B2B2C

- Aplicabilidade: Parceiro.
- Enunciado: no canal Parceiro, o comercial Travelex vinculado ao parceiro DEVE ter acesso aos casos do parceiro via CMP Guardline, conforme COM-RN-1-*. O parceiro não tem acesso à CMP.
- Cross-reference: DRF Comercial, seção Comercial deste step.

## Regras do canal B2C

### B2C-RN-1-01 Entrada pelo site Travelex

- Aplicabilidade: B2C.
- Enunciado: o cliente B2C DEVE acessar o fluxo pelo site Travelex Bank, sem autenticação prévia. Não há painel de acompanhamento; todo o relacionamento ocorre via iframe e comunicação por e-mail ou SMS.
- Cross-reference: DRNF `DEP-OPR-005`.

### B2C-RN-1-02 Tipificação do cliente antes do iframe

- Aplicabilidade: B2C.
- Enunciado: o site Travelex DEVE tipificar o cliente antes de invocar o iframe Guardline, classificando-o em uma das quatro categorias: `PF_BR` (PF Residente), `PJ_NAC` (PJ Nacional), `PF_EST` (PF Não Residente), `PJ_EST` (PJ Estrangeira).
- Cross-reference: `drf/00_apresentacao.md` §Perfis de cliente.

### B2C-RN-1-03 Biometria facial obrigatória

- Aplicabilidade: B2C.
- Enunciado: todo cadastro B2C DEVE incluir biometria facial com Liveness, Antispoof e Facematch. Não há modo sem biometria neste canal.
- Cross-reference: DRNF `SEG-DVC-*`.

### B2C-RN-1-04 Retomada de cadastro abandonado

- Aplicabilidade: B2C.
- Enunciado: quando o cliente abandona o cadastro antes da submissão final, o sistema DEVE disparar comunicação de retomada (e-mail ou WhatsApp) após intervalo configurável. O disparo é operado pela Travelex, que consome webhook da Guardline.
- Cross-reference: IDD `INT-WHK-*`, DRNF `DEP-OPR-005`.

### B2C-RN-1-05 Fluxo de menor de idade com representante legal

- Aplicabilidade: B2C.
- Enunciado: quando o cliente é menor de idade (fluxo `kyc_minor`), o representante legal DEVE ser cadastrado paralelamente em módulo dedicado, com biometria própria. Inclusão do fluxo no MVP está sob validação, ver `registros/incertezas.md` J-21.
- Cross-reference: `registros/incertezas.md` J-21.

## Regras do canal Comercial

### COM-RN-1-01 Acesso direto à CMP

- Aplicabilidade: Comercial.
- Enunciado: o comercial Travelex DEVE acessar os cadastros pela CMP Guardline diretamente, autenticado com papel autorizado, sem passar por Portal Parceiro ou site Travelex.
- Cross-reference: DRNF `SEG-RBAC-*`, `SEG-MFA-*`.

### COM-RN-1-02 Fila ativa do comercial

- Aplicabilidade: Comercial.
- Enunciado: a CMP DEVE exibir ao comercial autenticado a fila ativa com todos os casos vinculados aos parceiros do seu portfólio, incluindo cadastros em andamento, casos com pendência e alertas de Re-KYC.
- Cross-reference: IDD `EP-GL-*` (API interna CMP).

### COM-RN-1-03 Cadastro pelo comercial, sem iframe

- Aplicabilidade: Comercial.
- Enunciado: o comercial PODE iniciar novo cadastro ou atualização na CMP, preenchendo os dados diretamente em formulário nativo da CMP. Não há iframe embedado neste modo. Biometria NÃO é executada, pois o cliente não está presente no momento do cadastro.
- Cross-reference: DRNF `SEG-DVC-*`.

### COM-RN-1-04 Segregação por portfólio do comercial

- Aplicabilidade: Comercial.
- Enunciado: o comercial DEVE ver apenas casos dos parceiros do seu próprio portfólio, com segregação aplicada via consulta OPERTVX-1761 e papel atribuído na CMP.
- Cross-reference: DRNF `SEG-RBAC-*`, IDD `EP-TVX-017`.

## Critérios de aceite universais

### DRF-CA-1-01 Sessão de 24 horas

- Aplicabilidade: Todos.
- Dado que um caso seja aberto, quando 24 horas transcorrerem a partir da abertura, então a sessão DEVE expirar e o caso DEVE ser marcado para retomada (tipo_cadastro `RETOMADA` no próximo acesso).

### DRF-CA-1-02 Timeout de inatividade

- Aplicabilidade: Todos.
- Dado que um usuário esteja em sessão ativa, quando transcorrerem 15 minutos sem interação com qualquer campo, então a sessão DEVE expirar. Dados preenchidos até o último auto-save DEVEM ser preservados.

### DRF-CA-1-03 Associação ao canal de origem

- Aplicabilidade: Todos.
- Dado que um caso seja criado, quando o sistema persistir o caso, então o canal de origem DEVE ser gravado como `B2C`, `COM` ou `PAR`, não editável pelo usuário.

### DRF-CA-1-04 Identificação ponta a ponta

- Aplicabilidade: Todos.
- Dado que um caso seja criado, quando o sistema responder ao Portal ou site, então um `execution_id` único DEVE ser retornado e usado em todas as chamadas subsequentes do mesmo caso.

### DRF-CA-1-05 Impedimento de novo caso em documento bloqueado

- Aplicabilidade: Todos.
- Dado que o documento informado já conste no SOCC com status Bloqueado, Encerrado ou Em análise, quando o usuário tentar abrir novo caso, então o sistema DEVE exibir mensagem genérica e não DEVE criar caso novo. Detalhes do comportamento e derivação para mesa estão no Step 2 e na matriz anti tipping-off.

## Critérios de aceite do canal Parceiro

### PAR-CA-1-01 Painel com três últimos cadastros

- Aplicabilidade: Parceiro.
- Dado que o parceiro faça login no Portal, quando o painel for carregado, então os três últimos cadastros do próprio CNPJ DEVEM ser exibidos com nome do cliente, data e status canônico.

### PAR-CA-1-02 Seleção de modo whitelabel

- Aplicabilidade: Parceiro.
- Dado que o parceiro selecione Novo Cadastro e, em seguida, o modo link whitelabel, quando confirmar os dados de envio (e-mail ou telefone do cliente), então o link DEVE ser gerado com validade de 72 horas e enviado ao cliente. O caso DEVE aparecer no painel com status Aguardando cliente.

### PAR-CA-1-03 Seleção de modo iframe

- Aplicabilidade: Parceiro.
- Dado que o parceiro selecione Novo Cadastro e, em seguida, o modo iframe direto, quando o iframe for carregado, então o contexto DEVE conter `partnerId`, `partnerName`, `actionType = NEW` e `sessionToken` válido; sessão DEVE ser de 24h com auto-save ativo.

### PAR-CA-1-04 Atualização cadastral com dados pré-preenchidos

- Aplicabilidade: Parceiro.
- Dado que o parceiro busque cliente existente por CPF, CNPJ ou nome, quando selecionar o cliente na lista de resultados, então o iframe DEVE abrir em modo UPDATE com dados pré-preenchidos vindos do SOCC.

### PAR-CA-1-05 Segregação por carteira na busca

- Aplicabilidade: Parceiro.
- Dado que o parceiro busque por nome ou documento, quando a lista de resultados for apresentada, então DEVE conter apenas clientes cujo cadastro no SOCC esteja vinculado ao CNPJ do parceiro.

## Critérios de aceite do canal B2C

### B2C-CA-1-01 Tipificação prévia

- Aplicabilidade: B2C.
- Dado que o cliente acesse o site Travelex e inicie o fluxo, quando a tipificação for concluída, então o iframe DEVE ser aberto já no fluxo correspondente ao tipo (PF residente, PJ nacional, PF não residente ou PJ estrangeira).

### B2C-CA-1-02 Biometria obrigatória ativa

- Aplicabilidade: B2C.
- Dado que o cliente inicie o fluxo B2C, quando chegar ao momento previsto no Step 3, então a biometria facial DEVE ser obrigatória para prosseguir.

### B2C-CA-1-03 Retomada de carrinho abandonado

- Aplicabilidade: B2C.
- Dado que o cliente abandone o cadastro por intervalo superior ao configurado, quando o intervalo expirar, então a Travelex DEVE disparar comunicação de retomada por e-mail ou WhatsApp com link para continuar.

## Critérios de aceite do canal Comercial

### COM-CA-1-01 Fila ativa do portfólio

- Aplicabilidade: Comercial.
- Dado que o comercial faça login na CMP, quando a fila ativa for carregada, então a lista DEVE conter apenas casos dos parceiros do seu portfólio, com indicação de cadastros em andamento, pendências e alertas de Re-KYC.

## Saída do step

Ao final do Step 1:

- Caso criado com `execution_id` único, canal de origem associado, sessão ativa.
- No caso Parceiro (modo iframe) e Comercial: fluxo prossegue imediatamente para Step 2 no mesmo usuário-operador.
- No caso Parceiro (modo whitelabel): fluxo prossegue para Step 2 somente após o cliente acessar o link.
- No caso B2C: fluxo prossegue para Step 2 logo após tipificação e abertura do iframe.

## Cross-references

- DRNF: `ARQ-TNT-*`, `SEG-TKN-*`, `SEG-MFA-*`, `SEG-RBAC-*`, `SEG-MTLS-*`, `SEG-DVC-*`, `INT-IFR-*`, `INT-TRC-*`, `AUD-LOG-*`, `DEP-OPR-005`.
- IDD: `EP-GL-001`, `EP-TVX-017` (OPERTVX-1761), `RF-PTL-002`, `RF-PTL-003`, `INT-WHK-*`.
- Registros: `registros/incertezas.md` `IDD-EPT-TVX-OPEN-003` (necessidade real de exposição da OPERTVX-1761 como API), `registros/incertezas.md` J-21 (fluxo menor no MVP).
- Canais: `canais/parceiro/01_one_pager.md`, `canais/parceiro/02_persona_e_journey_map.md`, `canais/parceiro/design/whitelabel_customabilidade.md`, `canais/parceiro/copy/copy_deck.json` (IDs ENT, para strings visíveis neste step), `canais/parceiro/03_gaps_a_validar.md` GAP-003 (reuso de link whitelabel).
