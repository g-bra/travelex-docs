# DRNF, Seção 4: Privacidade e LGPD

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
0.2|2026-04-23|Guardline|Correção em `LGP-DIR-002`: o SLA interno da Guardline passa a ser de 15 dias corridos, alinhado à interpretação consolidada da ANPD sobre o art. 19 da LGPD. Conversão para formato compacto; padronização de metadata; atualização de cross-references.
0.1|2026-04-15|Guardline|Versão inicial.

## 4. Privacidade e LGPD

A plataforma processa identidade, biometria, documentos pessoais, dados financeiros e resultados de consultas a bureaux. O conjunto é, em sua maior parte, dado pessoal sob tutela da Lei Geral de Proteção de Dados (LGPD, Lei nº 13.709/2018), com parcela significativa de dado sensível (biometria, LGPD art. 5º II) que exige proteção adicional. A seção organiza o relacionamento controlador-operador entre Travelex e Guardline, fixa as bases legais e as finalidades admitidas, disciplina os princípios de minimização e retenção, estabelece o canal formal de atendimento aos direitos do titular e trata os casos específicos de armazenamento de biometria, custódia do Dossiê e transferências internacionais.

O regime de segurança técnica que sustenta estes controles (criptografia em repouso, gestão de chaves, mascaramento em logs, device posture) está na Seção 3 e é referenciado aqui por ID estável sem duplicação. As obrigações de trilha de auditoria e acesso privilegiado aparecem na Seção 9.

### 4.1 Papéis e relacionamento controlador-operador

No contexto do projeto, a Travelex é a controladora dos dados pessoais (LGPD arts. 5º VI, 6º, 38) e responde pelas decisões sobre o tratamento. A Guardline é a operadora (LGPD arts. 5º VII, 39) e trata dados exclusivamente conforme instruções documentadas da controladora. A Guardline, por sua vez, subcontrata tratamento específico a bureaux externos, provedores de biometria, serviços de KMS/HSM, armazenamento e observabilidade, sempre com anuência contratual da Travelex e vinculação dos subcontratados ao mesmo padrão de proteção aqui estipulado.

ID|Requisito|Nível
---|---|---
LGP-OPR-001|A Travelex DEVE atuar como controladora (LGPD art. 5º VI), respondendo pelas decisões sobre o tratamento de dados pessoais dos titulares.|MUST
LGP-OPR-002|A Guardline DEVE atuar como operadora (LGPD art. 5º VII), tratando dados exclusivamente conforme instruções documentadas da Travelex e nos limites da finalidade declarada.|MUST
LGP-OPR-003|A Guardline NÃO DEVE utilizar dados pessoais tratados em nome da Travelex para finalidades próprias (marketing, perfilamento comercial, enriquecimento de bases de outros clientes, treinamento de modelos de IA com dados identificáveis).|MUST
LGP-OPR-004|Toda subcontratação de tratamento (bureaux externos, provedores de biometria, KMS/HSM, armazenamento, observabilidade) DEVE ser previa e contratualmente autorizada pela Travelex, com lista de subcontratados mantida atualizada pela Guardline e disponível à controladora.|MUST
LGP-OPR-005|A Guardline DEVE vincular cada subcontratado às mesmas obrigações de proteção de dados aplicáveis à operadora neste DRNF, conforme LGPD art. 39, parágrafo único.|MUST
LGP-OPR-006|Em encerramento do contrato entre Travelex e Guardline, a Guardline DEVE cessar o tratamento de dados pessoais, entregar os dados conforme formato acordado em adendo de encerramento e eliminar cópias remanescentes após confirmação da Travelex, observadas as obrigações legais de retenção (`LGP-RET-001`).|MUST

### 4.2 Bases legais e finalidade

As hipóteses de tratamento aplicáveis ao projeto, derivadas dos arts. 7º e 11 da LGPD, são tipicamente: execução de contrato e procedimentos preliminares (art. 7º V) para a coleta dos dados necessários ao onboarding e à prestação do serviço; cumprimento de obrigação legal ou regulatória (art. 7º II) para os controles PLD, KYC, KYB, FATCA/CRS e a retenção decenal; proteção ao crédito e prevenção à fraude (art. 7º X) para as consultas a bureaux e as análises de risco; exercício regular de direitos (art. 7º VI) quando pertinente a defesa em esfera administrativa ou judicial; e consentimento (arts. 7º I e 8º) apenas quando nenhuma das hipóteses anteriores se aplica. Para dados sensíveis, como biometria, o tratamento fundamenta-se tipicamente no art. 11, II, alíneas específicas (cumprimento de obrigação regulatória e prevenção à fraude).

