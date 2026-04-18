# DRF 6. Step 6, Mesa de decisão

Projeto de Onboarding Travelex Bank sobre plataforma Guardline.

Sexto step do pipeline. Trata dos casos classificados pelo motor como REVIEW no Step 4 e das escalações automáticas (PEP, sanções, PJ estrangeira, hits da ABR). Opera sobre três filas independentes (N1 Cadastro, N2 PLD, Fraude), com four-eyes obrigatório enforced em banco e segregação rigorosa de papéis. A mesa é operada na CMP Guardline por equipe Travelex.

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
0.1|2026-04-17|Guardline|Versão inicial. 24 regras universais cobrindo roteamento, four-eyes, reclassificação, Kevin IA, VIP SLA, segregação de papéis. 12 critérios de aceite.

## Resumo do step

Casos REVIEW vindos do Step 4 ou escalações automáticas entram na fila correspondente ao tipo de hit: N1 Cadastro (divergências documentais, inconsistências, BC Protege, SA, PEP), N2 PLD (sanções, mídias negativas, ABR sensíveis e especiais) ou Fraude (R6, biometria suspeita, fraude documental). Cada fila decide independentemente em four-eyes. Ações possíveis: Aprovar, Negar, Pendenciar, Escalar. A decisão retorna ao Step 5 para efetivação.

## Objetivos

- Analisar manualmente casos não resolvidos automaticamente pelo motor.
- Garantir que toda decisão passe por two analistas distintos (four-eyes) enforced em banco.
- Preservar trilha auditável de reclassificações e decisões.
- Atender SLA diferenciado para casos VIP.

## Pré-requisitos

- Step 4 concluído com veredito REVIEW ou escalação automática.
- Casos carregados na CMP com dossiê preliminar preenchido.
- Papéis RBAC configurados conforme DRNF `SEG-RBAC-*`.
- Segregação de deveres enforced em nível de banco de dados conforme DRNF `SEG-RBAC-005`.

## Regras universais

### Roteamento

#### DRF-RN-6-01 Três filas independentes

- Aplicabilidade: Todos.
- Enunciado: a mesa DEVE operar três filas independentes: N1 Cadastro, N2 PLD e Fraude. Cada fila decide autonomamente; não há encadeamento obrigatório entre elas.

#### DRF-RN-6-02 Roteamento N1 Cadastro

- Aplicabilidade: Todos.
- Enunciado: hits de divergência documental, inconsistência cadastral, BC Protege+, empresas SA, PEP com ou sem notoriedade, SOCC Bloqueado ou Encerrado DEVEM ser roteados para N1 Cadastro.

#### DRF-RN-6-03 Roteamento N2 PLD

- Aplicabilidade: Todos.
- Enunciado: hits de sanções (CSNU, OFAC, HMT, OFSI, UN, EU), mídias negativas PLD, atividades sensíveis e especiais (ABR) DEVEM ser roteados para N2 PLD.

#### DRF-RN-6-04 Roteamento Fraude

- Aplicabilidade: Todos.
- Enunciado: hits de R6 DataRuder, biometria comportamental suspeita, facematch zona cinza e fraude documental DEVEM ser roteados para Fraude.

#### DRF-RN-6-05 Hits múltiplos

- Aplicabilidade: Todos.
- Enunciado: caso que dispare hits em múltiplas filas DEVE entrar simultaneamente em cada uma. A decisão final DEVE ser consolidada: se qualquer fila negar, a decisão é negar. Se todas aprovarem, a decisão é aprovar. Pendência em qualquer fila bloqueia a progressão até resolução.

### Four-eyes e segregação

#### DRF-RN-6-06 Four-eyes obrigatório

- Aplicabilidade: Todos.
- Enunciado: toda decisão de mesa DEVE ser aprovada em four-eyes: um analista emite parecer e um segundo papel (gerente ou supervisor) confirma ou devolve. O segundo papel NÃO DEVE ser o mesmo usuário do analista, enforced em banco conforme DRNF `SEG-RBAC-005`.

#### DRF-RN-6-07 Four-eyes por fila

- Aplicabilidade: Todos.
- Enunciado: four-eyes em N1 Cadastro DEVE ser Gerente de Cadastro. Em N2 PLD, DEVE ser Supervisor PLD. Em Fraude, DEVE ser Gerente de Fraude. Mistura de papéis entre filas NÃO É permitida.

#### DRF-RN-6-08 Segregação de deveres

- Aplicabilidade: Todos.
- Enunciado: o sistema DEVE impedir, em nível de banco, que o mesmo usuário ocupe simultaneamente dois papéis na mesma decisão (analista e supervisor, por exemplo).

### Ações na fila

#### DRF-RN-6-09 Ações possíveis

