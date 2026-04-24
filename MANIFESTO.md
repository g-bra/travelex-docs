# Manifesto do projeto

## Onboarding Travelex Bank sobre plataforma Guardline

Este manifesto é o controle central do repositório. Define o mapa de artefatos, a convenção de identificadores, a convenção de versionamento, o template de canal, o mapa de referências cruzadas, o estado de maturidade e a governança do conjunto. Todo colaborador que toque qualquer arquivo DEVE consultar este documento antes de propor alteração. Em caso de conflito entre o manifesto e um artefato em questão de convenção (ID, versionamento, padronização), o manifesto prevalece; em questão de conteúdo, o artefato prevalece.

## Controle do documento

Campo|Valor
---|---
Versão|0.2
Data|2026-04-23
Status|Proposto
Autoria|Guardline

## Histórico de alterações

Versão|Data|Autor|Alterações
---|---|---|---
0.2|2026-04-23|Guardline|Incorporação no catálogo §III.1 dos prefixos introduzidos pela DRNF Seção 11 (SEG-SEG, SEG-WHL, AUD-PAR, INT-PTL, DEP-PTL, LGP-PAR). Atualização de §VII para refletir bump geral do DRNF a 0.2 e consolidação pós-revisão.
0.1|2026-04-17|Guardline|Versão inicial. Define mapa, catálogo, template de canal, convenções (ID, versionamento, aplicabilidade), cross-references, maturidade e governança.

## Parte I. Mapa do projeto

O projeto documenta o onboarding Travelex Bank em quatro eixos normativos globais e um eixo instancial por canal.

### I.1. Eixos globais

Eixo|Diretório|Função|Estado
---|---|---|---
Requisitos não funcionais|`drnf/`|Como o sistema se comporta. Segurança, privacidade, performance, disponibilidade, auditoria, governança. Fonte canônica de requisitos normativos do projeto.|Existente
Desenho de integração|`idd/`|Quem conversa com quem, em que ordem, com que responsabilidade. Sequências, endpoints, eventos, orquestração.|Existente
Requisitos funcionais|`drf/`|O que o sistema faz. Regras de negócio, critérios de aceite, enums canônicos. Versão Guardline consolidada; não substitui o DRF Travelex, que permanece como fonte externa.|Planejado
Registros vivos|`registros/`|Pendências, contradições, incertezas, aprofundamentos, decisões. Artefato vivo revisado ciclicamente.|Existente

### I.2. Eixo por canal

Cada canal de atendimento (B2C, Comercial, Parceiro) tem sua própria pasta em `canais/`, contendo apenas o que é **genuinamente canal-específico**: persona, journey map, copy, matriz anti tipping-off, stakeholders, whitelabel (quando aplicável), gaps e scope issues descobertos na análise do canal. Todo o resto é global.

```text
canais/
├── parceiro/   # instância atual em elaboração
├── b2c/        # instância futura
└── comercial/  # instância futura
```

### I.3. Eixos transversais

Eixo|Diretório|Função
---|---|---
Design system|`design/`|Princípios genéricos do ONP (acessibilidade, tokens base, componentes). Não produz arquivos visuais.
Testes|`tests/`|Feature files Gherkin. Tags por canal quando aplicabilidade for limitada.

### I.4. Relação entre eixos

```text
DRF (o que o sistema faz)
  ├── alimenta → IDD (como conversam entre si)
  ├── alimenta → DRNF (como se comportam)
  └── referenciado por → canais/*/copy (como é dito ao usuário)

DRNF e IDD se restringem mutuamente (DRNF impõe não funcionais, IDD impõe sequências)
Registros cruzam todos os eixos (pendência pode ser sobre DRF, DRNF, IDD ou canal)
```

## Parte II. Catálogo de artefatos

### II.1. Artefatos globais existentes

