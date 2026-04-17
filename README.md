# travelex-docs

Documentação técnica do projeto de Onboarding Travelex Bank sobre plataforma Guardline.

## Conteúdo

O repositório concentra os artefatos de documentação produzidos pela Guardline para o projeto, organizados em dois blocos:

- `drnf/` contém o Documento de Requisitos Não Funcionais (DRNF), com dez seções normativas no corpo e doze anexos temáticos e instrumentais em `drnf/anexos/`.
- `idd/` contém o Integration Design Document (IDD), em quatro arquivos encadeados que descrevem contexto, endpoints, sequências de integração e priorização de implementação.

Artefatos complementares do projeto não estão neste repositório:

- O DRF (Documento de Requisitos Funcionais) é mantido pela Travelex e publicado em outro canal.
- Os tickets do Jira do épico OPERTVX-1760 ficam no workspace do Jira da Travelex.
- Os contratos OpenAPI e AsyncAPI, quando formalizados, ficarão em repositórios próprios.
- Especificações detalhadas por jornada, quando produzidas, ficarão em repositório próprio ou em subpasta deste.

## Relação entre os artefatos

```
DRF (Travelex)  ──alimenta──► IDD (este repo)  ──referencia──►  Contratos (futuro)
    │                           │                                  │
    └──alimenta──► DRNF (este repo) ◄─restringe───────────────────┘
```

O DRF define o que o sistema faz. O DRNF, canônico, define como o sistema se comporta. O IDD descreve quem conversa com quem, em que ordem, com que responsabilidade. Os contratos, quando formalizados, dão a sintaxe exata de cada endpoint e evento. Os três artefatos evoluem em paralelo, com realimentação contínua de descobertas entre eles.

## Convenções

- Verbos normativos em caixa alta (DEVE, NÃO DEVE, DEVERIA, NÃO DEVERIA, PODE), conforme a seção de convenções do DRNF.
- IDs de requisitos estáveis no padrão `AREA-SUBTEMA-NUM` (por exemplo, `SEG-MTLS-001`, `INT-WHK-004`, `DEP-API-006`, `IDD-SEQ-S1-OPEN-001`).
- Timestamps em ISO 8601 UTC com offset explícito e precisão de milissegundos (`YYYY-MM-DDTHH:MM:SS.sss+00:00`).
- Escala de maturidade no IDD inspirada em Architecture Decision Records (Proposto, Em Revisão, Homologado) com indicador ortogonal Bloqueado.
- Todos os documentos em Markdown para permitir versionamento e revisão por pull request.

## Navegação rápida

- Apresentação do DRNF: [drnf/secao_01_apresentacao.md](drnf/secao_01_apresentacao.md)
- Sumário do DRNF com todos os links: [drnf/README.md](drnf/README.md)
- Apresentação do IDD: [idd/01_contexto_e_canais.md](idd/01_contexto_e_canais.md)
- Sumário do IDD: [idd/README.md](idd/README.md)
- Pendências a alinhar com Travelex: [drnf/anexos/anexo_h_pendencias_travelex.md](drnf/anexos/anexo_h_pendencias_travelex.md)
- Contradições identificadas em DRF, RNF e tickets Jira: [drnf/anexos/anexo_i_contradicoes_drf_rnf.md](drnf/anexos/anexo_i_contradicoes_drf_rnf.md)
- Incertezas abertas: [drnf/anexos/anexo_j_incertezas_abertas.md](drnf/anexos/anexo_j_incertezas_abertas.md)
- Aprofundamentos futuros: [drnf/anexos/anexo_k_aprofundamentos_futuros.md](drnf/anexos/anexo_k_aprofundamentos_futuros.md)
- Mapa de cumprimento regulatório: [drnf/anexos/anexo_l_cumprimento_regulatorio.md](drnf/anexos/anexo_l_cumprimento_regulatorio.md)

## Estado

Versão inicial 0.1. Em elaboração. Revisão conjunta Guardline e Travelex em curso. Nenhum item do IDD foi elevado ao estado Homologado nesta versão.
