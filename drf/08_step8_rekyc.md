# DRF 8. Step 8, Re-KYC e Re-KYB

Projeto de Onboarding Travelex Bank sobre plataforma Guardline.

Oitavo step do pipeline. Trata da renovação cadastral periódica dos clientes ativos, com cadência por nível de risco (3 anos baixo, 2 anos médio, 1 ano alto, 1 ano VOSTRO automático). Executa monitoramento automático de prazos, alertas escalonados, reprocessamento pelo motor em alteração cadastral e bloqueio condicional com aprovação da Diretoria em caso de vencimento.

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
0.1|2026-04-17|Guardline|Versão inicial. 15 regras universais cobrindo prazos, alertas, pipeline, bloqueio e monitoramento de documentos individuais. 11 critérios de aceite.

## Resumo do step

A partir da aprovação no Step 5, cada caso entra em ciclo de monitoramento periódico conforme nível de risco. Alertas automáticos são disparados 90, 60 e 30 dias antes do vencimento (conforme nível) via webhook à Travelex. Ao iniciar renovação, o caso percorre o pipeline completo (Steps 2 a 5) com dados pré-preenchidos e novo score. Vencimento sem renovação pode levar a bloqueio da conta, sempre com aprovação da Diretoria Travelex. Documentos individuais (comprovante de endereço, identidade) têm monitoramento separado, com solicitação de troca sem Re-KYC completo.

## Objetivos

- Monitorar continuamente prazos de renovação cadastral conforme nível de risco.
- Disparar alertas escalonados ao parceiro ou cliente para evitar vencimento.
- Reclassificar risco com dados atualizados na renovação.
- Preservar trilha completa de alterações cadastrais para auditoria.

## Pré-requisitos

- Step 5 concluído com ALLOW e nível de risco atribuído.
- Integração de webhook de alerta (RF-PTL-006 ou equivalente por canal) disponível.
- Catálogo de prazos por nível de risco configurado conforme governança DRNF Seção 10.

## Regras universais

### Prazos

#### DRF-RN-8-01 Prazos de renovação por nível

- Aplicabilidade: Todos.
- Enunciado: o prazo de renovação cadastral DEVE respeitar o nível de risco: Baixo 3 anos, Médio 2 anos, Alto 1 ano. Clientes em segmentos VOSTRO sempre operam com prazo de 1 ano. Prazos são parametrizáveis sob governança DRNF Seção 10 e pendência `H-02`.

#### DRF-RN-8-02 Contagem a partir da aprovação

- Aplicabilidade: Todos.
- Enunciado: a contagem do prazo DEVE iniciar na data de aprovação (Step 5 ALLOW). Renovações subsequentes reiniciam a contagem a partir da nova aprovação.

#### DRF-RN-8-03 Mudança de nível ajusta prazo

- Aplicabilidade: Todos.
- Enunciado: alteração cadastral que resulte em mudança de nível de risco DEVE ajustar automaticamente o prazo da próxima renovação, recalculando a partir da data da alteração aprovada.

### Alertas

#### DRF-RN-8-04 Alertas escalonados por nível

- Aplicabilidade: Todos.
- Enunciado: o sistema DEVE disparar webhook de alerta `onboarding.rekyc_reminder` antes do vencimento, com antecedência conforme nível: 90 dias (Baixo), 60 dias (Médio), 30 dias (Alto e VOSTRO). Travelex opera a comunicação efetiva ao cliente ou parceiro a partir do webhook.

#### DRF-RN-8-05 Webhook de vencimento

- Aplicabilidade: Todos.
- Enunciado: na data exata do vencimento sem renovação concluída, sistema DEVE disparar webhook `onboarding.rekyc_expired`. Status externo do caso muda para marcador de vencimento.

#### DRF-RN-8-06 Monitoramento contínuo

- Aplicabilidade: Todos.
- Enunciado: o sistema DEVE monitorar continuamente todos os casos aprovados, sem depender de ação manual para iniciar o ciclo.

