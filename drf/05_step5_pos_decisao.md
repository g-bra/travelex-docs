# DRF 5. Step 5, Pós-decisão

Projeto de Onboarding Travelex Bank sobre plataforma Guardline.

Quinto step do pipeline. Recebe o veredito do motor (ALLOW ou BLOCK) ou o veredito da mesa vindo do Step 6 (aprovação ou negação de caso REVIEW) e executa as ações operacionais correspondentes: VDO, registro no SOCC, abertura de conta (Matera, TEDCIP ou NAT), liberação de Internet Banking, geração de dossiê PDF e emissão de webhook à Travelex. A cadeia pós-aprovação no lado Travelex é orquestrada internamente pela Travelex conforme decisão D-001.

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
0.1|2026-04-17|Guardline|Versão inicial. 22 regras universais cobrindo VDO, cadeia de abertura, webhook e dossiê. 13 critérios de aceite. Cross-references explícitas a D-001, OPERTVX-1766, RF-API-005 pendente e gaps GAP-001 e GAP-008.

## Resumo do step

Para casos ALLOW (diretos do motor ou aprovados pela mesa), o sistema executa o VDO, registra o cliente no SOCC (RF-API-005, pendente de formalização), abre a conta via Matera (OPERTVX-1766), TEDCIP (OPERTVX-1769) ou NAT conforme tipo de conta, libera o Internet Banking conforme perfil (OPERTVX-1771 PF, 1772 ou 1773 PJ), gera dossiê PDF e emite webhook `onboarding.approved` à Travelex. Para casos BLOCK (diretos do motor ou negados pela mesa), o sistema gera dossiê com motivos internos e emite webhook `onboarding.rejected`. A cadeia pós-aprovação no lado Travelex é orquestrada pela própria Travelex a partir do webhook.

## Objetivos

- Executar VDO obrigatório antes da ativação da conta.
- Registrar cliente no SOCC e abrir a conta no core bancário adequado ao tipo declarado.
- Liberar Internet Banking conforme perfil.
- Gerar dossiê imutável para auditoria.
- Comunicar a Travelex por webhook com payload canônico.

## Pré-requisitos

- Step 4 concluído com veredito emitido, ou Step 6 concluído com decisão de mesa.
- Integrações SOCC Registro (RF-API-005, ainda sem ticket formalizado, ver `registros/pendencias.md` H-09), Matera Abertura (OPERTVX-1766), TEDCIP (OPERTVX-1769), IB PF (OPERTVX-1771), IB PJ (OPERTVX-1772), IB CCME (OPERTVX-1773, relação com 1772 pendente, ver GAP-001) disponíveis.
- SAGA e GDAE disponíveis para VDO de clientes não-VOSTRO.
- Endpoint de webhook Travelex configurado com mTLS e HMAC, conforme DRNF `DEP-WHK-*`.

## Regras universais

### VDO, Verificação Documental Obrigatória

#### DRF-RN-5-01 VDO obrigatório antes da ativação

- Aplicabilidade: Todos.
- Enunciado: todo caso ALLOW DEVE passar por VDO antes que a conta seja ativada. Ativação NÃO DEVE ocorrer sem VDO concluído.

#### DRF-RN-5-02 VDO VOSTRO por N2 PLD

- Aplicabilidade: Todos.
- Enunciado: para segmentos VOSTRO (conforme `00_apresentacao.md`), o VDO DEVE ser executado por analista N2 PLD, com limite majorado conforme porte da empresa, sem uso do sistema SAGA/GDAE. Risco ALTO atribuído automaticamente.

#### DRF-RN-5-03 VDO não-VOSTRO por N1 Cadastro em SAGA/GDAE

- Aplicabilidade: Todos.
- Enunciado: para os demais casos, o VDO DEVE ser calculado por analista N1 Cadastro no sistema SAGA/GDAE. A ordem exata de execução entre Step 5 e Step 6 está sob validação, ver `canais/parceiro/03_gaps_a_validar.md` GAP-012.

### Cadeia pós-aprovação