Arquivo|Natureza|Dono primário|Revisores|Estado|Versão
---|---|---|---|---|---
`MANIFESTO.md`|Meta|Guardline|Travelex Produto, Engenharia|Proposto|0.2
`README.md`|Meta|Guardline|-|Proposto|-
`drnf/README.md`|Meta|Guardline|-|Proposto|-
`drnf/secao_01_apresentacao.md` ... `secao_10_governanca_configuracao_motor.md`|Não funcional|Guardline|Travelex Compliance, Segurança|Proposto|0.2
`drnf/secao_11_canais.md`|Não funcional, canal|Guardline|Travelex Compliance, Produto|Proposto|0.2
`drnf/anexos/anexo_a_*.md`, `anexo_b_*.md`, `anexo_c_*.md`, `anexo_d_*.md`, `anexo_e_*.md`, `anexo_f_*.md`, `anexo_g_*.md`, `anexo_l_*.md`|Não funcional, suporte|Guardline|Travelex Compliance|Proposto|0.2
`drnf/anexos/anexo_h_*.md`, `anexo_i_*.md`, `anexo_j_*.md`|Não funcional, redirecionamento|Guardline|-|Migrado para registro central|0.4
`drnf/anexos/anexo_k_*.md`|Não funcional, redirecionamento|Guardline|-|Migrado para registro central|0.3
`idd/01_contexto_e_canais.md`|Integração|Guardline|Travelex Engenharia|Em Revisão|0.5
`idd/02_endpoints_e_eventos.md`|Integração|Guardline|Travelex Engenharia|Em Revisão|0.4
`idd/03_sequencias_orquestracao_e_erros.md`|Integração|Guardline|Travelex Engenharia|Em Revisão|0.3
`idd/04_priorizacao_e_dados.md`|Integração|Guardline|Travelex Engenharia|Em Revisão|0.4
`drf/README.md`|Meta|Guardline|-|Proposto|-
`drf/00_apresentacao.md`|Funcional|Guardline|Travelex Produto|Proposto|0.1
`drf/01_step1_entrada.md`|Funcional|Guardline|Travelex Produto|Proposto|0.1
`drf/02_step2_kyc_basico.md`|Funcional|Guardline|Travelex Produto, Compliance|Proposto|0.1
`drf/03_step3_formulario.md`|Funcional|Guardline|Travelex Produto|Proposto|0.1
`drf/04_step4_motor.md`|Funcional|Guardline|Travelex Compliance, PLD|Proposto|0.1
`drf/05_step5_pos_decisao.md`|Funcional|Guardline|Travelex Produto, Engenharia|Proposto|0.1
`drf/06_step6_mesa.md`|Funcional|Guardline|Travelex Compliance, PLD|Proposto|0.1
`drf/07_step7_pendencias.md`|Funcional|Guardline|Travelex Produto|Proposto|0.1
`drf/08_step8_rekyc.md`|Funcional|Guardline|Travelex Compliance|Proposto|0.1
`drf/09_encerramento.md`|Funcional|Guardline|Travelex Compliance, Jurídico|Proposto|0.1
`design/principios_onp.md`|Referência|Guardline|Travelex Produto|Proposto|0.1
`tests/*.feature`|Qualidade|Guardline|Guardline QA|Proposto|0.1
`registros/README.md`|Meta|Guardline|-|Em elaboração|0.1
`registros/pendencias.md`|Governança|Guardline|Travelex Produto, Compliance|Em elaboração|0.2
`registros/contradicoes.md`|Governança|Guardline|Travelex Produto|Em elaboração|0.1
`registros/incertezas.md`|Governança|Guardline|Travelex Produto|Em elaboração|0.2
`registros/aprofundamentos.md`|Governança|Guardline|Travelex Produto|Em elaboração|0.2
`registros/decisoes.md`|Governança|Guardline|Todos|Em elaboração|0.1

### II.2. Artefatos globais planejados

