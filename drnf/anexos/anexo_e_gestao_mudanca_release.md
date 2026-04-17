# DRNF, Anexo E: Gestão de mudança e release

**Documento de Requisitos Não Funcionais**
**Projeto de Onboarding Travelex Bank sobre plataforma Guardline**

## Controle do documento

| Campo | Valor |
|---|---|
| Versão | 0.1 |
| Data | 2026-04-15 |
| Status | Em elaboração |
| Autoria | Guardline |

---

## Anexo E. Gestão de mudança e release

Este anexo define o regime de deploy, rollback, feature flags, comunicação de mudança à Travelex e promoção entre ambientes. A governança de configuração do motor FPP (alterações parametrizáveis em runtime) é tratada em separado na Seção 10 e NÃO é objeto deste anexo. Aqui trata-se de mudança de software: novas versões de código, alterações estruturais de infraestrutura, evolução do contrato de API (cross-ref Seção 5), correção emergencial e release planejado.

### E.1 Princípios

Mudança em produção é evento planejado, auditável, reversível e previamente comunicado. A plataforma favorece releases frequentes e incrementais a release grandes e raros, reduzindo risco unitário. Rollback é capacidade sempre disponível e sua ausência é impeditivo para promoção.

| ID | Requisito | Nível |
|---|---|---|
| MUD-PRI-001 | Toda mudança em produção DEVE ser registrada, auditável e associada a uma versão identificável (por exemplo, tag de release, hash de commit, identificador de pipeline). | MUST |
| MUD-PRI-002 | Toda mudança DEVE ter plano de rollback documentado, testado em ambiente anterior à produção e acessível ao plantão no momento do deploy. | MUST |
| MUD-PRI-003 | A ausência de capacidade demonstrável de rollback DEVE impedir a promoção até que o plano seja estabelecido. | MUST |
| MUD-PRI-004 | Mudanças estruturais com impacto sobre contrato de API (Seção 5) DEVEM seguir a política de versionamento em `INT-VER-001` e a comunicação de 90 dias em `INT-VER-003`. | MUST |

### E.2 Janelas de deploy e blackout periods

Deploys ocorrem em janelas definidas, com blackout em períodos de alto risco operacional (fim de mês, vésperas de feriado, janelas críticas da Travelex). A preservação da experiência do cliente final e a redução de sobrecarga ao plantão informam a escolha das janelas.

| ID | Requisito | Nível |
|---|---|---|
| MUD-JAN-001 | Deploys em produção DEVEM ser realizados em janelas declaradas, tipicamente de segunda a quinta-feira, em horário comercial, salvo deploy urgente documentado. | MUST |
| MUD-JAN-002 | Blackout periods DEVEM ser declarados em calendário conjunto com a Travelex, cobrindo pelo menos: últimos 2 dias úteis e primeiros 2 dias úteis do mês; vésperas e dias de feriado nacional brasileiro; janelas críticas declaradas pela Travelex em adendo (por exemplo, fim de ano). | MUST |
| MUD-JAN-003 | Durante blackout, apenas deploys classificados como emergenciais (correção de incidente ativo, patch de segurança com CVE crítico, ajuste regulatório compulsório) são permitidos, com aprovação dupla e comunicação prévia à Travelex. | MUST |
| MUD-JAN-004 | Sextas-feiras à tarde e véspera de feriado não DEVERIAM ser utilizadas para deploys de escopo médio ou grande, mesmo fora de blackout formal, reduzindo risco de incidente fora do horário comercial de resposta. | SHOULD |

### E.3 Pré-aviso à Travelex

Mudanças que afetam a Travelex (contrato de API, comportamento de webhook, cronograma de manutenção, alterações em fluxo observável) são comunicadas com antecedência proporcional ao impacto. O canal e o formato são acordados em adendo.

| ID | Requisito | Nível |
|---|---|---|
| MUD-AVS-001 | Releases de grande escopo (alteração de contrato de API, mudança em comportamento observável de webhook, alteração estrutural de fluxo) DEVEM ser comunicados à Travelex com antecedência mínima de 72 horas, com descrição da mudança, impacto esperado, janela de deploy e plano de rollback. | MUST |
| MUD-AVS-002 | Alteração de contrato de API segue antecedência de 90 dias conforme `INT-VER-003`, com janela de 72 horas adicional para aviso de deploy efetivo dentro da janela contratada. | MUST |
| MUD-AVS-003 | Releases de escopo médio (correção de bug observável pela Travelex, melhorias que alteram telemetria) DEVEM ser comunicados com antecedência mínima de 24 horas. | MUST |
| MUD-AVS-004 | Releases de escopo reduzido (correção interna, ajuste de infraestrutura sem impacto observável) DEVEM ser registrados em changelog e comunicados por consolidação (por exemplo, sumário semanal), sem exigência de aviso individual. | MUST |
| MUD-AVS-005 | Deploys emergenciais DEVEM ser comunicados à Travelex no menor intervalo possível, incluindo o cenário de deploy imediatamente seguido de notificação retrospectiva quando a urgência o justificar. Post-mortem subsequente (Anexo G) cobre a justificativa e o aprendizado. | MUST |

### E.4 Feature flags e dark launches