ID|Requisito|Nível
---|---|---
LGP-BSL-001|Cada operação de tratamento realizada na plataforma Guardline DEVE ter base legal explicitamente identificada entre as hipóteses da LGPD e finalidade específica declarada, documentadas em registro de operações de tratamento (ROPA).|MUST
LGP-BSL-002|A Guardline DEVE manter ROPA atualizado cobrindo todas as operações realizadas em nome da Travelex, disponível à controladora em todo momento e à ANPD mediante solicitação legítima.|MUST
LGP-BSL-003|A finalidade declarada DEVE corresponder estritamente ao caso de uso de onboarding, compliance PLD, prevenção à fraude, comunicação com o cliente e auditoria regulatória. Usos adicionais exigem nova base legal, atualização do ROPA e, quando aplicável, comunicação ao titular.|MUST
LGP-BSL-004|Dados sensíveis (LGPD art. 5º II), em especial biometria, DEVEM ter tratamento fundamentado em base legal específica do art. 11 LGPD, documentada no ROPA com referência ao dispositivo regulatório que o fundamenta.|MUST
LGP-BSL-005|A Guardline DEVE manter evidência técnica de cada consentimento coletado, quando esta for a base legal aplicável, com timestamp, hash do conteúdo consentido, endereço IP, geolocalização aproximada e identificador do titular, observando o regime de retenção aplicável.|MUST

### 4.3 Minimização

Coleta-se o estritamente necessário à finalidade. O princípio aplica-se à definição dos formulários, dos campos obrigatórios e dos dados solicitados aos bureaux. Campos que deixem de contribuir à decisão de onboarding, ao compliance ou ao relacionamento operacional são removidos. A minimização convive com a retenção decenal prevista em `LGP-RET-001`: a retenção é obrigação legal e cobre o que foi legitimamente coletado, sem autorizar a coleta expansiva.

ID|Requisito|Nível
---|---|---
LGP-MIN-001|A coleta de dados pessoais DEVE se limitar ao estritamente necessário à finalidade declarada. Campos que não alimentem decisão de onboarding, controle de compliance ou relacionamento operacional NÃO DEVEM ser solicitados.|MUST
LGP-MIN-002|A Guardline DEVE revisar periodicamente o conjunto de campos coletados em cada fluxo, removendo os que deixem de contribuir à finalidade. A revisão DEVERIA ocorrer ao menos anualmente e em toda alteração material do DRF.|MUST
LGP-MIN-003|Campos opcionais DEVEM permanecer opcionais no tratamento subsequente. O fato de o titular responder a campo opcional NÃO DEVE ser usado como condicionante implícito de decisão, sob pena de contornar a lógica da escolha.|MUST
LGP-MIN-004|Consultas a bureaux DEVEM ser parametrizadas ao mínimo necessário para a finalidade do pipeline, evitando requisições expansivas de dado pessoal sem correspondência em uso efetivo.|MUST

### 4.4 Retenção e eliminação

A retenção mínima é de 10 anos, em cumprimento à Resolução CMN 3978/2020 e à Resolução BCB 277/2022. O prazo é contado do término do relacionamento com o cliente, cobre dados cadastrais, documentos, biometria, decisões, comunicações e trilhas de auditoria, e aplica-se de forma consistente a produção, backups, réplicas e cópias estruturadas. Passado o período, os dados DEVEM ser eliminados de forma segura ou anonimizados de modo irreversível, ressalvadas obrigações específicas de retenção estendida decorrentes de investigação, processo judicial ou ordem de autoridade competente.

ID|Requisito|Nível
---|---|---
LGP-RET-001|Dados pessoais do ciclo de vida do cliente DEVEM ser retidos por no mínimo 10 anos a partir do término do relacionamento, em cumprimento à CMN 3978/2020 e à BCB 277/2022.|MUST
LGP-RET-002|Após o término do prazo de retenção, os dados DEVEM ser eliminados de forma segura ou anonimizados de modo irreversível, salvo obrigação legal específica que exija retenção estendida.|MUST
LGP-RET-003|A eliminação DEVE abranger produção, backups, réplicas, logs derivados, exports para telemetria agregada e quaisquer outras cópias estruturadas de dados do cliente. O procedimento DEVE ser documentado, auditável e executado com método que impeça recuperação.|MUST
LGP-RET-004|A Guardline DEVE manter registro de eliminação por titular (o que foi eliminado, quando, por qual fundamento legal, por qual usuário), retido pelo mesmo prazo aplicável aos dados eliminados.|MUST
LGP-RET-005|Durante o período de retenção, os dados NÃO DEVEM ser tratados para finalidades distintas das que originaram a coleta, ressalvadas as hipóteses do art. 16 da LGPD.|MUST
LGP-RET-006|Extensões de retenção por ordem judicial, investigação em curso ou requisição de autoridade competente DEVEM ser registradas com referência ao ato que as fundamenta e revisitadas ao término da obrigação excepcional.|MUST