Nesta versão do manifesto, todos os artefatos globais do projeto listados em §II.1 existem em ao menos a versão de rascunho. Novas inclusões futuras (por exemplo, documento de governança de IA, guia de mascaramento de PII em logs, catálogo completo de erros por domínio) entrarão primeiro aqui e migrarão para §II.1 quando produzidas. A lista inicial pode ser consultada em [`registros/aprofundamentos.md`](registros/aprofundamentos.md).

### II.3. Template de canal (o que cada `canais/<canal>/` DEVE conter)

Toda pasta de canal segue o mesmo template. Arquivos obrigatórios e opcionais:

Arquivo|Natureza|Obrigatório|Nota
---|---|---|---
`01_one_pager.md`|Estratégico|Sim|Uma página, destinada a diretoria
`02_persona_e_journey_map.md`|Estratégico|Sim|Persona e fluxograma macro
`03_gaps_a_validar.md`|Governança|Sim|Gaps descobertos nesta análise de canal
`04_scope_creep_gap.md`|Governança|Sim|Scope issues detectados em docs Travelex do canal
`copy/copy_deck.json`|Conteúdo|Sim|Strings deste canal, formato com `_meta` e `_history`
`copy/matriz_anti_tipping_off.md`|Conteúdo regulatório|Sim|Mensagens de bloqueio específicas do canal
`design/whitelabel_customabilidade.md`|Referência|Condicional|Apenas se o canal tiver whitelabel (hoje: só Parceiro)
`stakeholders/matriz_raci.md`|Governança|Sim|Quem aprova o quê neste canal
`stakeholders/plano_aprovacao.md`|Governança|Sim|Sequência de aprovações

### II.4. Artefatos de canal em elaboração (Parceiro)

Arquivo|Estado|Versão
---|---|---
`canais/parceiro/01_one_pager.md`|Proposto|0.1
`canais/parceiro/02_persona_e_journey_map.md`|Proposto|0.1
`canais/parceiro/03_gaps_a_validar.md`|Proposto|0.1
`canais/parceiro/04_scope_creep_gap.md`|Proposto|0.1
`canais/parceiro/copy/copy_deck.json`|Proposto|0.1
`canais/parceiro/copy/matriz_anti_tipping_off.md`|Proposto|0.1
`canais/parceiro/design/whitelabel_customabilidade.md`|Proposto|0.1
`canais/parceiro/stakeholders/matriz_raci.md`|Proposto|0.1
`canais/parceiro/stakeholders/plano_aprovacao.md`|Proposto|0.1

## Parte III. Convenção de identificadores

Cada item catalogável DEVE receber ID estável. Uma vez atribuído, o ID não muda, mesmo que o item seja movido ou reclassificado. Se removido, o ID NÃO DEVE ser reaproveitado.

### III.1. Prefixos por área, existentes e consolidados

