# DRNF, Anexo D: Testes e qualidade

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
0.2|2026-04-23|Guardline|Conversão para formato compacto; padronização de metadata. Notas adicionadas sobre pendências H-34 (SLA de patch de CVE em dependências) e H-35 (threat modeling recorrente) que evoluirão a requisitos nas próximas iterações.
0.1|2026-04-15|Guardline|Versão inicial.

## Anexo D. Testes e qualidade

Este anexo define o regime de testes automatizados, testes operacionais e avaliações de segurança que sustentam a qualidade da plataforma Guardline. A cobertura combina testes unitários, contract tests sobre APIs e webhooks, testes de integração ponta a ponta, testes de carga, simulação de falhas de bureaux, teste mensal de restore (cross-ref Seção 8), pentest semestral e red team periódico. Os resultados alimentam o relatório de auditoria semestral (Anexo C).

Dois temas evoluirão a requisitos próprios neste anexo em iterações futuras, hoje consolidados em [`registros/pendencias.md`](../../registros/pendencias.md):

- H-34: SLA de patch por severidade de CVE em dependências, com gates de CI por criticidade.
- H-35: Threat modeling como prática recorrente (cadência, metodologia, escopo e papéis).

### D.1 Princípios

Testes são parte do contrato de qualidade, não atividade discricionária. A plataforma opera pipeline de CI/CD com gates obrigatórios, produção protegida por duplo controle e exercícios periódicos de avaliação externa. Falhas em qualquer gate bloqueiam promoção.

ID|Requisito|Nível
---|---|---
TST-PRI-001|A Guardline DEVE operar pipeline de integração contínua com execução automatizada de testes unitários, contract tests, análise estática de código, verificação de vulnerabilidade em dependências e políticas de qualidade configuradas como gates obrigatórios.|MUST
TST-PRI-002|Toda alteração em código DEVE passar pelos gates de CI antes de promoção a ambiente superior. Promoção manual contornando gates NÃO DEVE ser permitida, salvo procedimento emergencial documentado com aprovação dupla.|MUST
TST-PRI-003|Resultados de testes operacionais (carga, restore, DR, pentest) DEVEM ser registrados com data, escopo, resultado, desvios identificados e plano de correção.|MUST
TST-PRI-004|Falhas em testes de produção (por exemplo, teste mensal de restore malsucedido, pentest com achado crítico) DEVEM disparar tratamento equivalente a incidente de severidade proporcional ao risco observado.|MUST

### D.2 Testes unitários e cobertura

Testes unitários cobrem o comportamento esperado de componentes individuais. A cobertura é mensurável e há gate mínimo; porém cobertura numérica isolada não é critério suficiente de qualidade, e a revisão técnica avalia pertinência dos testes escritos.

ID|Requisito|Nível
---|---|---
TST-UNT-001|A plataforma DEVE manter cobertura mínima de 80% em linhas de código para componentes que processam dado sensível, decisão ou configuração regulada (FPP, API Guardline, CMP, Kevin IA, OCR IA, serviços de criptografia e chave).|MUST
TST-UNT-002|Código sem correspondência em teste unitário, em qualquer componente, DEVE ser revisado em code review com justificativa explícita para a ausência, aceita apenas quando o comportamento for coberto por testes de integração ou contract tests.|MUST
TST-UNT-003|Testes unitários DEVEM ser determinísticos, sem dependência de serviço externo, com tempo de execução agregado compatível com pipeline ágil de CI.|MUST
TST-UNT-004|Mudanças que alterem comportamento regulado (por exemplo, lógica do motor FPP, mascaramento de PII, validação de assinatura HMAC) DEVEM adicionar ou atualizar testes unitários dedicados, refletindo o novo comportamento antes da promoção.|MUST

### D.3 Contract tests

Contract tests são a salvaguarda da fronteira entre Guardline e Travelex. Garantem que a API Guardline e os webhooks não desviem do contrato declarado em OpenAPI, e são insumo para a Travelex executar seus próprios testes de consumidor.

ID|Requisito|Nível
---|---|---
TST-CTR-001|A Guardline DEVE manter contract tests automatizados sobre a API Guardline, executando em todo pipeline de CI contra a especificação OpenAPI vigente. Desvio DEVE quebrar o build.|MUST
TST-CTR-002|A Guardline DEVE manter contract tests sobre os webhooks emitidos, validando payload, headers, assinatura HMAC, timestamp e forma dos eventos canônicos (`INT-WHK-004`).|MUST
TST-CTR-003|A Guardline DEVE expor suite de contract tests referência à Travelex, permitindo que a integradora valide comportamento do próprio consumidor antes de promoção.|MUST
TST-CTR-004|Alterações retrocompatíveis na API e em webhooks DEVEM adicionar casos em contract tests cobrindo o novo comportamento. Alterações não retrocompatíveis DEVEM provocar fork da suite para a nova versão maior, com manutenção da suite anterior pelo período de convívio definido em `INT-VER-002`.|MUST

### D.4 Testes de integração ponta a ponta

Testes de integração ponta a ponta validam fluxos completos de onboarding, desde criação de sessão até emissão de webhook. Rodam em ambiente dedicado com mocks controlados para Travelex e bureaux, replicando cenários críticos: aprovação automática, REVIEW com aprovação em mesa, BLOCK, pendência com resposta, Re-KYC com atualização cadastral.

