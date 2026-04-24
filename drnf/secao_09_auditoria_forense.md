# DRNF, Seção 9: Auditoria e forense

Documento de Requisitos Não Funcionais. Projeto de Onboarding Travelex Bank sobre plataforma Guardline.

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
0.2|2026-04-23|Guardline|Correções: (a) `AUD-FOR-003` descritor vago "proporcional ao volume retido" remetido a [`registros/pendencias.md`](../registros/pendencias.md) H-40 até formalização de grandeza mensurável; (b) `AUD-LOG-005` redação clarificada para explicitar que a restrição de four-eyes é enforced em BD e que tentativas rejeitadas pelo BD geram evento forense. Conversão para formato compacto; padronização de metadata.
0.1|2026-04-15|Guardline|Versão inicial.

## 9. Auditoria e forense

A plataforma de onboarding produz decisões reguladas, movimenta dado pessoal sensível e sustenta obrigações de compliance PLD. Auditoria é parte essencial desse contrato: toda decisão, toda alteração de configuração, todo acesso a dado sensível e toda ação de operador DEVE deixar trilha confiável, verificável e preservada pelo prazo legal. A seção define os regimes de log imutável de decisões, log de acesso privilegiado, integridade do Dossiê, trilha de configuração do motor, capacidade forense em incidente e retenção dos artefatos de auditoria. A relação com controles operacionais (four-eyes na mesa, aprovação em três níveis no FPP, governança de chaves, mascaramento) é de cobertura: esta seção garante que o que ocorre na plataforma possa ser reconstituído depois.

### 9.1 Princípios de auditoria

Toda ação relevante à decisão, à governança ou ao acesso a dado sensível DEVE ser registrada em log estruturado, imutável e correlacionável por `trace_id`, `request_id` e `execution_id`. Logs de auditoria são distintos de logs operacionais e de telemetria: têm retenção própria, controle de integridade e regime de acesso restrito. A plataforma NÃO DEVE permitir mecanismo operacional de alteração retroativa de log.

ID|Requisito|Nível
---|---|---
AUD-PRI-001|Logs de auditoria DEVEM ser estruturados (JSON ou equivalente), com esquema declarado, campos obrigatórios explícitos e versionamento compatível com evolução retrocompatível.|MUST
AUD-PRI-002|Logs de auditoria DEVEM ser imutáveis após gravação. Correções semânticas a posteriori (por exemplo, reclassificação de score ou emissão de decisão complementar) DEVEM ser registradas como eventos adicionais que referenciem o evento original, sem sobrescrevê-lo.|MUST
AUD-PRI-003|Logs de auditoria DEVEM incluir, em todos os eventos aplicáveis, `trace_id`, `request_id`, `execution_id`, papel do ator (quando humano), timestamp no formato canônico de §1.4.3 e contexto mínimo necessário à reconstituição.|MUST
AUD-PRI-004|Logs de auditoria DEVEM ser separados logicamente de logs operacionais e de telemetria, com políticas de acesso e de retenção próprias.|MUST
AUD-PRI-005|O acesso a logs de auditoria DEVE ser restrito a papéis explicitamente autorizados (Auditor, investigação de incidente), com registro de acesso no próprio regime de log privilegiado (`AUD-PRV-001`).|MUST

### 9.2 Log imutável de decisões do motor FPP

Toda decisão produzida pelo motor FPP DEVE ser registrada em trilha imutável, com score final, scores por stage, fatores e pesos aplicados, listas consultadas (Bloqueio, Permissão, Monitoramento, Revisão), resultado de cada bureau, versão da configuração vigente na data da decisão e caminho de roteamento subsequente. Reclassificações de score por analistas da mesa seguem o mesmo regime, com registro explícito da decisão original preservado.