#### DRF-RN-5-04 Orquestração interna Travelex da cadeia pós-aprovação

- Aplicabilidade: Todos.
- Enunciado: após o registro no SOCC e o webhook `onboarding.approved`, a cadeia subsequente (abertura de conta em Matera ou TEDCIP, procedimento NAT, liberação de IB, disparo de canais de comunicação ao cliente) DEVE ser orquestrada internamente pela Travelex, a partir do webhook. A Guardline NÃO DEVE chamar individualmente cada endpoint da cadeia em sucessão. Decisão D-001.

#### DRF-RN-5-05 Tipo de conta

- Aplicabilidade: Todos.
- Enunciado: o caso ALLOW DEVE ser classificado em um de três tipos: Correntista, Conta ADM ou Não Correntista. O critério determinístico para a classificação é ainda pendente, ver `canais/parceiro/03_gaps_a_validar.md` GAP-008 e `registros/pendencias.md` H-01.

#### DRF-RN-5-06 Correntista abre conta em Matera

- Aplicabilidade: Todos.
- Enunciado: caso classificado como Correntista DEVE ser aberto em Matera via OPERTVX-1766, com OAuth 2.0 e Transaction-Hash conforme especificação do ticket.

#### DRF-RN-5-07 Conta ADM via procedimento NAT

- Aplicabilidade: Todos.
- Enunciado: caso classificado como Conta ADM DEVE ser registrado no SOCC e submetido ao procedimento NAT. Contrato técnico do procedimento NAT ainda pendente de formalização Travelex, ver `registros/pendencias.md` H-07.

#### DRF-RN-5-08 Não Correntista via TEDCIP

- Aplicabilidade: Todos.
- Enunciado: caso classificado como Não Correntista DEVE ter flag específica no SOCC e conta TEDCIP criada via OPERTVX-1769.

### Internet Banking

#### DRF-RN-5-09 Liberação de IB por perfil

- Aplicabilidade: Todos.
- Enunciado: conforme perfil do cliente, a liberação de Internet Banking DEVE ser disparada: OPERTVX-1771 para PF (IB Reais), OPERTVX-1772 para PJ (IB Importador e Exportador). Relação e eventual sobreposição com OPERTVX-1773 (IB CCME) pendente, ver GAP-001.

#### DRF-RN-5-10 Primeiro acesso com alteração de senha obrigatória

- Aplicabilidade: Todos.
- Enunciado: no primeiro acesso ao IB após a liberação, o cliente DEVE ser forçado a alterar a senha inicial. Senha temporária tem validade limitada conforme DRNF `SEG-AUT-*`.

### Dossiê PDF

#### DRF-RN-5-11 Dossiê gerado automaticamente

- Aplicabilidade: Todos.
- Enunciado: o dossiê PDF DEVE ser gerado automaticamente ao final do Step 5, contendo dados cadastrais, documentos, resultado do motor, filas e decisões (quando aplicável), timeline e trilha de reclassificações.

#### DRF-RN-5-12 Assinatura digital e hash SHA-256

- Aplicabilidade: Todos.
- Enunciado: o dossiê DEVE ser assinado digitalmente com hash SHA-256 registrado em trilha append-only, conforme DRNF `AUD-DOS-*`. Retenção de 10 anos.

#### DRF-RN-5-13 Versionamento do dossiê

- Aplicabilidade: Todos.
- Enunciado: alterações posteriores (reclassificação, alteração cadastral, Re-KYC) DEVEM gerar novas versões do dossiê, preservando versões anteriores conforme DRNF `AUD-DOS-*`.

### Webhooks

#### DRF-RN-5-14 Webhook onboarding.approved para ALLOW

- Aplicabilidade: Todos.
- Enunciado: caso ALLOW (direto do motor ou aprovado pela mesa) DEVE emitir webhook `onboarding.approved` à Travelex, com payload canônico incluindo execution_id, trace_id, canal de origem, tipo de conta sugerido e dossiê PDF URL.

#### DRF-RN-5-15 Webhook onboarding.rejected para BLOCK