ID|Requisito|Nível
---|---|---
TST-INT-001|A Guardline DEVE manter suite de testes de integração ponta a ponta que cubra, no mínimo, os seguintes cenários canônicos: onboarding com desfecho ALLOW automático; onboarding com desfecho BLOCK automático; onboarding com REVIEW por N1 Cadastro aprovado em four-eyes; onboarding com REVIEW por N2 PLD aprovado em four-eyes; onboarding com REVIEW por Fraude com rejeição; fluxo de pendência com resposta do cliente e reanálise; Re-KYC completo com atualização cadastral e recálculo de risco; encerramento de conta com propagação a SOCC, Matera e Change.|MUST
TST-INT-002|Testes de integração DEVEM incluir cenários de falha: timeout em bureau, erro 5xx em API Travelex, webhook com ack atrasado, biometria com score insuficiente, device posture rejeitado, assinatura HMAC inválida.|MUST
TST-INT-003|Testes de integração DEVEM ser executados em pipeline de CI antes da promoção a produção, com tempo de execução total dimensionado para não inviabilizar ciclo ágil. Subconjunto crítico DEVE rodar em cada build; suite completa, em build noturno ou por demanda.|MUST
TST-INT-004|Mocks para Travelex e bureaux DEVEM refletir comportamento contratual real, atualizados sempre que a contraparte alterar contrato (cross-ref `INT-VER-003` e `DEP-TVX-002`).|MUST

### D.5 Testes de carga

Testes de carga avaliam a capacidade da plataforma sob volumes esperados e em picos sazonais declarados pela Travelex. São executados periodicamente e antes de mudanças estruturais (arquitetura, capacidade, novas cargas de trabalho).

ID|Requisito|Nível
---|---|---
TST-CRG-001|A Guardline DEVE executar testes de carga ao menos trimestralmente, com volumes alinhados ao throughput-alvo acordado com a Travelex (cross-ref Seção 7 e [`registros/incertezas.md`](../../registros/incertezas.md) J-01).|MUST
TST-CRG-002|Testes de carga DEVEM cobrir, no mínimo, os endpoints de criação de sessão, submissão de step do ONP, consulta de execução, recebimento de webhook, operações de mesa na CMP e disparo de eventos ao motor FPP.|MUST
TST-CRG-003|Resultados DEVEM reportar latência em percentis (P50, P95, P99), taxa de erro, saturação de recursos observada e comportamento de auto-scaling. Desvios em relação aos SLOs declarados na Seção 7 DEVEM ser tratados como falha de teste.|MUST
TST-CRG-004|Antes de mudança estrutural em capacidade (por exemplo, rearquitetura de componente, mudança de tecnologia de banco, introdução de cache de camada nova), teste de carga dedicado DEVE ser executado com plano específico e aprovação de engenharia.|MUST
TST-CRG-005|Testes de carga DEVERIAM incluir exercício de picos sazonais (campanha, fim de ano, janela de Re-KYC em massa) com volume alinhado ao pico esperado acrescido de folga mínima de 30% (cross-ref `PRF-TPS-001`).|SHOULD

### D.6 Pentest semestral e red team

Pentest cobre vulnerabilidades tipicamente exploráveis em superfície exposta. Red team simula adversário determinado, avaliando capacidade de detecção e resposta da Guardline. Ambos geram achados classificados por severidade, com plano de remediação rastreável.

ID|Requisito|Nível
---|---|---
TST-PEN-001|A Guardline DEVE executar pentest independente, por terceiro qualificado, ao menos semestralmente, cobrindo API Guardline, ONP, CMP, interfaces administrativas e integração com Travelex (quando a integradora autorizar escopo conjunto).|MUST
TST-PEN-002|Achados de pentest DEVEM ser classificados por severidade (crítico, alto, médio, baixo), com plano de remediação documentado e prazos por severidade (tipicamente crítico em até 15 dias, alto em até 45 dias, médio em até 90 dias, baixo em ciclo de backlog).|MUST
TST-PEN-003|Pentest DEVE incluir verificação dos controles da Seção 3 (TLS, mTLS, criptografia em repouso, MFA, RBAC, CSP, device posture), da Seção 4 (mascaramento, PII em logs) e da Seção 5 (assinatura HMAC, idempotência, validação de payload).|MUST
TST-PEN-004|A Guardline DEVERIA executar exercício de red team ao menos anualmente, com cenários realistas de adversário externo, insider threat e atacante com acesso intermediário comprometido.|SHOULD
TST-PEN-005|Resultados de pentest e red team DEVEM ser reportados no relatório de auditoria semestral (`REP-AUD-002`), com achados de severidade elevada antecipados conforme `REP-AUD-005`.|MUST

### D.7 Testes operacionais

Testes operacionais cobrem mecanismos que só fazem sentido em execução real: restore de backup, failover de região, simulação de falha de bureau, simulação de alteração de configuração do motor. A cadência mínima é mensal para restore; demais seguem cadência definida nas seções correspondentes.

ID|Requisito|Nível
---|---|---
TST-OPR-001|Teste de restore de backup DEVE ser executado mensalmente (cross-ref `DSP-BKP-006`), com registro de tempo observado, integridade do dado restaurado e correção de falha identificada.|MUST
TST-OPR-002|Exercício de failover regional DEVE ser executado ao menos anualmente (cross-ref `DSP-DR-006`), validando RTO e RPO declarados.|MUST
TST-OPR-003|Simulação de falha de bureau DEVE ser executada ao menos trimestralmente, cobrindo ao menos um bureau de cada categoria (bloqueante, fallback gracioso com par recíproco, fallback gracioso isolado), validando comportamento de circuit breaker, retry e fallback.|MUST
TST-OPR-004|Simulação de alteração de configuração do motor FPP no ambiente de simulação (cross-ref `GOV-SIM-001`) DEVE ser parte do fluxo padrão de promoção de configuração.|MUST
TST-OPR-005|Resultados de testes operacionais DEVEM ser registrados e compor o relatório de auditoria semestral. Achados críticos DEVEM ser tratados com prioridade equivalente a incidente de produção.|MUST