Prefixo|Artefato|Convenção|Exemplo
---|---|---|---
`SEG-*`|DRNF Seção 3 (Segurança)|`SEG-SUBTEMA-NNN`|`SEG-MTLS-001`
`LGP-*`|DRNF Seção 4 (Privacidade)|`LGP-SUBTEMA-NNN`|`LGP-OPR-005`
`INT-*`|DRNF Seção 5 (Contratos de integração)|`INT-SUBTEMA-NNN`|`INT-WHK-004`
`DEP-*`|DRNF Seção 6 (Dependências Travelex)|`DEP-SUBTEMA-NNN`|`DEP-OPR-005`
`PRF-*`|DRNF Seção 7 (Performance)|`PRF-SUBTEMA-NNN`|`PRF-LAT-002`
`DSP-*`|DRNF Seção 8 (Disponibilidade)|`DSP-SUBTEMA-NNN`|`DSP-SLO-001`
`AUD-*`|DRNF Seção 9 (Auditoria)|`AUD-SUBTEMA-NNN`|`AUD-LOG-004`
`GOV-*`|DRNF Seção 10 (Governança do motor)|`GOV-SUBTEMA-NNN`|`GOV-APR-005`
`ARQ-*`|DRNF Seção 2 (Arquitetura)|`ARQ-SUBTEMA-NNN`|`ARQ-TNT-001`
`SEG-SEG-*`|DRNF Seção 11 (segregação de visibilidade por canal)|`SEG-SEG-NNN`|`SEG-SEG-001`
`SEG-WHL-*`|DRNF Seção 11 (segurança do link whitelabel, canal Parceiro)|`SEG-WHL-NNN`|`SEG-WHL-002`
`INT-PTL-*`|DRNF Seção 11 (contrato do Portal do Parceiro com API Guardline)|`INT-PTL-NNN`|`INT-PTL-003`
`DEP-PTL-*`|DRNF Seção 11 (responsabilidades da Travelex sobre o Portal do Parceiro)|`DEP-PTL-NNN`|`DEP-PTL-002`
`AUD-PAR-*`|DRNF Seção 11 (auditoria específica do canal Parceiro)|`AUD-PAR-NNN`|`AUD-PAR-001`
`LGP-PAR-*`|DRNF Seção 11 (LGPD na coleta indireta via whitelabel, canal Parceiro)|`LGP-PAR-NNN`|`LGP-PAR-002`
`EP-GL-*`|IDD endpoints Guardline|`EP-GL-NNN`|`EP-GL-001`
`EP-TVX-*`|IDD endpoints Travelex|`EP-TVX-NNN`|`EP-TVX-008`
`WH-*`|IDD webhooks Guardline → Travelex|`WH-NNN`|`WH-004`
`PM-*`|IDD PostMessage iframe|`PM-NNN`|`PM-001`
`BUR-*`|IDD bureaux externos|`BUR-NNN`|`BUR-001`
`S1..S9`|IDD sequências universais|letra S + número|`S1`
`H-NN`|Pendências DRNF|`H-NN`|`H-17`
`I-NN`|Contradições|`I-NN`|`I-02`
`J-NN`|Incertezas|`J-NN`|`J-03`
`K.N`|Aprofundamentos|`K.N`|`K.6`
`D-NNN`|Decisões|`D-NNN`|`D-002`
`IDD-<area>-OPEN-*`|Itens abertos no IDD|`IDD-<area>-OPEN-NNN`|`IDD-CNL-OPEN-004`

### III.2. Prefixos novos introduzidos por este manifesto

Prefixo|Artefato|Convenção|Exemplo
---|---|---|---
`DRF-RN-S-NN`|DRF global, regra universal|`DRF-RN-` + step 1-8 ou 9 + `-` + sequencial 2 dígitos|`DRF-RN-2-09`
`DRF-CA-S-NN`|DRF global, critério de aceite universal|idem|`DRF-CA-2-01`
`<CANAL>-RN-S-NN`|DRF, regra exclusiva de canal|`PAR-`, `B2C-`, `COM-` + `RN-` + step + sequencial|`PAR-RN-1-03`
`<CANAL>-CA-S-NN`|DRF, critério de aceite exclusivo de canal|idem|`PAR-CA-1-03`
`S_<CANAL>_NN`|IDD, sequência exclusiva de canal|`S_PAR_NN`, `S_B2C_NN`, `S_COM_NN`|`S_PAR_01`
`<CANAL>-COPY-CTX-NN`|Copy deck do canal|prefixo canal + `-COPY-` + contexto + sequencial|`PAR-COPY-ENT-01`
`<CANAL>-ATO-NN`|Matriz anti tipping-off do canal|prefixo canal + `-ATO-` + sequencial|`PAR-ATO-01`
`GAP-NNN`|Gap a validar (pode ser global ou de canal, ver Aplicabilidade)|`GAP-NNN`|`GAP-001`
`ESC-CREEP-NNN`|Scope creep em documentação Travelex|`ESC-CREEP-NNN`|`ESC-CREEP-001`
`ESC-GAP-NNN`|Scope gap em documentação Travelex|`ESC-GAP-NNN`|`ESC-GAP-001`

### III.3. Contextos do copy deck

