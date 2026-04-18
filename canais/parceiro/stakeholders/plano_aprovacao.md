# Plano de aprovação: Canal Parceiro

Onboarding Travelex Bank sobre plataforma Guardline.

Sequência formal de aprovações dos artefatos do canal Parceiro ao longo do ciclo de vida documental. Detalha pré-requisitos, ordem de encadeamento, critérios de transição entre estados (Proposto, Em Revisão, Homologado, Bloqueado), protocolo de assinatura e tratamento de impasse. Complementa `matriz_raci.md`, que define quem aprova o quê, e o MANIFESTO §IV, que define a semântica dos estados.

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
0.1|2026-04-17|Guardline|Versão inicial. Define três ondas de aprovação por dependência lógica, critérios de transição e protocolo de assinatura.

## Escopo

Este plano coordena a progressão dos artefatos do canal Parceiro e dos eixos globais que o afetam, do estado Proposto ao estado Homologado. Não estabelece datas; a agenda é acordada separadamente pelas partes. O que o plano fixa é a ordem lógica, os pré-requisitos e os critérios.

Artefatos referenciados:

- Do canal Parceiro: `01_one_pager.md`, `02_persona_e_journey_map.md`, `03_gaps_a_validar.md`, `04_scope_creep_gap.md`, `copy/copy_deck.json`, `copy/matriz_anti_tipping_off.md`, `design/whitelabel_customabilidade.md`, `stakeholders/matriz_raci.md`, `stakeholders/plano_aprovacao.md`.
- Globais com impacto direto: `drf/`, `drnf/` delta Parceiro, `idd/` Parceiro, `registros/`.

## Pré-requisitos

Antes de qualquer artefato do canal entrar em ciclo de aprovação, o seguinte DEVE estar em pé:

- MANIFESTO do projeto aprovado ao menos como Proposto bilateralmente, garantindo convenções comuns.
- RACI (`matriz_raci.md`) aprovado ao menos como Proposto, para que as partes saibam seu papel.
- Lista de stakeholders nomeada, com pontos de contato e e-mails oficiais para aprovação registrável.

## Ondas de aprovação

A aprovação não ocorre toda de uma vez. A organização por ondas reflete dependência natural entre artefatos: o que vem antes habilita o que vem depois.

### Onda 1. Estratégica

Aprova o entendimento compartilhado de escopo e direção do canal. Sem essa onda, discussões funcionais e técnicas ocorrem sobre premissas instáveis.

Artefatos nesta onda:

- `01_one_pager.md`
- `02_persona_e_journey_map.md`
- `stakeholders/matriz_raci.md`
- `stakeholders/plano_aprovacao.md` (este arquivo)

Aprovador primário: Travelex Produto, com ciência da Travelex Diretoria.

Saída: os quatro artefatos em estado Em Revisão ou Homologado, constituindo a base estratégica do canal.

### Onda 2. Funcional, não funcional e integração

Aprova o contrato operacional do canal. Define o que o sistema faz, como se comporta e como conversa internamente.

Artefatos nesta onda:

- `drf/` global (versão Guardline consolidada, aplicabilidade Parceiro incluída).
- `drnf/` delta Parceiro, requisitos específicos B2B2C incluídos na base global do DRNF.
- `idd/` Parceiro, sequências `S_PAR_*` adicionadas ao IDD base.
- `03_gaps_a_validar.md` em estado Em Revisão, com resposta Travelex para cada `GAP-*`.
- `04_scope_creep_gap.md` em estado Em Revisão, com disposição Travelex para cada `ESC-*`.

Aprovadores por subeixo:

- DRF: Travelex Produto, com consulta a Travelex Compliance e Travelex Comercial.
- DRNF: Travelex Compliance e PLD, com consulta a Travelex Segurança.
- IDD: Travelex Engenharia, com consulta a Guardline Engenharia.
- Gaps e scope issues: tratados em reuniões bilaterais dedicadas; cada item fechado migra para `registros/decisoes.md` com `D-NNN`.

Pré-requisito: Onda 1 em Em Revisão ou Homologado.

Saída: base contratual técnica do canal estabelecida.

### Onda 3. Conteúdo regulatório e customização

Aprova o que o usuário final vê, ouve e pode configurar.

Artefatos nesta onda:

- `copy/copy_deck.json`
- `copy/matriz_anti_tipping_off.md`
- `design/whitelabel_customabilidade.md`

Aprovadores:

- Copy deck: Travelex Produto com consulta a Travelex Marketing e Travelex Compliance (strings com sensibilidade regulatória).
- Matriz anti tipping-off: Travelex Compliance e PLD com consulta a Travelex Legal.
- Whitelabel customabilidade: Travelex Produto com consulta a Travelex Comercial e parceiros piloto.

Pré-requisito: Onda 2 em Em Revisão, para que as regras de negócio e sequências tenham sido estabilizadas.

Saída: pacote pronto para assinatura contratual com parceiros piloto.

## Fluxo de transição de estados

O artefato percorre os estados definidos em MANIFESTO §IV.4, seguindo o grafo abaixo.

```text
          [rascunho interno Guardline]
                        |
                        v
                  (Proposto)
                        |
            revisão bilateral iniciada
                        |
                        v
                 (Em Revisão)
                        |
                 aceitação formal
                        |
                        v
                 (Homologado)
                        |
                 mudança material posterior
                        |
                        v
        retorna a (Em Revisão) com bump de versão
```