ID|Requisito|Nível
---|---|---
AUD-LOG-001|Toda decisão do motor FPP DEVE gerar evento de log de decisão, contendo `execution_id`, `trace_id`, timestamp, score final, scores por stage (Blocking, Cadastro e PLD, Fraude), fatores aplicados com respectivos pesos, resultado de cada lista (Bloqueio, Permissão, Monitoramento, Revisão), identificador da versão de configuração vigente (cross-ref `GOV-VER-001`) e roteamento resultante (ALLOW, REVIEW, BLOCK).|MUST
AUD-LOG-002|O evento de log de decisão DEVE incluir o resultado consolidado de cada bureau consultado no caso, com referência ao provedor, timestamp da consulta, resposta recebida e flag de fallback quando aplicável.|MUST
AUD-LOG-003|Reclassificação de score por analista DEVE gerar evento adicional de log, com score anterior, score novo, justificativa textual obrigatória, identificador do analista responsável, papel (N1 Cadastro ou N2 PLD), identificador do supervisor em four-eyes e timestamp. O evento NÃO DEVE substituir o registro original da decisão.|MUST
AUD-LOG-004|Decisões em mesa (aprovação, reprovação, pendência, escalonamento) DEVEM gerar evento de log com identificação dos dois atores em four-eyes, papel de cada um, justificativa quando aplicável, e referência ao `execution_id` e à decisão do motor FPP que originou o caso.|MUST
AUD-LOG-005|A restrição de four-eyes entre N2 PLD e Supervisor PLD é enforced em nível de banco de dados conforme `SEG-RBAC-005`. Tentativa de violação originada pela camada de aplicação (por exemplo, mesmo usuário tentando assumir os dois papéis em um caso) DEVE ser rejeitada pelo BD e o evento da rejeição DEVE ser capturado em log forense, com `execution_id`, identificação do usuário, papel tentado, timestamp e stack de aplicação mínima, para fins de investigação de insider threat.|MUST
AUD-LOG-006|Eventos de log de decisão DEVEM ser retidos pelo prazo geral de retenção (`LGP-RET-001`, 10 anos), sem perda de integridade ao longo do período.|MUST

### 9.3 Log de acesso privilegiado

Toda ação executada por operadores com privilégio sobre dado sensível, configuração do motor, aprovação em mesa, desmascarada em log, download de Dossiê ou exportação regulada DEVE ser registrada em log de acesso privilegiado. Esse log é o substrato de investigação em insider threat (cross-ref `SEG-ATR-001..006`) e da accountability da operação.

ID|Requisito|Nível
---|---|---
AUD-PRV-001|Toda ação privilegiada na CMP e em superfícies administrativas Guardline DEVE gerar evento de log privilegiado, com identificação do usuário operador, papel, timestamp, tipo de ação (por exemplo, `dossie.download`, `score.reclassify`, `fpp.config.change`, `lgpd.unmask`, `rekyc.approve_block`), escopo do dado afetado (`execution_id`, `cliente_id`, `configuration_version`) e resultado.|MUST
AUD-PRV-002|Operações sobre a API LGPD (atendimento de direitos do titular) DEVEM gerar evento de log privilegiado conforme `LGP-DIR-006`.|MUST
AUD-PRV-003|Desmascarada de dado pessoal em log (cross-ref `SEG-LOG-004`) DEVE gerar evento de log privilegiado com campo acessado, justificativa declarada pelo operador e cadeia de aprovação quando aplicável.|MUST
AUD-PRV-004|Download de Dossiê, exportação em lote, consulta a campos sensíveis fora de contexto de caso ativo e qualquer consulta com cardinalidade anômala DEVEM gerar evento de log privilegiado.|MUST
AUD-PRV-005|Logs privilegiados DEVEM ser retidos por no mínimo 10 anos (`LGP-RET-001`), imutáveis após gravação, e protegidos contra acesso não autorizado com o mesmo rigor aplicável a dado sensível.|MUST
AUD-PRV-006|A leitura de logs privilegiados DEVE ser restrita a papéis de Auditor e investigação de incidente, com a leitura também registrada em log privilegiado (autoauditoria).|MUST

### 9.4 Integridade do Dossiê PDF