### Renovação

#### DRF-RN-8-07 Pipeline completo na renovação

- Aplicabilidade: Todos.
- Enunciado: a renovação DEVE percorrer o pipeline completo do Step 2 ao Step 5, com dados pré-preenchidos do SOCC. O motor recalcula o score e o veredito; a mesa atua quando necessário. Tratamento de retomadas que já passaram pelo motor pendente, ver `canais/parceiro/03_gaps_a_validar.md` GAP-014.

#### DRF-RN-8-08 Dados pré-preenchidos editáveis

- Aplicabilidade: Todos.
- Enunciado: durante a renovação, os dados carregados do SOCC DEVEM ser editáveis nas seções aplicáveis, preservando validação em tempo real e flags quando alteração for material.

#### DRF-RN-8-09 Nova biometria quando canal exigir

- Aplicabilidade: Todos.
- Enunciado: renovação via canal B2C ou via whitelabel no canal Parceiro DEVE incluir nova biometria facial, conforme regras de canal dos Steps 3 e 4.

### Vencimento

#### DRF-RN-8-10 Vencimento não bloqueia automaticamente

- Aplicabilidade: Todos.
- Enunciado: cadastro vencido sem renovação NÃO DEVE ser bloqueado automaticamente. Sistema DEVE marcar o vencimento e disparar alerta contínuo, mas a efetivação do bloqueio EXIGE aprovação da Diretoria Travelex.

#### DRF-RN-8-11 Bloqueio por vencimento com aprovação

- Aplicabilidade: Todos.
- Enunciado: após aprovação da Diretoria Travelex, o bloqueio DEVE ser registrado no SOCC com motivo "KYC_EXPIRADO" e timestamp, e o cliente NÃO DEVE poder operar câmbio até conclusão e aprovação de novo ciclo de Re-KYC.

#### DRF-RN-8-12 Desbloqueio automático pós-renovação

- Aplicabilidade: Todos.
- Enunciado: concluída a renovação com aprovação (ALLOW direto do motor ou aprovação da mesa), o bloqueio por KYC expirado DEVE ser automaticamente removido do SOCC.

### Monitoramento de documentos individuais

#### DRF-RN-8-13 Documentos com validade própria

- Aplicabilidade: Todos.
- Enunciado: documentos com validade conhecida (RG, CNH, Passaporte, Procuração) DEVEM ser monitorados individualmente. Vencimento individual dispara solicitação de troca do documento específico, sem iniciar Re-KYC completo.

#### DRF-RN-8-14 Comprovante de endereço com 90 dias

- Aplicabilidade: Todos.
- Enunciado: comprovante de endereço DEVE ser considerado vencido após 90 dias da emissão. Ciclo idêntico ao item anterior: solicitação de troca isolada.

#### DRF-RN-8-15 Histórico completo de alterações cadastrais

- Aplicabilidade: Todos.
- Enunciado: todas as alterações cadastrais e trocas de documento DEVEM gerar entrada no histórico do cliente com dados anteriores, dados novos e timestamp. Nova versão do dossiê DEVE ser gerada conforme DRF-RN-5-13.

## Critérios de aceite universais

### DRF-CA-8-01 Prazos por nível de risco

- Aplicabilidade: Todos.
- Dado que um caso seja aprovado no Step 5, quando o nível de risco for atribuído, então o prazo de renovação DEVE ser calculado conforme tabela canônica (3 anos Baixo, 2 anos Médio, 1 ano Alto ou VOSTRO).

### DRF-CA-8-02 Alerta 90 dias antes do vencimento (Baixo)

- Aplicabilidade: Todos.
- Dado que um cliente de risco Baixo esteja 90 dias antes do vencimento, quando o cron de alertas executar, então webhook `onboarding.rekyc_reminder` DEVE ser disparado à Travelex.