O estado Bloqueado é ortogonal: pode ser aplicado a qualquer artefato quando dependência externa impedir progresso. Exemplo: artefato em Em Revisão pode ficar Em Revisão, Bloqueado enquanto aguarda a resposta de um `GAP-*`.

## Critérios de transição

### De Proposto para Em Revisão

Critérios:

- Artefato atinge completude mínima (conteúdo total previsto presente, mesmo que preliminar).
- Referências cruzadas básicas formalizadas (MANIFESTO §VI, itens declarados em `_meta` ou cabeçalho).
- Dono primário (GL Produto ou GL Engenharia) assina no "Histórico de alterações" a entrada da versão.
- Revisores do RACI são notificados formalmente e recebem o artefato para avaliação.

### De Em Revisão para Homologado

Critérios:

- Todos os consultados (C) formalizaram parecer, registrado em `_history` do próprio artefato ou em ata vinculada.
- Aprovador (A) assina no histórico com data, nome e meio (e-mail, commit assinado ou equivalente).
- Nenhum gap (`GAP-*`) ou item de registros ligado ao artefato permanece em estado Aberto sem proposta interina formalizada.
- Versão do artefato sobe para 1.0, conforme MANIFESTO §IV.1.
- Status atualizado no próprio artefato e na tabela de maturidade do MANIFESTO §VII.

### De Homologado de volta para Em Revisão

Critérios:

- Mudança material identificada: nova regra de negócio, mudança contratual, correção de erro de fundo.
- Proposta formal aberta como nova versão minor (1.0 → 1.1 para Em Revisão) ou major (1.0 → 2.0 para breaking change), conforme MANIFESTO §IV.2.
- Aprovador original é notificado e inicia novo ciclo.

### Para Bloqueado (em qualquer estado)

Critérios:

- Dependência externa identificada impede avanço (gap aberto, ticket Jira vazio, decisão interna Travelex pendente).
- Dependência documentada com ID rastreável (`GAP-*`, `H-*`, ticket OPERTVX) no campo "Bloqueios" da tabela de maturidade do MANIFESTO §VII.
- Ao resolver a dependência, o artefato retorna ao estado anterior (Proposto, Em Revisão ou Homologado) e o marcador Bloqueado é retirado.

## Protocolo de assinatura

Aprovação formal exige rastro verificável. Formas aceitas, em ordem de preferência:

1. Commit no repositório feito pelo aprovador, com alteração de Status no artefato e entrada no "Histórico de alterações" assinada com nome completo e data. Esta é a forma preferida quando o aprovador tem acesso ao repositório.
2. E-mail formal do aprovador ao dono primário do artefato confirmando o aceite, com referência à versão exata aprovada. O dono primário registra o commit em nome do aprovador, copiando o texto do e-mail no "Histórico de alterações".
3. Ata de reunião bilateral assinada, incluindo decisão específica sobre o artefato. Ata anexada no repositório em anexo documental (futuro `stakeholders/atas/` quando houver material).

Aprovações em chat, mensagens informais ou reuniões sem ata não contam.

## Tratamento de impasse

Quando C e R discordam, ou quando dois C discordam entre si, ou quando A não alcança decisão:

1. O item em disputa é extraído do artefato em Em Revisão e registrado como pendência em `registros/pendencias.md` ou contradição em `registros/contradicoes.md`, conforme natureza.
2. O artefato prossegue para Homologado sem o item em disputa, se o restante for aceitável e independente.
3. O item em disputa segue o fluxo normal de pendência até resolução, quando migra para `registros/decisoes.md` e o artefato é atualizado em nova versão.

Impasses estratégicos, que impedem toda a evolução do artefato, escalam para:

- Dono primário (GL Produto) e Aprovador (Travelex Produto) em reunião dedicada.
- Se não resolvido, escalam para Travelex Diretoria e Guardline Diretoria.

## Reuniões recomendadas

Mínimo operacional para conduzir o plano:

- Revisão bilateral mensal, agenda fixa, cobrindo: status de cada artefato, gaps abertos, itens para homologação.
- Ata publicada em 48 horas úteis após a reunião, com referência aos artefatos discutidos e aos IDs (`GAP-*`, `D-*`, etc.).

Reuniões extraordinárias: convocadas quando artefato crítico trava por mais de 15 dias úteis em Em Revisão, ou quando novo escopo aparece (ticket Jira novo, mudança regulatória).

## Estado atual do plano

Em 2026-04-17, todos os artefatos do canal Parceiro estão em Proposto. Aprovação Onda 1 é o gatilho para iniciar o ciclo bilateral. Atualização do estado será refletida em MANIFESTO §VII e neste arquivo na mesma cadência.

## Observações

- A sequência em ondas não é rígida. Artefatos da Onda 3 podem ser iniciados em paralelo com a Onda 2, desde que as decisões da Onda 2 não invalidem o trabalho. Exemplo prático: copy deck pode começar a ser preenchido enquanto o DRF ainda está em Em Revisão, com nota explícita de que strings dependentes de regra em disputa ficam provisórias.
- Parceiros piloto entram como consultados apenas nos artefatos de UX (`02_persona_e_journey_map.md`, `design/whitelabel_customabilidade.md`). Não são aprovadores; sua participação é de insumo.
- Este plano é vivo. Versão 1.0 do plano acontece quando a Onda 1 é homologada bilateralmente.
