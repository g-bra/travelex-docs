# DRNF, Seção 10: Governança de configuração do motor

**Documento de Requisitos Não Funcionais**
**Projeto de Onboarding Travelex Bank sobre plataforma Guardline**

## Controle do documento

| Campo | Valor |
|---|---|
| Versão | 0.1 |
| Data | 2026-04-15 |
| Status | Em elaboração |
| Autoria | Guardline |

## Histórico de alterações

| Versão | Data | Autor | Alterações |
|---|---|---|---|
| 0.1 | 2026-04-15 | Guardline | Versão inicial |

---

## 10. Governança de configuração do motor

O motor FPP é parametrizável em runtime, por decisão do DRF e por necessidade operacional: a matriz de fatores, os pesos, os thresholds de decisão, as listas de Bloqueio, Permissão, Monitoramento e Revisão, os parâmetros de GoodGuys e a classificação ABR DEVEM poder ser ajustados sem deploy de código. A contrapartida é governança estrita: toda alteração passa por três níveis de aprovação sequenciais, com trilha de auditoria completa, snapshot numerado e capacidade de reprocessar um caso histórico exatamente com a configuração vigente na data original da decisão. Esta seção estabelece os requisitos estruturais desse regime. A trilha técnica correspondente está na Seção 9 e o Anexo K trata aprofundamentos ainda pendentes de formalização.

### 10.1 Princípios de governança

Configurar o motor é decisão operacional com consequência regulatória. A Travelex, como controladora, detém a autoridade final sobre regras e parâmetros; a Guardline provê o mecanismo, a segregação de papéis e a auditoria. Toda alteração é identificável, reversível, reprocessável e associável a um ator humano em cada etapa do fluxo de aprovação.

| ID | Requisito | Nível |
|---|---|---|
| GOV-PRI-001 | Toda configuração do motor FPP sujeita a alteração em runtime DEVE ser explicitamente declarada como tal, com escopo, tipo de valor, limites de domínio (quando aplicáveis) e efeito sobre o pipeline de decisão documentado. | MUST |
| GOV-PRI-002 | Alterações de configuração NÃO DEVEM exigir deploy de código nem reinício de componente, e DEVEM ter efeito observável em janela definida após aprovação final (tipicamente inferior a 5 minutos em produção). | MUST |
| GOV-PRI-003 | A autoridade final sobre parâmetros regulatórios (matrizes, pesos, thresholds, listas, ABR) pertence à Travelex como controladora. A Guardline operacionaliza a alteração, provê a interface de governança e garante a trilha de auditoria. | MUST |
| GOV-PRI-004 | Alterações de configuração DEVEM ser reversíveis por rollback explícito, com preservação do histórico e sem perda de rastreabilidade sobre decisões intermediárias tomadas sob a configuração que se pretende reverter. | MUST |

### 10.2 Escopo da configuração em runtime

O conjunto de parâmetros configuráveis cobre todos os elementos do pipeline FPP cujo ajuste é esperado ao longo do ciclo de vida operacional, sem alteração de código. Parâmetros fora desse escopo (por exemplo, estrutura de pipeline, novos stages, integração com novo bureau) exigem release de software e seguem a política de versionamento da API em 5.2.

| ID | Requisito | Nível |
|---|---|---|
| GOV-ESC-001 | Integram o escopo de configuração runtime do FPP, no mínimo: matrizes de risco por perfil (fatores e pesos), thresholds de decisão (ALLOW, REVIEW, BLOCK), thresholds permissivos aplicados quando GoodGuys for acionado, conteúdo das listas de Bloqueio, Permissão, Monitoramento e Revisão, classificação ABR por atividade (proibida, sensível, especial), parâmetros de detecção de anomalia comportamental (Seção 3.13) e parâmetros de refresh de listas restritivas (Seção 8.7). | MUST |
| GOV-ESC-002 | Cada parâmetro configurável DEVE ter tipo declarado, limites de domínio quando aplicáveis (por exemplo, peso entre 0 e um máximo definido) e dependências explícitas com outros parâmetros (por exemplo, soma dos pesos em uma matriz DEVE manter consistência com a escala declarada). | MUST |
| GOV-ESC-003 | Alterações em parâmetros fora do escopo runtime (estrutura de matriz, inclusão de stage, novo bureau, novo canal de decisão) NÃO PERTENCEM a esta seção e DEVEM seguir o ciclo de release de software, com versionamento de API e aprovação conforme Seção 5. | MUST |
| GOV-ESC-004 | Alterações em parâmetros com impacto regulatório relevante (por exemplo, thresholds que reclassificam casos de REVIEW para ALLOW ou para BLOCK em escala significativa) DEVEM gerar alerta dedicado a compliance Travelex, além do trânsito normal por aprovação em três níveis. | MUST |