Vocabulário controlado para o segmento CTX em `<CANAL>-COPY-CTX-NN`:

Código|Contexto
---|---
`ENT`|Entrada e painel (Step 1)
`KYC`|KYC Básico, input de documento e verificações bloqueantes (Step 2)
`FOR`|Formulário, coleta de dados (Step 3)
`MOT`|Motor de decisão, mensagens ao usuário pós-decisão automática (Steps 4 e 5)
`MES`|Mesa de decisão, mensagens quando caso está em análise (Step 6)
`PEN`|Pendências (Step 7)
`REK`|Re-KYC, alertas de vencimento (Step 8)
`ENC`|Encerramento (Step 9)
`ERR`|Erros técnicos genéricos
`BLOC`|Mensagens de bloqueio anti tipping-off

### III.4. Aplicabilidade

Todo requisito, regra ou critério com potencial de variação por canal DEVE declarar explicitamente sua aplicabilidade. Forma canônica em artefatos Markdown:

```markdown
### DRF-RN-2-09 Bloqueio por BadGuys

Se o documento constar na lista BadGuys com status "Ativo",
o cadastro é bloqueado.

**Aplicabilidade**: B2C, Comercial, Parceiro
**Cross-reference**: OPERTVX-1777, `SEG-ATR-001`
```

Valores válidos para Aplicabilidade: `B2C`, `Comercial`, `Parceiro`, `Todos`, ou lista separada por vírgula. A ausência do campo em artefato de canal indica `Todos`; em artefato de canal específico, indica aquele canal. Requisitos do DRNF seguem a mesma convenção quando houver variação, com omissão implicando `Todos`.

### III.5. Regras operacionais dos IDs

1. ID atribuído nunca muda de prefixo ou número, mesmo entre arquivos.
2. ID fechado ou removido NÃO DEVE ser reatribuído.
3. Migração entre artefatos preserva o ID e deixa nota de redirecionamento no arquivo de origem, seguindo o padrão já adotado nos anexos H, I, J, K do DRNF.
4. Cross-references DEVEM ser escritas exatamente como no artefato de origem.

## Parte IV. Convenção de versionamento

### IV.1. Formato

Versão decimal `X.Y`:

- `0.1`: rascunho inicial.
- `0.X` crescente: revisões substantivas dentro do ciclo de elaboração.
- `1.0`: aprovação formal bilateral, pronto para referência contratual.
- `1.X` e adiante: evolução pós go-live.

### IV.2. Gatilhos de bump

Tipo de mudança|Bump
---|---
Correção tipográfica, reordenação sem mudar significado, atualização de histórico|nenhum
Inclusão de item novo (RN, CA, copy, gap, webhook, endpoint)|minor
Revisão de conteúdo que preserva ID|minor
Aprovação formal Travelex, liberação contratual|major (para 1.0)
Breaking change em contrato já homologado|major (para 2.0, 3.0, etc.)

### IV.3. Controle do documento em cada arquivo

Todo artefato DEVE conter:

- Bloco "Controle do documento" (Versão, Data, Status, Autoria).
- Seção "Histórico de alterações" em ordem cronológica inversa (mais recente no topo).

Artefatos não textuais (JSON, feature files) replicam em `_meta`/`_history` (JSON) ou comentário de cabeçalho (feature).

### IV.4. Estados ortogonais

Status independente da versão:

- `Proposto`: rascunho Guardline, não revisado pela Travelex.
- `Em Revisão`: ciclo ativo de revisão conjunta.
- `Homologado`: aprovado pela Travelex, vinculante.
- `Bloqueado`: impedido por dependência externa, ortogonal aos três anteriores.

## Parte V. Padronização geral

### V.1. Linguagem

- Conteúdo em português do Brasil.
- Verbos normativos em caixa alta conforme RFC 2119: DEVE, NÃO DEVE, DEVERIA, NÃO DEVERIA, PODE.
- Identificadores e nomes técnicos em inglês quando refletirem nomenclatura de API ou padrão técnico.