- Aplicabilidade: Todos.
- Enunciado: caso BLOCK (direto do motor ou negado pela mesa) DEVE emitir webhook `onboarding.rejected` com payload canônico. O motivo real NÃO DEVE constar do payload, conforme princípio anti tipping-off (PAR-ATO-20, PAR-ATO-21).

#### DRF-RN-5-16 Idempotência e at-least-once

- Aplicabilidade: Todos.
- Enunciado: webhooks DEVEM ser emitidos com `Idempotency-Key` e garantia at-least-once conforme DRNF `INT-WHK-*`. Travelex DEVE tolerar reentrega sem duplicação de efeitos operacionais.

### Fallback de integração

#### DRF-RN-5-17 Fallback SOCC Registro com flag

- Aplicabilidade: Todos.
- Enunciado: se SOCC Registro (RF-API-005) falhar após retries, o caso DEVE prosseguir com flag específica registrada no dossiê e o caso DEVE ficar visível na CMP para reprocessamento manual.

#### DRF-RN-5-18 Fallback Matera Abertura com flag

- Aplicabilidade: Todos.
- Enunciado: se Matera Abertura (OPERTVX-1766) falhar após retries, o caso DEVE prosseguir com flag específica e reprocessamento posterior. Cliente é informado com mensagem genérica de processamento.

### Reprovação

#### DRF-RN-5-19 Dossiê de reprovação com motivos internos

- Aplicabilidade: Todos.
- Enunciado: caso BLOCK DEVE gerar dossiê contendo motivos internos detalhados, acessível apenas aos papéis autorizados da CMP.

#### DRF-RN-5-20 Mensagem genérica ao usuário em reprovação

- Aplicabilidade: Todos.
- Enunciado: em caso BLOCK, o usuário DEVE receber status canônico "Não Autorizado" sem detalhes de motivo, conforme `PAR-COPY-MOT-02` ou equivalente nos demais canais. Ver matriz em `canais/parceiro/copy/matriz_anti_tipping_off.md`.

### Notificação ao cliente

#### DRF-RN-5-21 Comunicação pós-decisão via Travelex

- Aplicabilidade: Todos.
- Enunciado: a comunicação ao cliente final (e-mail, SMS, WhatsApp) sobre aprovação ou reprovação DEVE ser executada pela Travelex, a partir do webhook emitido pela Guardline, conforme DRNF `DEP-OPR-005`.

#### DRF-RN-5-22 Entrada em ciclo de Re-KYC

- Aplicabilidade: Todos.
- Enunciado: caso aprovado DEVE entrar imediatamente em ciclo de Re-KYC conforme nível de risco atribuído. Monitoramento automático descrito no Step 8.

## Critérios de aceite universais

### DRF-CA-5-01 VDO obrigatório antes da ativação

- Aplicabilidade: Todos.
- Dado que um caso chegue ao Step 5 com veredito ALLOW, quando a ativação for solicitada, então o VDO DEVE ter sido concluído antes; caso contrário, a ativação NÃO DEVE prosseguir.

### DRF-CA-5-02 VDO VOSTRO por N2 PLD

- Aplicabilidade: Todos.
- Dado que o caso seja de segmento VOSTRO, quando o VDO for executado, então DEVE ser executado por N2 PLD com limite majorado conforme porte, sem SAGA/GDAE, e risco DEVE ser ALTO automático.

### DRF-CA-5-03 Correntista em Matera via 1766

- Aplicabilidade: Todos.
- Dado que o tipo de conta seja Correntista, quando a abertura for disparada, então a chamada DEVE ser para OPERTVX-1766 com payload conforme especificação.

### DRF-CA-5-04 Não correntista em TEDCIP

- Aplicabilidade: Todos.
- Dado que o tipo de conta seja Não Correntista, quando a abertura for disparada, então flag específica DEVE ser gravada no SOCC e OPERTVX-1769 DEVE ser acionado para criar conta TEDCIP.

### DRF-CA-5-05 Webhook approved para ALLOW

- Aplicabilidade: Todos.
- Dado que um caso ALLOW seja concluído, quando o processamento terminar, então webhook `onboarding.approved` DEVE ser emitido com payload canônico e URL do dossiê PDF.