### 4.5 Direitos do titular

Os direitos do titular previstos no art. 18 da LGPD (confirmação, acesso, correção, anonimização, bloqueio, eliminação, portabilidade, informação sobre uso compartilhado, revogação de consentimento, informação sobre recusa de consentimento) são atendidos pela Guardline a partir de API dedicada consumida pela Travelex, que permanece titular do relacionamento com o cliente e intermedia todas as solicitações. O SLA interno da operadora é de 15 dias corridos a partir da chegada da solicitação à API, alinhado ao prazo consolidado do art. 19 da LGPD conforme orientação da ANPD. Solicitações de retificação são encaminhadas ao fluxo de Re-KYC definido no DRF, com reprocessamento completo pelo motor FPP, evitando alteração ad-hoc fora do pipeline.

ID|Requisito|Nível
---|---|---
LGP-DIR-001|A Guardline DEVE expor à Travelex API dedicada para solicitação e atendimento dos direitos do titular previstos no art. 18 da LGPD.|MUST
LGP-DIR-002|O SLA interno da Guardline para processamento completo de cada solicitação DEVE ser de no máximo 15 dias corridos a partir do recebimento na API, alinhado à interpretação da ANPD sobre o art. 19 da LGPD.|MUST
LGP-DIR-003|Solicitações de retificação DEVEM ser encaminhadas ao fluxo de Re-KYC, com pipeline completo de atualização cadastral e reprocessamento pelo motor FPP. Alteração ad-hoc fora do Re-KYC NÃO DEVE ser aplicada a dados cadastrais.|MUST
LGP-DIR-004|Solicitações de eliminação DEVEM ser conciliadas com a obrigação de retenção regulatória (`LGP-RET-001`). Antes de decorrido o prazo legal, o direito do titular é atendido por anonimização funcional ou por bloqueio de tratamento para finalidades não obrigatórias, preservando a retenção mínima exigida pela regulação.|MUST
LGP-DIR-005|Portabilidade DEVE ser entregue em formato estruturado e comum (JSON e, quando aplicável, CSV), cobrindo dados cadastrais, documentos apresentados, consentimentos registrados, histórico de decisões e referência ao Dossiê do caso.|MUST
LGP-DIR-006|Toda operação sobre a API LGPD DEVE gerar evento em log de acesso privilegiado (cross-ref Seção 9), com identificação do operador Travelex, timestamp, natureza da solicitação, escopo dos dados envolvidos, resultado e eventual cadeia de aprovação aplicada.|MUST
LGP-DIR-007|A API LGPD DEVE aceitar idempotency key (cross-ref Seção 5), permitindo reenvio seguro de solicitação sem duplicação de atendimento.|MUST
LGP-DIR-008|Respostas da API LGPD DEVEM ser assinadas com mTLS (cross-ref `SEG-MTLS-001`) e, quando contiverem payload sensível, entregues por mecanismo que preserve confidencialidade em repouso (por exemplo, link temporário autenticado para artefato criptografado).|MUST

### 4.6 Armazenamento de biometria e documentos

A Guardline retém em infraestrutura própria as imagens cruas dos documentos coletados ao longo do fluxo (RG, CNH, passaporte, comprovantes, contratos sociais, procurações e demais anexos). Não retém, por outro lado, templates biométricos vivos, ou seja, vetores e embeddings que permitem realizar match biométrico subsequente. A custódia desse material sensível permanece com os provedores de biometria responsáveis pela captura e pelo match. A plataforma Guardline retém apenas os artefatos necessários à evidência do caso: scores de liveness, antispoof e facematch, metadados da captura, frames selecionados e resultado consolidado.

ID|Requisito|Nível
---|---|---
LGP-ARM-001|Imagens cruas de documentos de identidade, comprovantes, documentos societários e demais anexos coletados no ONP DEVEM ser retidas pela Guardline sob o regime de criptografia definido em `SEG-CRP-006`, pelo prazo geral de retenção (`LGP-RET-001`).|MUST
LGP-ARM-002|Templates biométricos vivos (vetores, embeddings, qualquer representação que permita match biométrico subsequente) NÃO DEVEM ser retidos em infraestrutura Guardline. A custódia permanece com os provedores de biometria responsáveis pela captura.|MUST
LGP-ARM-003|A Guardline DEVE reter, em infraestrutura própria, exclusivamente os artefatos necessários à evidência do caso: scores de liveness, antispoof e facematch; metadados da captura (dispositivo, geolocalização aproximada, device fingerprint); frames selecionados como evidência; resultado consolidado.|MUST
LGP-ARM-004|Os contratos com provedores de biometria DEVEM prever retenção mínima necessária, descarte seguro em prazo máximo alinhado ao fim de tratamento da Guardline, proibição de uso para finalidades alheias e regras de subcontratação equivalentes a `LGP-OPR-005`.|MUST
LGP-ARM-005|A Guardline DEVE manter inventário atualizado dos provedores de biometria envolvidos, com escopo de dados transferidos, localização de processamento, base legal aplicável e prazo de retenção no provedor, disponível à Travelex.|MUST

