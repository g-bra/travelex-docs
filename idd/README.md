# IDD, Integration Design Document

Projeto de Onboarding Travelex Bank sobre plataforma Guardline.

## Arquivos

1. [Contexto e canais](01_contexto_e_canais.md)
2. [Endpoints e eventos](02_endpoints_e_eventos.md)
3. [Sequências, orquestração e erros](03_sequencias_orquestracao_e_erros.md)
4. [Priorização e dados](04_priorizacao_e_dados.md)

## Leitura recomendada

O IDD é composto pelos quatro arquivos encadeados acima. Recomenda-se leitura sequencial na primeira passada, com consultas subsequentes dirigidas ao capítulo específico via cross-references.

## Escala de maturidade

O IDD adota escala inspirada em Architecture Decision Records, com três estados de ciclo de vida (Proposto, Em Revisão, Homologado) e um indicador ortogonal de impedimento (Bloqueado). Detalhamento completo em `§1.4` do Arquivo 1. Por política declarada, nenhum item é Homologado na versão 0.1; items de origem Travelex iniciam obrigatoriamente em Proposto.

## Relação com o DRNF

O IDD referencia ativamente os requisitos do DRNF por ID estável. Cross-references usam o formato `SEG-MTLS-001`, `INT-WHK-004`, `DEP-API-006`, etc. Para consultar um requisito do DRNF pelo ID, siga a convenção de prefixo de área documentada em `§1.4.2` do DRNF:

- `SEG` em Segurança (drnf/secao_03)
- `LGP` em Privacidade e LGPD (drnf/secao_04)
- `INT` em Contratos de integração (drnf/secao_05)
- `DEP` em Dependências da Travelex (drnf/secao_06)
- `PRF` em Performance (drnf/secao_07)
- `DSP` em Disponibilidade (drnf/secao_08)
- `AUD` em Auditoria (drnf/secao_09)
- `GOV` em Governança de configuração (drnf/secao_10)