### V.2. Formatação

- Markdown CommonMark.
- Sem travessões nem meias-riscas.
- Tabelas em formato compacto: sem pipes externos, sem espaços ao redor dos pipes internos. Linha separadora com `---|---|---` sem pipes externos. Exemplo canônico:

  ```markdown
  Coluna A|Coluna B|Coluna C
  ---|---|---
  valor 1|valor 2|valor 3
  ```

  Esse formato evita conflito com regras de lint (MD058, MD060 e similares) presentes em alguns ambientes de edição.
- Paths absolutos referem-se à raiz do repositório.

### V.3. JSON

Arquivos JSON DEVEM conter `_meta` e `_history` no nível raiz, com campos equivalentes ao "Controle do documento" e "Histórico de alterações". Exemplo:

```json
{
  "_meta": {
    "versao": "0.1",
    "data": "2026-04-17",
    "status": "Proposto",
    "autoria": "Guardline"
  },
  "_history": [
    { "versao": "0.1", "data": "2026-04-17", "autor": "Guardline", "alteracoes": "Versão inicial." }
  ],
  "strings": {}
}
```

### V.4. Gherkin

Arquivos `.feature` iniciam com comentários `#` contendo versão, data, status, autoria. Cada cenário carrega tag `@DRF-CA-S-NN` ou `@<CANAL>-CA-S-NN` para ancoragem ao critério de aceite. Tags adicionais `@canal:parceiro` ou `@canal:todos` marcam aplicabilidade quando o cenário não for universal.

## Parte VI. Mapa de referências cruzadas

### VI.1. Dependências conhecidas entre eixos

Eixo|Depende de|Tipo
---|---|---
`drf/`|Insumos da Travelex (DRF HTML recebido, tickets Jira) consolidados como `drf/` Guardline|Origem inicial, a ser consolidado
`drnf/`|`drf/` para determinar aplicabilidade de requisitos funcionais|Restringe
`idd/`|`drf/` e `drnf/`|Restringe e instancia
`registros/`|Todos os eixos|Cruza tudo
`canais/<canal>/`|`drf/`, `drnf/`, `idd/` (por aplicabilidade)|Instancia
`tests/`|`drf/` (por tag)|Verifica
`design/`|-|Princípios ONP, base para `canais/*/design/`

### VI.2. Referência a insumos externos

Insumo|Natureza|Uso
---|---|---
DRF Travelex HTML|Insumo pontual recebido da Travelex; não versionado aqui nem de acesso contínuo|Origem para consolidação em `drf/` Guardline
Tickets Jira do épico OPERTVX-1760|Tickets no Jira da Travelex (OPERTVX-1761 a OPERTVX-1777)|Referenciados por ID nos artefatos do repositório

### VI.3. Itens em aberto mais cruzados

Snapshot em 2026-04-17; atualizar a cada ciclo. Consulta completa em `registros/`.

Item|Arquivos/Eixos afetados
---|---
`H-17` (mensagens reprovação)|DRF Steps 2, 5; canais/*/copy/matriz_anti_tipping_off.md; DRNF `LGP-*`
`H-13` / `D-004` (Raiz CNPJ)|DRF Step 2; IDD §5; registros
`D-001` (orquestração pós-aprovação)|DRF Step 5; IDD §9, §10, §12
`D-002` (BC Protege+ via JD)|DRF Step 2; IDD §8; DRNF Anexo I-02
`D-003` (Receita Federal direta)|DRF Step 2; IDD §8; DRNF Anexo I-04
`IDD-CNL-OPEN-004` / `IDD-CNL-OPEN-005`|DRF Steps 2, 5; canais/*/copy
`IDD-CTX-OPEN-005` (gateway webhook)|IDD §2.1, §6; DRNF `INT-WHK-*`

## Parte VII. Estado de maturidade

Snapshot em 2026-04-23. Atualizar a cada sprint.