### 10.3 Fluxo de aprovação em três níveis

Toda alteração de configuração passa por três níveis sequenciais: proposição por analista autorizado, revisão por supervisor e aprovação final por administrador. A separação de papéis é enforced em RBAC (Seção 3) e nenhum usuário PODE ocupar simultaneamente dois papéis na mesma alteração.

| ID | Requisito | Nível |
|---|---|---|
| GOV-APR-001 | Toda alteração de configuração runtime do FPP DEVE seguir fluxo de aprovação em três níveis sequenciais: proposição por analista autorizado, revisão por supervisor, aprovação final por administrador. Cada etapa é executada por usuário distinto. | MUST |
| GOV-APR-002 | A proposição DEVE incluir descrição textual da alteração, justificativa, valor anterior, valor proposto, análise de impacto estimado (volume esperado de casos afetados, classes de risco envolvidas) e referência a documento regulatório ou decisão de compliance quando aplicável. | MUST |
| GOV-APR-003 | A revisão pelo supervisor DEVE avaliar consistência técnica (tipo, domínio, dependências entre parâmetros conforme `GOV-ESC-002`), coerência com a justificativa apresentada e aderência a regras internas de compliance. O supervisor PODE rejeitar, solicitar ajuste ou encaminhar para aprovação final. | MUST |
| GOV-APR-004 | A aprovação final pelo administrador DEVE confirmar autoridade de mudança, avaliar escopo sistêmico da alteração e registrar decisão. Somente após a aprovação final a configuração é efetivada em runtime. | MUST |
| GOV-APR-005 | O mesmo usuário NÃO DEVE ocupar mais de um dos três papéis (proponente, revisor, aprovador final) em uma mesma alteração. A restrição é enforced em nível de banco de dados, simétrica a `SEG-RBAC-005` no contexto de decisão de mesa. | MUST |
| GOV-APR-006 | Etapas de aprovação DEVEM exigir autenticação em passo step-up conforme `SEG-SES-002`, com reautenticação MFA imediatamente antes do registro da aprovação. | MUST |
| GOV-APR-007 | Alterações emergenciais, quando a urgência for incompatível com o fluxo padrão, DEVEM seguir procedimento acelerado documentado, preservando os três níveis de aprovação em tempo condensado e registrando explicitamente a condição emergencial em trilha (`AUD-CFG-004`). Procedimento emergencial NÃO PODE ser invocado para contornar segregação de papéis. | MUST |
| GOV-APR-008 | Cada etapa do fluxo DEVE gerar evento de log de configuração conforme `AUD-CFG-001`, com identificação do ator, papel, timestamp, decisão tomada e eventuais observações registradas. | MUST |

### 10.4 Versionamento de configuração

A configuração do motor é versionada em snapshots numerados, estáveis e monotônicos. Cada snapshot é consulta-integral em qualquer momento, independentemente da configuração corrente. Decisões do motor FPP referenciam o snapshot em vigor na data da decisão, permitindo reprocessamento histórico com fidelidade.