### DRF-CA-5-06 Webhook rejected sem motivo

- Aplicabilidade: Todos.
- Dado que um caso BLOCK seja concluído, quando o webhook for emitido, então o status DEVE ser `NOT_AUTHORIZED` e o payload NÃO DEVE conter motivo real do bloqueio.

### DRF-CA-5-07 Dossiê gerado automaticamente

- Aplicabilidade: Todos.
- Dado que o Step 5 conclua (ALLOW ou BLOCK), quando o processamento terminar, então dossiê PDF DEVE ser gerado automaticamente com hash SHA-256 e retido por 10 anos.

### DRF-CA-5-08 Orquestração interna Travelex

- Aplicabilidade: Todos.
- Dado que a Travelex receba webhook `onboarding.approved`, quando processar, então DEVE orquestrar internamente a cadeia subsequente (SOCC, Matera ou TEDCIP ou NAT, IB, canais) sem que a Guardline invoque os endpoints individualmente.

### DRF-CA-5-09 Fallback SOCC Registro

- Aplicabilidade: Todos.
- Dado que SOCC Registro falhe após 3 retries, quando o fallback for aplicado, então o caso DEVE prosseguir com flag específica no dossiê e aparecer na CMP para reprocessamento manual.

### DRF-CA-5-10 IB PF via 1771

- Aplicabilidade: Todos.
- Dado que o cliente seja PF correntista aprovado, quando a liberação de IB for disparada, então a chamada DEVE ser para OPERTVX-1771.

### DRF-CA-5-11 IB PJ via 1772

- Aplicabilidade: Todos.
- Dado que o cliente seja PJ correntista aprovado, quando a liberação de IB for disparada, então a chamada DEVE ser para OPERTVX-1772 (relação com 1773 sob validação em GAP-001).

### DRF-CA-5-12 Primeiro acesso com alteração de senha

- Aplicabilidade: Todos.
- Dado que o cliente acesse o IB pela primeira vez, quando informar a senha temporária, então o sistema DEVE exigir alteração de senha antes de liberar qualquer operação.

### DRF-CA-5-13 Entrada automática em ciclo de Re-KYC

- Aplicabilidade: Todos.
- Dado que um caso ALLOW seja concluído, quando o dossiê for gerado, então o ciclo de Re-KYC DEVE ser iniciado automaticamente com prazo calculado conforme nível de risco.

## Saída do step

Fluxo ALLOW concluído:

- Cliente com conta ativa no SOCC, em Matera, TEDCIP ou NAT conforme tipo.
- IB liberado conforme perfil.
- Dossiê gerado e retido.
- Webhook `onboarding.approved` emitido.
- Ciclo de Re-KYC iniciado.

Fluxo BLOCK concluído:

- Caso marcado como `NOT_AUTHORIZED`.
- Dossiê com motivos internos gerado e retido.
- Webhook `onboarding.rejected` emitido sem revelar motivo.

## Cross-references

- DRNF: `AUD-DOS-*` (dossiê), `AUD-LOG-*` (log), `INT-WHK-*` (webhooks), `DEP-WHK-*` (obrigações Travelex), `DEP-OPR-005` (canais de comunicação), `SEG-AUT-*` (senhas), `LGP-RET-*` (retenção).
- IDD: `S1` (ALLOW de referência), `S2` (BLOCK), orquestração em §10, matriz em §12.
- Registros: decisões `D-001` (orquestração interna Travelex), `D-004` (Raiz CNPJ, indireto); pendências `H-01` (tipo de conta), `H-07` (procedimento NAT), `H-09` (contratos SOCC e Matera, parcialmente coberto por 1766), `H-11` (OPERTVX-1772).
- Canais: `canais/parceiro/03_gaps_a_validar.md` GAP-001 (sobreposição 1772 e 1773), GAP-008 (critério tipo de conta), GAP-012 (ordem VDO); `canais/parceiro/copy/copy_deck.json` (PAR-COPY-MOT-01, PAR-COPY-MOT-02).