### DRF-CA-8-03 Alerta 30 dias antes (Alto ou VOSTRO)

- Aplicabilidade: Todos.
- Dado que um cliente de risco Alto ou VOSTRO esteja 30 dias antes do vencimento, quando o cron executar, então webhook DEVE ser disparado.

### DRF-CA-8-04 Renovação percorre pipeline completo

- Aplicabilidade: Todos.
- Dado que o cliente inicie a renovação, quando avançar, então o caso DEVE percorrer Steps 2, 3, 4 e 5 com dados pré-preenchidos do SOCC.

### DRF-CA-8-05 Novo score recalculado

- Aplicabilidade: Todos.
- Dado que a renovação conclua o Step 4, quando o motor processar, então um novo score DEVE ser emitido, podendo alterar o nível de risco e consequentemente o próximo prazo de renovação.

### DRF-CA-8-06 Biometria na renovação whitelabel

- Aplicabilidade: Todos.
- Dado que a renovação ocorra no canal B2C ou via whitelabel no Parceiro, quando chegar ao Step 3, então biometria facial DEVE ser executada.

### DRF-CA-8-07 Vencimento sem bloqueio automático

- Aplicabilidade: Todos.
- Dado que um cadastro vença sem renovação concluída, quando o sistema detectar, então marcador de vencimento DEVE ser registrado, webhook `onboarding.rekyc_expired` emitido, e bloqueio de operação NÃO DEVE ocorrer sem aprovação da Diretoria Travelex.

### DRF-CA-8-08 Bloqueio registrado com motivo canônico

- Aplicabilidade: Todos.
- Dado que a Diretoria Travelex aprove o bloqueio, quando registrado, então o SOCC DEVE conter motivo "KYC_EXPIRADO" e timestamp; cliente não DEVE conseguir operar câmbio a partir desse ponto.

### DRF-CA-8-09 Desbloqueio automático pós-renovação

- Aplicabilidade: Todos.
- Dado que o cliente bloqueado por KYC_EXPIRADO complete nova renovação com aprovação, quando o Step 5 concluir, então o bloqueio DEVE ser removido automaticamente do SOCC.

### DRF-CA-8-10 Vencimento de documento individual

- Aplicabilidade: Todos.
- Dado que um documento com validade própria vença, quando o cron detectar, então solicitação específica de troca DEVE ser emitida, sem abrir ciclo completo de Re-KYC.

### DRF-CA-8-11 Histórico de alterações preservado

- Aplicabilidade: Todos.
- Dado que qualquer alteração cadastral seja aprovada, quando persistida, então o histórico DEVE conter dados anteriores, dados novos e timestamp, e nova versão do dossiê DEVE ser gerada com hash próprio.

## Saída do step

Com renovação aprovada:

- Novo score emitido, possivelmente novo nível de risco, novo prazo de Re-KYC.
- Nova versão do dossiê gerada.
- Bloqueio por KYC_EXPIRADO removido se aplicável.
- Ciclo contínuo de monitoramento se mantém.

Com renovação negada:

- Caso retorna a status `NOT_AUTHORIZED` em nova versão; relacionamento passa a depender de decisão Travelex (bloqueio por decisão ou encerramento em Step 9).

## Cross-references

- DRNF: `DSP-REF-*` (refresh de listas restritivas), `AUD-DOS-*` (versionamento do dossiê), `LGP-RET-*` (retenção), Seção 10 (governança de prazos).
- IDD: `S5` (sequência Re-KYC de referência), `S6` (vencimento com bloqueio).
- Registros: pendências `H-02` (riscos e prazos Re-KYC), `H-14` (refresh de listas); incertezas `J-06` (cadência de refresh).
- Canais: `canais/parceiro/03_gaps_a_validar.md` GAP-007 (UX individual vs ciclo completo), GAP-014 (retomada pós-motor); `canais/parceiro/copy/copy_deck.json` (PAR-COPY-REK-*).