- Aplicabilidade: Todos.
- Enunciado: em cada fila, as ações possíveis DEVEM ser: Aprovar, Negar, Pendenciar, Escalar. "Escalar" move o caso para instância superior da mesma fila (por exemplo, de analista para diretor em casos especiais).

#### DRF-RN-6-10 Pendenciar

- Aplicabilidade: Todos.
- Enunciado: "Pendenciar" gera pendência formal tratada no Step 7. O caso sai da fila de análise ativa e entra em espera pela resposta.

### Kevin IA

#### DRF-RN-6-11 Narrativa automática

- Aplicabilidade: Todos.
- Enunciado: Kevin IA DEVE gerar narrativa automática para casos em N2 PLD, consolidando dados cadastrais, resultados de bureaux, histórico, hits identificados e score. A narrativa serve como insumo consultivo e NÃO DEVE substituir análise humana.

#### DRF-RN-6-12 Edição manual da narrativa

- Aplicabilidade: Todos.
- Enunciado: o analista N2 PODE editar a narrativa gerada antes de tomar a decisão. Edição DEVE ser registrada em log com versão anterior e nova versão.

### Reclassificação

#### DRF-RN-6-13 Reclassificação por N1 e N2

- Aplicabilidade: Todos.
- Enunciado: analistas N1 Cadastro e N2 PLD PODEM reclassificar o score do caso, dentro de alçadas definidas pela Diretoria PLD, conforme DRF-RN-4-28.

#### DRF-RN-6-14 Justificativa textual obrigatória

- Aplicabilidade: Todos.
- Enunciado: toda reclassificação DEVE incluir justificativa textual. Reclassificação sem justificativa NÃO DEVE ser aceita pelo sistema.

#### DRF-RN-6-15 Reclassificação pode mover entre faixas

- Aplicabilidade: Todos.
- Enunciado: reclassificação DEVE poder mover o caso entre faixas (ex: REVIEW para ALLOW, REVIEW para BLOCK), desde que dentro da alçada do analista e registrada em log.

### VIP e SLA

#### DRF-RN-6-16 VIP com SLA 4 horas

- Aplicabilidade: Todos.
- Enunciado: casos classificados como VIP DEVEM operar sob SLA de 4 horas em qualquer fila para a qual forem roteados. SLA mede o tempo da entrada na fila até a emissão de decisão final (aprovação ou negação).

#### DRF-RN-6-17 VIP sem documentação financeira

- Aplicabilidade: Todos.
- Enunciado: cliente VIP que não apresente documentação financeira comprobatória DEVE gerar hit adicional em N1 Cadastro, ainda sob SLA de 4 horas.

### PEP

#### DRF-RN-6-18 PEP direcionado a N1 Cadastro

- Aplicabilidade: Todos.
- Enunciado: PEP direto, de família ou relacionado DEVE ser roteado para N1 Cadastro com alçada da Diretoria PLD conforme CMN 3978/2020. PEP por si só NÃO DEVE ser motivo de BLOCK automático.

#### DRF-RN-6-19 PEP com e sem notoriedade

- Aplicabilidade: Todos.
- Enunciado: a classificação PEP aplica-se com ou sem notoriedade pública. Tratamento é idêntico: encaminhamento a N1 Cadastro com alçada da Diretoria PLD.

### VDO na mesa

#### DRF-RN-6-20 VDO não-VOSTRO em N1 Cadastro

- Aplicabilidade: Todos.
- Enunciado: para casos não-VOSTRO, o VDO DEVE ser calculado pelo analista N1 Cadastro no sistema SAGA/GDAE, conforme DRF-RN-5-03. Ordem entre Step 5 e Step 6 pendente de definição, ver GAP-012.

#### DRF-RN-6-21 VDO VOSTRO em N2 PLD

- Aplicabilidade: Todos.
- Enunciado: para casos VOSTRO, o VDO DEVE ser definido por N2 PLD com limite majorado conforme porte, sem SAGA/GDAE, conforme DRF-RN-5-02.

### Visibilidade

#### DRF-RN-6-22 Status canônico ao usuário externo

- Aplicabilidade: Todos.
- Enunciado: enquanto o caso estiver na mesa, o status externo exibido ao usuário (cliente ou parceiro) DEVE ser "Em Análise" (`IN_REVIEW`), conforme mapeamento em `00_apresentacao.md`. Jamais expor nome da fila, analista, score ou detalhes internos.

#### DRF-RN-6-23 Segregação de visibilidade CMP por carteira

- Aplicabilidade: Todos.
- Enunciado: analistas da CMP DEVEM ver apenas casos pertinentes ao seu escopo (papel, unidade, carteira comercial quando aplicável), conforme RBAC da DRNF Seção 3.

### Log de decisão

#### DRF-RN-6-24 Log de decisão imutável