O Dossiê PDF v1 consolida o caso e serve de evidência em auditoria regulatória, contestação judicial e revisão interna. Sua integridade é garantida por hash SHA-256 armazenado em trilha imutável, e cada versão gerada ao longo do ciclo de vida do caso (inclusive após Re-KYC) é preservada em cadeia.

ID|Requisito|Nível
---|---|---
AUD-DOS-001|Cada Dossiê PDF v1 gerado DEVE ter hash SHA-256 calculado no momento de geração, armazenado em trilha append-only distinta do próprio arquivo, com timestamp de geração e identificação da versão.|MUST
AUD-DOS-002|Versões sucessivas do Dossiê (por exemplo, após Re-KYC aprovado, após reclassificação com impacto no dossiê, após inclusão de documento complementar) DEVEM ser preservadas em cadeia, sem substituição. Cada versão recebe hash próprio e referência à versão anterior.|MUST
AUD-DOS-003|A verificação de integridade do Dossiê DEVE ser possível a qualquer momento, por recomputo do hash e comparação com a trilha, retornando divergência explícita em caso de violação.|MUST
AUD-DOS-004|O Dossiê DEVE conter, no mínimo: dados cadastrais do titular, documentos apresentados com hashes individuais, sócios e UBOs quando aplicáveis, resultado do motor (score, stages, fatores, listas), consultas a bureaux, timeline cronológica de eventos do caso, decisão final e justificativa quando houver mesa, canal de origem, IP, dispositivo e geolocalização aproximada da abertura da sessão.|MUST
AUD-DOS-005|O Dossiê DEVE ser localizável por `execution_id` e por identificador do titular, sujeito aos controles de acesso de 3.7 e ao regime de log privilegiado em 9.3.|MUST
AUD-DOS-006|A entrega do Dossiê à Travelex, quando solicitada (`LGP-DOS-002`), DEVE preservar o hash e a cadeia de versões, permitindo que a controladora verifique integridade de forma independente.|MUST

### 9.5 Trilha de configuração do motor FPP

Alterações em parâmetros do motor FPP (matrizes, pesos, thresholds, listas, GoodGuys, ABR) são governadas por aprovação em três níveis conforme Seção 10. A trilha de auditoria correspondente DEVE reconstituir, a qualquer momento, qual era a configuração em vigor na data de uma decisão específica. Esse requisito é a base da capacidade de reprocessamento histórico descrita em 10.5.

ID|Requisito|Nível
---|---|---
AUD-CFG-001|Toda alteração em parâmetro configurável do FPP (matrizes de risco, pesos de fator, thresholds de decisão, listas de Bloqueio/Permissão/Monitoramento/Revisão, parâmetros GoodGuys, critérios ABR) DEVE gerar evento de log de configuração, com identificação do proponente, revisor e aprovador final (conforme `GOV-APR-001`), timestamp de cada etapa, valor anterior, valor novo e justificativa textual.|MUST
AUD-CFG-002|O evento de log de configuração DEVE incluir identificador de versão de configuração (snapshot), estável e monotônico, utilizado pelo motor FPP para marcar cada decisão com a versão vigente na data (`AUD-LOG-001`).|MUST
AUD-CFG-003|A reconstituição da configuração em vigor em data histórica DEVE ser possível a qualquer momento por consulta à trilha, retornando o snapshot completo sem ambiguidade.|MUST
AUD-CFG-004|Alterações emergenciais de configuração (hotfix regulatório, inclusão imediata de lista, correção crítica) DEVEM seguir procedimento documentado com aprovação em três níveis realizada em tempo condensado, preservando a trilha completa conforme este regime.|MUST
AUD-CFG-005|A trilha de configuração DEVE ser retida por 10 anos (`LGP-RET-001`), imutável após gravação, com o mesmo regime de acesso e proteção de logs de auditoria.|MUST

### 9.6 Capacidade forense em incidente