Feature flags permitem entregar código em produção com ativação controlada, reduzindo risco e permitindo rollback instantâneo sem novo deploy. Dark launch permite exercitar código novo em produção sem efeito observável, antes da ativação para usuários.

| ID | Requisito | Nível |
|---|---|---|
| MUD-FLG-001 | A Guardline DEVE operar mecanismo de feature flags com ativação e desativação em runtime, sem exigência de novo deploy. | MUST |
| MUD-FLG-002 | Mudanças com risco de regressão observável DEVEM ser entregues atrás de feature flag, com rampa gradual de ativação e métricas de saúde acompanhadas em cada etapa da rampa. | MUST |
| MUD-FLG-003 | Dark launch de código novo em produção DEVERIA ser utilizada para validar comportamento antes da ativação, especialmente em mudanças de motor FPP, OCR IA e integração com bureaux. | SHOULD |
| MUD-FLG-004 | Feature flags DEVEM ter ciclo de vida declarado: data esperada de remoção após ativação total, responsável pela remoção, e alerta quando flag persistir além da data declarada. Flag órfã em código é dívida técnica a ser quitada. | MUST |
| MUD-FLG-005 | Alteração de feature flag em produção DEVE gerar evento em log privilegiado (`AUD-PRV-001`), com identificação do operador, flag alterada, valor anterior e valor novo. | MUST |

### E.5 Rollback automático

Rollback é preferencialmente automático, disparado por gates de saúde pós-deploy. Rollback manual é sempre possível, executável por plantão com autoridade apropriada.

| ID | Requisito | Nível |
|---|---|---|
| MUD-RBK-001 | Deploys em produção DEVEM ser acompanhados de monitoramento automático de saúde nos primeiros minutos após promoção, avaliando métricas técnicas (latência, taxa de erro, saturação) e métricas de negócio críticas (taxa de decisões em erro, falha em autenticação). | MUST |
| MUD-RBK-002 | Gates de saúde pós-deploy DEVEM disparar rollback automático quando limiares forem excedidos em janela curta, sem depender de julgamento humano em primeiro plano. | MUST |
| MUD-RBK-003 | Rollback manual DEVE ser executável por engenharia de plantão com autoridade apropriada, por comando documentado, com efeito em janela de minutos. | MUST |
| MUD-RBK-004 | Rollback, automático ou manual, DEVE gerar evento em log privilegiado e alerta operacional, com análise causal subsequente registrada em post-mortem quando o rollback decorrer de incidente. | MUST |
| MUD-RBK-005 | Rollbacks que exijam reversão de migração de dados DEVEM seguir plano específico aprovado previamente, preservando integridade do dado em ambas as direções. | MUST |

### E.6 Promoção sandbox para produção com duplo controle

Promoção entre ambientes segue princípio de duplo controle. A pessoa que propõe a mudança não PODE ser a mesma que aprova o deploy em produção. O controle é enforced em ferramenta de CI/CD, não apenas em processo declarativo.

| ID | Requisito | Nível |
|---|---|---|
| MUD-PRM-001 | Toda promoção de sandbox para produção DEVE ter ao menos dois atores distintos: o proponente (autor da mudança, responsável pela verificação em ambientes anteriores) e o aprovador (engenheiro com autoridade de promoção a produção). | MUST |
| MUD-PRM-002 | A separação entre proponente e aprovador DEVE ser enforced em ferramenta de CI/CD, impedindo tecnicamente que o mesmo usuário ocupe ambos os papéis. | MUST |
| MUD-PRM-003 | Credenciais de acesso à produção para deploy DEVEM ser distintas das credenciais de desenvolvimento e de sandbox, com rotação conforme `SEG-KEY-006` e acesso restrito a papel declarado. | MUST |
| MUD-PRM-004 | A promoção DEVE registrar, em log privilegiado, identificação do proponente, aprovador, versão promovida, timestamp, janela de deploy e resultado observado. | MUST |
| MUD-PRM-005 | Dados de produção NÃO DEVEM atravessar o sentido oposto (produção para sandbox), em aderência a `ARQ-ENV-003`. | MUST |

### E.7 Changelog por release

Cada release tem changelog formal: descrição, classificação, impacto observável, dependências de contrato, referência a incidentes tratados. O changelog é entregável permanente e serve de rastreabilidade histórica.

| ID | Requisito | Nível |
|---|---|---|
| MUD-CHG-001 | Cada release de plataforma Guardline DEVE ter changelog formal, publicado no canal acordado com a Travelex e retido em trilha versionada. | MUST |
| MUD-CHG-002 | O changelog DEVE incluir: identificador único da release, data de deploy, escopo (grande, médio, reduzido, emergencial), descrição das alterações, classificação retrocompatível ou breaking, impacto observável, dependências de contrato e referências a incidentes ou achados tratados. | MUST |
| MUD-CHG-003 | Releases de contrato de API (Seção 5) DEVEM referenciar explicitamente o changelog do contrato (`INT-VER-007`), preservando a rastreabilidade entre evolução de software e evolução de contrato. | MUST |
| MUD-CHG-004 | Em release emergencial, o changelog pode ser publicado retrospectivamente, no prazo de até 24 horas após a estabilização, preservando a obrigação de registro histórico. | MUST |