- Aplicabilidade: Todos.
- Enunciado: toda decisão de mesa DEVE ser gravada em log imutável contendo fila, analista, aprovador four-eyes, ação (Aprovar, Negar, Pendenciar, Escalar), justificativa quando aplicável, versão da narrativa Kevin IA quando aplicável, timestamp. Retenção de 10 anos conforme DRNF `AUD-LOG-*`.

## Critérios de aceite universais

### DRF-CA-6-01 Roteamento automático por hit

- Aplicabilidade: Todos.
- Dado que um caso REVIEW chegue à mesa, quando o tipo de hit for identificado, então o caso DEVE ser roteado automaticamente para a fila correspondente (N1 Cadastro, N2 PLD ou Fraude).

### DRF-CA-6-02 Hits múltiplos e filas simultâneas

- Aplicabilidade: Todos.
- Dado que um caso dispare hits em múltiplas filas, quando o roteamento for processado, então o caso DEVE entrar em cada fila aplicável; decisão final DEVE ser consolidada antes do retorno ao Step 5.

### DRF-CA-6-03 Four-eyes impedido para mesmo usuário

- Aplicabilidade: Todos.
- Dado que um analista tente aprovar seu próprio parecer como four-eyes, quando a ação for processada, então o sistema DEVE recusar a operação em nível de banco (constraint), não apenas em UI.

### DRF-CA-6-04 Pendenciar encerra fila ativa

- Aplicabilidade: Todos.
- Dado que um analista selecione Pendenciar, quando a pendência for confirmada, então o caso DEVE sair da fila ativa e entrar em espera, com gatilho para Step 7.

### DRF-CA-6-05 Kevin IA gerado automaticamente

- Aplicabilidade: Todos.
- Dado que um caso chegue em N2 PLD, quando o analista abrir o caso, então a narrativa Kevin IA DEVE já estar gerada e disponível para consulta e edição.

### DRF-CA-6-06 Edição de narrativa com versão

- Aplicabilidade: Todos.
- Dado que o analista edite a narrativa Kevin IA, quando salvar, então log DEVE conter versão anterior, versão nova e identificação do analista.

### DRF-CA-6-07 Reclassificação com justificativa

- Aplicabilidade: Todos.
- Dado que um analista reclassifique o score, quando submeter sem justificativa textual, então o sistema DEVE recusar a operação.

### DRF-CA-6-08 VIP com SLA 4 horas

- Aplicabilidade: Todos.
- Dado que um caso VIP entre em qualquer fila, quando 4 horas transcorrerem sem decisão final, então alerta DEVE ser disparado ao supervisor da fila.

### DRF-CA-6-09 PEP em N1 sem BLOCK

- Aplicabilidade: Todos.
- Dado que PEP seja identificado, quando o caso for roteado, então DEVE ir para N1 Cadastro e NÃO DEVE haver BLOCK automático.

### DRF-CA-6-10 Status externo "Em Análise"

- Aplicabilidade: Todos.
- Dado que um caso esteja em qualquer fila da mesa, quando o status externo for consultado (API ou webhook), então o valor retornado DEVE ser "Em Análise" (`IN_REVIEW`), sem expor fila ou analista.

### DRF-CA-6-11 VDO VOSTRO por N2

- Aplicabilidade: Todos.
- Dado que o caso seja VOSTRO e chegue à mesa, quando o VDO for definido, então DEVE ser feito por N2 PLD com limite majorado conforme porte, sem uso do SAGA/GDAE.

### DRF-CA-6-12 Log de decisão com trilha completa

- Aplicabilidade: Todos.
- Dado que a mesa emita decisão final, quando o log for gravado, então DEVE conter fila, analista, four-eyes, ação, justificativa quando aplicável, versão Kevin IA quando aplicável, timestamp, retido por 10 anos.

## Saída do step

Com decisão final emitida (Aprovar ou Negar), o caso retorna ao Step 5 para execução das ações pós-decisão. Com Pendenciar, o caso segue para Step 7. Em caso de hits múltiplos, a consolidação das decisões ocorre antes do retorno.

## Cross-references

- DRNF: Seção 3 (RBAC, four-eyes, MFA), Seção 9 (auditoria e logs), Seção 10 (governança do motor, alçadas, hits parametrizáveis), `LGP-RET-*`.
- IDD: `S3` (sequência REVIEW de referência), matriz em §10, orquestração da mesa em §11.
- Registros: pendências `H-04` (critérios de hit N1 e N2), `H-05` (alçadas de reclassificação), `H-17` (mensagens); decisões `D-001` (orquestração Travelex).
- Canais: `canais/parceiro/03_gaps_a_validar.md` GAP-006 (pendências múltiplas), GAP-012 (ordem VDO); `canais/parceiro/copy/copy_deck.json` (PAR-COPY-MES-01).
