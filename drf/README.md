# DRF, Documento de Requisitos Funcionais

Projeto de Onboarding Travelex Bank sobre plataforma Guardline.

Versão Guardline consolidada dos requisitos funcionais do onboarding, organizada pelos oito steps canônicos mais apresentação e encerramento. Substitui, como fonte canônica Guardline, a leitura direta do DRF HTML da Travelex; é o documento em que as regras de negócio e critérios de aceite recebem IDs estáveis e aplicabilidade explícita por canal.

## Corpo

1. [Apresentação](00_apresentacao.md)
2. [Step 1, Entrada](01_step1_entrada.md)
3. [Step 2, KYC Básico](02_step2_kyc_basico.md)
4. [Step 3, Formulário](03_step3_formulario.md)
5. [Step 4, Motor de decisão](04_step4_motor.md)
6. [Step 5, Pós-decisão](05_step5_pos_decisao.md)
7. [Step 6, Mesa de decisão](06_step6_mesa.md)
8. [Step 7, Pendências](07_step7_pendencias.md)
9. [Step 8, Re-KYC](08_step8_rekyc.md)
10. [Step 9, Encerramento](09_encerramento.md)

Os arquivos estão em estado Planejado; serão produzidos em sequência conforme o plano de aprovação dos canais.

## Leitura recomendada

Primeira passada: a apresentação fixa escopo, convenções, matriz de aplicabilidade por canal e enums canônicos (tipo_cadastro, status externo, classificação ABR). Depois o corpo na ordem natural dos Steps 1 a 9, que reflete o pipeline operacional do cliente.

Para entender a jornada de um canal específico, consultar simultaneamente o DRF (universal) e a instanciação no canal em `canais/<canal>/`, especialmente o `02_persona_e_journey_map.md` e o `03_gaps_a_validar.md`.

## Convenções específicas do DRF

- IDs estáveis no padrão `DRF-RN-S-NN` para regras de negócio universais e `DRF-CA-S-NN` para critérios de aceite universais, onde S é o step (1 a 9) e NN é sequencial de dois dígitos. Detalhamento em MANIFESTO §III.2.
- Regras e critérios exclusivos de canal usam prefixo do canal: `PAR-RN-S-NN`, `B2C-RN-S-NN`, `COM-RN-S-NN`.
- Todo requisito com potencial de variação por canal declara explicitamente o campo Aplicabilidade, conforme MANIFESTO §III.4.
- Verbos normativos em caixa alta (DEVE, NÃO DEVE, DEVERIA, PODE), padrão RFC 2119.

## Relação com outros eixos

- DRNF em `drnf/` restringe o DRF em dimensões não funcionais (segurança, privacidade, performance, disponibilidade, auditoria, governança).
- IDD em `idd/` instancia o DRF em sequências concretas de chamadas, endpoints e eventos.
- Registros em `registros/` rastreiam pendências, contradições, incertezas, aprofundamentos e decisões que afetam o DRF.
- Canais em `canais/<canal>/` não duplicam regras; referenciam IDs do DRF e acrescentam apenas o que é genuinamente canal-específico (persona, journey, copy, matriz anti tipping-off, stakeholders).

## Escala de maturidade

Cada arquivo do corpo carrega seu próprio bloco "Controle do documento" e "Histórico de alterações" conforme MANIFESTO §IV.3, com Versão e Status independentes. Estado atual consolidado em MANIFESTO §VII.

## Fonte de origem

O DRF Guardline consolida insumo externo (DRF HTML recebido pontualmente da Travelex) e o que for alinhado bilateralmente em revisão. Não é cópia nem tradução. É a versão que a Guardline assume como contrato funcional canônico, sujeita a reconciliação com a Travelex por meio do plano de aprovação.