Em incidente de segurança, privacidade ou integridade, a plataforma DEVE permitir investigação forense completa, preservando evidências, reconstituindo cronologia, correlacionando eventos cross-boundary e gerando material apto a apresentação à autoridade competente. A capacidade é testada em exercícios periódicos e documentada em procedimento acessível aos times envolvidos.

A grandeza mensurável da latência de busca forense (por `trace_id`, em janela de 90 dias e em horizonte de 10 anos) está consolidada em [`registros/pendencias.md`](../registros/pendencias.md) H-40.

ID|Requisito|Nível
---|---|---
AUD-FOR-001|A Guardline DEVE manter procedimento documentado de preservação de evidência em incidente, cobrindo imobilização de artefatos, cópia forense, cadeia de custódia e critérios de encerramento da investigação.|MUST
AUD-FOR-002|Em incidente ativo, a plataforma DEVE permitir congelamento pontual de logs, telemetria, Dossiês e backups relevantes ao escopo investigado, impedindo descarte automático por política de retenção até liberação expressa pela investigação.|MUST
AUD-FOR-003|A reconstituição cronológica de um caso ou de um incidente DEVE ser possível por consulta correlacionada via `trace_id`, `request_id` e `execution_id`, cobrindo a plataforma Guardline, as interfaces com a Travelex e os bureaux consumidos. A grandeza mensurável do tempo de pesquisa por janela de dados está consolidada em [`registros/pendencias.md`](../registros/pendencias.md) H-40.|MUST
AUD-FOR-004|A Guardline DEVE produzir, quando solicitada em contexto de investigação conjunta com a Travelex, relatório forense estruturado com linha do tempo, atores envolvidos, evidências coletadas, hashes de integridade e conclusão técnica, em formato apto a uso pela controladora (Travelex) perante autoridade.|MUST
AUD-FOR-005|Evidências coletadas em investigação DEVEM ser retidas pelo prazo legal aplicável ao caso-base mais o prazo adicional exigido pela natureza da investigação, sem que a política geral de 10 anos reduza retenção necessária à obrigação específica.|MUST
AUD-FOR-006|Exercícios de capacidade forense DEVEM ocorrer ao menos anualmente, com cenários realistas (vazamento de credencial, acesso não autorizado, manipulação de configuração, fraude por insider), avaliando tempo de resposta, completude de evidência e qualidade do relatório produzido.|MUST

### 9.7 Retenção e proteção dos artefatos de auditoria

A retenção dos artefatos de auditoria segue o prazo mínimo de 10 anos estabelecido em `LGP-RET-001`, coerente com CMN 3978/2020 e BCB 277/2022. A proteção desses artefatos tem o mesmo nível aplicável a dado sensível em repouso, com controles independentes de acesso.

ID|Requisito|Nível
---|---|---
AUD-RET-001|Todos os artefatos de auditoria (logs de decisão, logs privilegiados, trilhas de configuração, Dossiês, relatórios forenses) DEVEM ser retidos por no mínimo 10 anos, em conformidade com `LGP-RET-001`, CMN 3978/2020 e BCB 277/2022.|MUST
AUD-RET-002|Artefatos de auditoria DEVEM ser armazenados com criptografia em repouso equivalente à aplicável a dado sensível em produção (`SEG-CRP-001`, `SEG-CRP-002`).|MUST
AUD-RET-003|A exportação de artefatos de auditoria para fora da plataforma, quando solicitada pela Travelex ou por autoridade competente, DEVE ocorrer por canal autenticado, com controle de integridade (hashes) e registro em log privilegiado.|MUST
AUD-RET-004|Tentativas de adulteração de artefatos de auditoria (modificação, exclusão fora de política, acesso não autorizado) DEVEM ser detectadas por controles de integridade e gerar alerta operacional de severidade elevada (cross-ref Anexo G).|MUST
AUD-RET-005|Após o término do prazo de retenção, os artefatos DEVEM ser eliminados de forma segura ou anonimizados de modo irreversível, conforme `LGP-RET-002`, salvo obrigação legal específica de retenção estendida.|MUST
