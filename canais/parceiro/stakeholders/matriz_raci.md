# Matriz RACI: Canal Parceiro

Onboarding Travelex Bank sobre plataforma Guardline.

Mapeia responsabilidades por artefato do canal Parceiro e pelos eixos globais que o afetam. Explicita quem produz, quem aprova, quem é consultado e quem é informado. Complementa `plano_aprovacao.md`, que sequencia as aprovações no tempo.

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
0.1|2026-04-17|Guardline|Versão inicial. RACI para os 9 artefatos do canal Parceiro e referência aos eixos globais (DRF, DRNF, IDD, registros) que o afetam.

## Convenção RACI

- R (Responsável): quem executa o trabalho, produz o artefato ou coordena a execução. Pode haver mais de um R quando o trabalho é compartilhado, desde que a divisão seja explícita.
- A (Aprovador): quem tem autoridade final de aceitação. Em geral, um e somente um A por artefato. Aprovação é o ato formal que muda o Estado para Homologado, conforme MANIFESTO §IV.4.
- C (Consultado): quem dá insumo antes da decisão, em via de mão dupla. Consulta é obrigatória antes da aprovação.
- I (Informado): quem recebe comunicação da decisão após o fato, em via de mão única.

Célula vazia significa sem papel formal para aquele artefato.

## Stakeholders

Identificação|Descrição
---|---
GL Produto|Guardline Produto. Dono da execução do canal e da coordenação com a Travelex.
GL Eng|Guardline Engenharia. Viabilidade técnica, implementação, testes.
GL Compliance|Guardline Compliance interno. Consultoria sobre aplicação de normas e boas práticas.
TVX Produto|Travelex Produto. Contraparte principal; aprovador funcional.
TVX Compliance|Travelex Compliance e PLD. Anti tipping-off, governança do motor, atividades ABR.
TVX Comercial|Travelex Comercial. Gestores do relacionamento com parceiros.
TVX Legal|Travelex Jurídico. Contrato-tipo com parceiros, responsabilidades, LGPD.
TVX Eng|Travelex Engenharia. APIs internas, integração com SOCC, Matera, Change e BC Protege via JD.
TVX Marketing|Travelex Marketing e Comunicação. Tom de voz, consistência de marca.
Parceiros|Representantes de parceiros piloto. Viabilidade operacional e experiência.

## Matriz de artefatos do canal Parceiro

Artefato|GL Produto|GL Eng|GL Compliance|TVX Produto|TVX Compliance|TVX Comercial|TVX Legal|TVX Eng|TVX Marketing|Parceiros
---|---|---|---|---|---|---|---|---|---|---
`01_one_pager.md`|R|I||A|C|C|C||I|I
`02_persona_e_journey_map.md`|R|I||A|I|C|I|I||C
`03_gaps_a_validar.md`|R|C||A|C|C|C|C||
`04_scope_creep_gap.md`|R|C||A|C||C|C||
`copy/copy_deck.json`|R|I|C|A|C|I|I||C|
`copy/matriz_anti_tipping_off.md`|R|I|R|I|A|I|C||I|
`design/whitelabel_customabilidade.md`|R|C||A||C|I|C||C
`stakeholders/matriz_raci.md`|R|I||A||I|C|I||
`stakeholders/plano_aprovacao.md`|R|I||A||I|C|I||

## Matriz de artefatos globais com impacto neste canal

Artefatos que não vivem em `canais/parceiro/` mas afetam diretamente a jornada do canal. O detalhamento dos revisores já consta em MANIFESTO §II.1; esta tabela é mapping resumido para o canal.

Artefato global|GL Produto|GL Eng|GL Compliance|TVX Produto|TVX Compliance|TVX Comercial|TVX Legal|TVX Eng|TVX Marketing|Parceiros
---|---|---|---|---|---|---|---|---|---|---
`drnf/` (corpo)|R|C|C|I|A|I|C|C||
`drnf/` anexos H, I, J, K (registros)|R|C|C|C|C|I|I|I||
`idd/` (4 arquivos)|R|R|C|I|C|I|I|A||
`drf/` (planejado)|R|C|C|A|C|C|C|C|C|
`registros/pendencias.md`|R|I||C|C|I|I|I||
`registros/contradicoes.md`|R|I||C|C|I|I|I||
`registros/incertezas.md`|R|I||C|C|I|I|I||
`registros/aprofundamentos.md`|R|I||C|C|I|I|I||
`registros/decisoes.md`|R|I|I|C|C|I|C|I||

## Regras de uso da matriz

1. Um artefato não avança para o estado Homologado sem a assinatura registrada do A. A assinatura vai para o "Histórico de alterações" do próprio artefato e espelhada em `plano_aprovacao.md`.
2. Quando houver dois R (como em `matriz_anti_tipping_off.md`), a divisão de tarefas fica documentada no próprio artefato. No caso citado: Guardline Produto escreve a matriz de cenários; Guardline Compliance valida alinhamento regulatório antes de submeter a Travelex Compliance.
3. O C é consultivo mas vinculante no sentido de ciclo: não é permitido seguir para A sem ter registrado a consulta. O artefato deve mostrar em seu histórico que os C foram consultados.
4. O I é informativo. Não há voto nem veto. Existe para manter stakeholders cientes de decisões que afetam seu contexto (ex: `GL Eng` informado sobre decisões de copy para poder prever impacto em implementação).
5. Conflito entre C e R (consultado discorda do responsável): escala para o A. O A decide; o conflito fica registrado como pendência em `registros/pendencias.md` ou como contradição em `registros/contradicoes.md`, conforme natureza.

## Como atualizar esta matriz

- Inclusão de novo stakeholder: adiciona coluna na matriz, revalida papéis existentes, descreve o stakeholder em §Stakeholders.
- Inclusão de novo artefato: adiciona linha; a matriz acompanha o catálogo de MANIFESTO §II.3 e §II.4.
- Mudança de papel (ex: TVX Marketing passa de I para C no copy deck): registrar no "Histórico de alterações" com data e justificativa. Alteração material exige aprovação de GL Produto e TVX Produto.

## Restrições conhecidas

- `GL Compliance` aparece sem compromisso definido para a maioria dos artefatos deste canal. Isso reflete o modelo atual (Travelex é a controladora sob LGPD; Guardline é operadora). Em artefatos com interface regulatória direta (`copy/matriz_anti_tipping_off.md`, DRNF), GL Compliance atua em posição de consulta ou corresponsabilidade de produção.
- `Parceiros` aparece pontualmente como C em artefatos de UX (persona, whitelabel) e em `01_one_pager.md` como I. Não têm papel formal em DRNF ou IDD. Isso está em linha com o modelo B2B2C, onde o parceiro é usuário-fim operacional, não stakeholder de produto ou engenharia.
- TVX Marketing aparece com peso pequeno. Revisar em versões futuras se marca e tom de voz exigirem maior participação no copy deck e no journey map.