| ID | Requisito | Nível |
|---|---|---|
| GOV-VER-001 | Cada snapshot de configuração DEVE ter identificador único, monotônico e estável, atribuído no momento da aprovação final pelo administrador (`GOV-APR-004`). | MUST |
| GOV-VER-002 | Toda decisão emitida pelo motor FPP DEVE ser marcada com o identificador do snapshot vigente no momento da decisão (cross-ref `AUD-LOG-001`). | MUST |
| GOV-VER-003 | Snapshots DEVEM ser exportáveis em formato estruturado (JSON, com esquema declarado) para fins de auditoria externa, revisão regulatória e reprocessamento. A exportação preserva todos os parâmetros e as dependências. | MUST |
| GOV-VER-004 | A retenção de snapshots DEVE ser de no mínimo 10 anos, alinhada a `LGP-RET-001` e a `AUD-CFG-005`, sem descarte seletivo de snapshots intermediários. | MUST |
| GOV-VER-005 | Rollback para snapshot anterior é operação de configuração, segue o mesmo fluxo de aprovação em três níveis (`GOV-APR-001`) e gera novo snapshot com indicação explícita de que se trata de reversão, preservando os snapshots intermediários. | MUST |

### 10.5 Reprocessamento de caso com configuração histórica

A plataforma DEVE permitir que um caso histórico seja reavaliado pelo motor FPP usando a configuração vigente na data original da decisão. Esse requisito sustenta contestação regulatória, revisão de conformidade e resposta a auditoria. A capacidade se apoia na combinação de snapshot de configuração (10.4) e trilha imutável de decisão (9.2).

| ID | Requisito | Nível |
|---|---|---|
| GOV-REP-001 | A plataforma DEVE oferecer, a papéis autorizados, capacidade de reexecutar o pipeline FPP sobre um caso histórico, utilizando o snapshot de configuração vigente na data original da decisão e os dados do caso preservados em trilha. | MUST |
| GOV-REP-002 | O reprocessamento DEVE produzir resultado comparável ao resultado original, com relatório de divergência quando aplicável (por exemplo, bureau indisponível na reexecução, documento não mais acessível), sem alterar o registro histórico da decisão original. | MUST |
| GOV-REP-003 | O reprocessamento com configuração histórica DEVE ser ação explícita, registrada em log privilegiado (`AUD-PRV-004`), com justificativa declarada e identificação do ator. | MUST |
| GOV-REP-004 | A plataforma DEVE também oferecer reprocessamento com a configuração corrente sobre caso histórico, como operação distinta, usada por exemplo para avaliar o efeito de uma mudança de parâmetro em base existente. O resultado DEVE ser claramente rotulado como simulação, sem alterar o caso original. | MUST |

### 10.6 Ambiente de simulação antes de promoção

Alterações de configuração DEVEM ser avaliadas em ambiente de simulação antes da aprovação final, medindo o impacto esperado sobre uma amostra representativa da base. A simulação é insumo obrigatório da aprovação em `GOV-APR-004` para alterações com potencial de impacto relevante.

| ID | Requisito | Nível |
|---|---|---|
| GOV-SIM-001 | A plataforma DEVE oferecer ambiente de simulação que permita aplicar uma proposta de configuração sobre amostra representativa de casos históricos, produzindo relatório de impacto (volume de casos afetados, distribuição de decisões ALLOW, REVIEW, BLOCK, comparação com decisão original). | MUST |
| GOV-SIM-002 | O ambiente de simulação NÃO DEVE alterar o estado de produção nem emitir webhooks ou comunicações a clientes. Simulações são internas e auditáveis. | MUST |
| GOV-SIM-003 | Alterações com potencial de impacto relevante, conforme critério definido em adendo (por exemplo, mudança em threshold de decisão, inclusão de fator com peso significativo, ampliação de lista de Bloqueio), DEVEM incluir resultado de simulação na proposta (`GOV-APR-002`), como insumo obrigatório à revisão e à aprovação final. | MUST |
| GOV-SIM-004 | Resultados de simulação DEVEM ser anexados ao evento de log de configuração correspondente (`AUD-CFG-001`), preservando rastreabilidade entre decisão de aprovação e evidência que a sustentou. | MUST |
| GOV-SIM-005 | A simulação DEVE respeitar o regime de proteção de dados aplicável ao dado em produção: acesso restrito, mascaramento em relatórios agregados quando pertinente, sem exposição de dado pessoal identificável em canais não autorizados. | MUST |