Eixo|Artefato|Versão|Estado|Bloqueios
---|---|---|---|---
Meta|`MANIFESTO.md`|0.2|Proposto|-
Meta|`README.md`|-|A atualizar|Aguarda aprovação do manifesto
DRNF|corpo (seções 1-11)|0.2|Proposto|Pendências H-30 a H-41 em `registros/pendencias.md` abertas com Travelex
DRNF|anexos A-G, L|0.2|Proposto|H-38 (L.4) e H-39 (L.6) são bloqueios para homologação
DRNF|anexos H, I, J|0.4|Migrado para registro central|-
DRNF|anexo K|0.3|Migrado para registro central|-
IDD|§1 a §4|0.2 a 0.5|Em Revisão|Fluxos canal-específicos a instanciar (S_B2C_*, S_COM_*)
DRF|11 arquivos|0.1|Proposto|Revisão bilateral em curso
Registros|5 arquivos|0.1 a 0.2|Em elaboração|Vivo, revisão mensal
Canais|`parceiro/`|0.1|Proposto|Aguarda conclusão do ciclo bilateral
Canais|`b2c/`|-|Não iniciado|Dependência de produção Parceiro
Canais|`comercial/`|-|Não iniciado|Dependência de produção Parceiro
Design|`design/principios_onp.md`|0.1|Proposto|-
Tests|`tests/*.feature`|0.1|Proposto|Alinhados ao DRF 0.1

## Parte VIII. Governança

### VIII.1. Como propor mudança

1. Qualquer alteração em artefato DEVE ser refletida no manifesto no mesmo commit, quando afetar catálogo, maturidade ou cross-references.
2. Proposta de novo artefato entra como linha nova nas tabelas II.1, II.2 ou II.4 antes de o arquivo existir.
3. Proposta de novo prefixo de ID ou de novo contexto de copy passa por revisão Guardline interna antes de ser incluída na Parte III.
4. Mudança nas Partes III (IDs), IV (versionamento) ou V (padronização) exige revisão bilateral Travelex e Guardline.

### VIII.2. Como fechar itens

Item com ID estável resolvido segue o padrão já praticado em `registros/decisoes.md`:

1. Remover do arquivo de origem, mantendo nota curta de redirecionamento.
2. Adicionar entrada em `registros/decisoes.md` com data, responsável, decisão, itens correlatos fechados por cascata e documentos atualizados.
3. Atualizar o manifesto nas Partes VI e VII que referenciem o item.
4. Preservar o ID original.

### VIII.3. Como adicionar novo canal

1. Criar `canais/<novo_canal>/` replicando o template de Parte II.3.
2. Criar entrada em II.4 com estado `Planejado` para cada arquivo.
3. Reservar prefixo de canal nas tabelas da Parte III.2 (ex: `NOVO-RN-*`, `NOVO-CA-*`, `S_NOVO_*`, `NOVO-COPY-*`, `NOVO-ATO-*`).
4. Populeo canal seguindo a mesma sequência de sprints aplicada ao canal de referência.

### VIII.4. Cadência de revisão

- Manifesto revisto ao final de cada sprint declarado na Parte VII.
- Revisão bilateral conjunta Guardline e Travelex na mesma cadência de `registros/` (mensal).
- Mudanças urgentes atualizam o manifesto imediatamente, com entrada no histórico.

### VIII.5. Conflitos

- Conflito manifesto × artefato, em questão de convenção (ID, versionamento, padronização): manifesto prevalece, artefato é corrigido.
- Conflito manifesto × artefato, em questão de conteúdo (regra de negócio, sequência, requisito): artefato prevalece, manifesto é atualizado se necessário.
- Conflito entre dois artefatos de mesma natureza: abrir item em `registros/contradicoes.md`.
- Conflito entre versão Guardline e DRF Travelex externo: abrir item em `canais/<canal>/04_scope_creep_gap.md` ou `registros/contradicoes.md`, conforme natureza.
