# travelex-docs

Documentação técnica do projeto de Onboarding Travelex Bank sobre plataforma Guardline.

## Governança central

O controle central do repositório, com mapa completo de artefatos, convenções de identificador, versionamento, padronização, template de canal e regras de governança, está em [MANIFESTO.md](MANIFESTO.md). Toda proposta de alteração começa por lá.

## Estrutura do repositório

```text
travelex-docs/
├── MANIFESTO.md    controle central de convenções e maturidade
├── README.md       este arquivo, entry point
├── drnf/           Documento de Requisitos Não Funcionais (10 seções + 12 anexos)
├── idd/            Integration Design Document (4 arquivos encadeados)
├── drf/            Documento de Requisitos Funcionais (Guardline consolidado)
├── registros/      pendências, contradições, incertezas, aprofundamentos, decisões
├── design/         princípios genéricos do ONP
├── tests/          feature files Gherkin
└── canais/         artefatos instanciais por canal
    ├── parceiro/   canal B2B2C, em elaboração
    ├── b2c/        canal direto, futuro
    └── comercial/  canal interno, futuro
```

Estado atual por eixo em [MANIFESTO.md §VII](MANIFESTO.md).

## Relação entre os artefatos

```text
DRF (o que o sistema faz)
  ├── alimenta → IDD (como conversam entre si)
  ├── alimenta → DRNF (como se comportam)
  └── referenciado por → canais/*/copy (como é dito ao usuário)

DRNF e IDD se restringem mutuamente (DRNF impõe não funcionais, IDD impõe sequências)
Registros cruzam todos os eixos (qualquer item pode ter pendência, contradição ou incerteza)
Canais instanciam o que é genuinamente canal-específico (persona, copy, stakeholders)
```

O DRF define o que o sistema faz, em termos de regra de negócio e critério de aceite. O DRNF define como o sistema se comporta, em termos normativos de segurança, privacidade, performance e governança. O IDD descreve quem conversa com quem, em que ordem, com que responsabilidade. Os canais instanciam o que varia caso a caso. Os registros mantêm o estado vivo de pendências, contradições e decisões.

## Insumos externos

O controle de documentos deste repositório é todo da Guardline. Insumos externos chegam pontualmente e não são versionados aqui.

- DRF Travelex em HTML: insumo pontual recebido da Travelex. Não temos acesso contínuo à fonte. Nosso `drf/` é a visão Guardline consolidada a partir desse insumo e do que alinharmos bilateralmente.
- Tickets Jira do épico OPERTVX-1760: gerenciados no Jira da Travelex. Referenciados por ID (OPERTVX-1761 a OPERTVX-1777) em nossos artefatos.
- Contratos OpenAPI e AsyncAPI, quando formalizados, ficarão em repositórios próprios e serão referenciados por ID a partir do IDD.

## Navegação rápida

Eixo|Entry point|Descrição
---|---|---
Governança|[MANIFESTO.md](MANIFESTO.md)|Convenções, catálogo, maturidade
DRNF|[drnf/README.md](drnf/README.md)|Sumário com todos os links
DRNF apresentação|[drnf/secao_01_apresentacao.md](drnf/secao_01_apresentacao.md)|Escopo, convenções, fora de escopo
IDD|[idd/README.md](idd/README.md)|Sumário dos 4 arquivos
IDD apresentação|[idd/01_contexto_e_canais.md](idd/01_contexto_e_canais.md)|Contexto e canais
Registros|[registros/README.md](registros/README.md)|Sumário dos 5 arquivos vivos
Pendências|[registros/pendencias.md](registros/pendencias.md)|Itens aguardando decisão externa
Contradições|[registros/contradicoes.md](registros/contradicoes.md)|Inconsistências identificadas
Incertezas|[registros/incertezas.md](registros/incertezas.md)|Questões abertas
Decisões|[registros/decisoes.md](registros/decisoes.md)|Livro-razão cronológico
Canal Parceiro|`canais/parceiro/`|Em elaboração, primeiro canal instanciado

## Convenções

Regras completas em [MANIFESTO.md Partes III a V](MANIFESTO.md). Síntese:

- Verbos normativos em caixa alta conforme RFC 2119 (DEVE, NÃO DEVE, DEVERIA, NÃO DEVERIA, PODE).
- IDs estáveis por área (por exemplo, `SEG-MTLS-001`, `INT-WHK-004`, `H-17`, `D-002`, `DRF-RN-2-09`, `PAR-COPY-ENT-01`).
- Timestamps em ISO 8601 UTC com offset e milissegundos.
- Escala de maturidade inspirada em Architecture Decision Records: Proposto, Em Revisão, Homologado, com indicador ortogonal Bloqueado.
- Tabelas em formato compacto sem pipes externos.
- Documentos em Markdown para versionamento e revisão via pull request.

## Estado

Repositório em elaboração. Versão de referência dos principais artefatos em [MANIFESTO.md §VII](MANIFESTO.md). Revisão conjunta Guardline e Travelex em curso. Nenhum artefato foi elevado ao estado Homologado nesta versão.