### 4.7 Titularidade e portabilidade do Dossiê

O Dossiê PDF v1 é produto do tratamento realizado pela Guardline em nome da Travelex. Seu conteúdo (dados cadastrais, documentos, sócios, resultado do motor, scores por stage, consultas externas, timeline, decisão, justificativas) é dado pessoal da titular original do caso, sob controle da Travelex. A Guardline custodia o artefato durante o relacionamento e entrega cópia íntegra à Travelex sempre que solicitada e, de forma obrigatória, ao término do contrato.

ID|Requisito|Nível
---|---|---
LGP-DOS-001|O Dossiê PDF v1 de cada caso DEVE ser custodiado pela Guardline durante o relacionamento e pelo prazo aplicável de retenção (`LGP-RET-001`), com integridade preservada por hash SHA-256 (cross-ref Seção 9).|MUST
LGP-DOS-002|A Travelex, como controladora, tem direito a exigir cópia íntegra do Dossiê a qualquer momento, em formato PDF e em representação estruturada (JSON) que reflita fielmente o conteúdo, sem restrição de acesso para fins de controle próprio.|MUST
LGP-DOS-003|Ao término do contrato entre Guardline e Travelex, a Guardline DEVE entregar à Travelex cópia íntegra de todos os Dossiês e dos demais artefatos do caso em formato acordado em adendo de encerramento, com eliminação subsequente das cópias remanescentes em infraestrutura Guardline após confirmação de recebimento pela controladora.|MUST
LGP-DOS-004|O Dossiê DEVE ser localizável por `execution_id` e por identificador do titular (CPF ou CNPJ), sujeito aos controles de acesso definidos na Seção 3.|MUST
LGP-DOS-005|Versões sucessivas do Dossiê, geradas ao longo do ciclo de vida do caso (por exemplo, após Re-KYC), DEVEM ser preservadas em cadeia, sem substituição da versão anterior, permitindo reconstrução histórica (cross-ref Seção 9).|MUST

### 4.8 Transferências internacionais

Parte do pipeline envolve processamento em jurisdições distintas do Brasil. Provedores internacionais de biometria (por exemplo, de origem europeia), consultas a listas de sanções mantidas por autoridades estrangeiras (OFAC, HMT, OFSI) e obrigações de reporte FATCA/CRS implicam fluxo transfronteiriço de dados pessoais. A LGPD, nos arts. 33 a 36, restringe essa transferência às hipóteses de adequacy, cláusulas contratuais padrão, certificação, garantias específicas, consentimento explícito do titular ou autorização expressa da ANPD. O DRNF exige mapeamento atualizado das rotas internacionais, base legal por rota e aplicação de salvaguardas equivalentes ao padrão interno de proteção.

A política de data residency (dados do titular brasileiro residindo em região BR por padrão) está em consolidação em [`registros/pendencias.md`](../registros/pendencias.md) H-33.

ID|Requisito|Nível
---|---|---
LGP-INT-001|A Guardline DEVE manter mapeamento atualizado das operações de tratamento com transferência internacional de dados pessoais, com país de destino, finalidade, base legal aplicável (LGPD arts. 33 a 36), salvaguardas adotadas e volume típico de dados transferidos.|MUST
LGP-INT-002|Cada transferência internacional DEVE estar fundamentada em hipótese explícita do art. 33 da LGPD, com preferência por países com nível adequado de proteção reconhecido pela ANPD ou, na ausência, por cláusulas contratuais específicas com o receptor.|MUST
LGP-INT-003|Alterações materiais no conjunto de destinos internacionais (inclusão de novo país, substituição de provedor por outro em jurisdição distinta, mudança de base legal) DEVEM ser comunicadas à Travelex com antecedência mínima de 30 dias.|MUST
LGP-INT-004|Requisitos técnicos de proteção aplicáveis à Guardline (criptografia em trânsito e em repouso, segregação, mascaramento em logs, retenção mínima necessária) DEVEM ser contratualmente impostos ao receptor internacional e refletidos nos acordos de subcontratação.|MUST
LGP-INT-005|A Guardline DEVE disponibilizar à Travelex evidência documental da base legal e das salvaguardas adotadas em cada rota internacional, para que a controladora possa demonstrar conformidade perante a ANPD quando solicitada.|MUST
