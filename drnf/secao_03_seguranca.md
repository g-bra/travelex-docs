# DRNF, Seção 3: Segurança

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
0.2|2026-04-23|Guardline|Correções normativas: (a) piso de TLS elevado de 1.2 para 1.3 em `SEG-TLS-001`; (b) TLS 1.2 adicionado à lista de versões a desabilitar em `SEG-TLS-004`; (c) `SEG-MFA-002` unificado em um único MUST (TOTP e WebAuthn obrigatórios; SMS proibido como segundo fator); (d) `SEG-DVC-007` retirou acoplamento a vendor específico; (e) `SEG-LOG-003` removido como requisito normativo e migrado para `registros/pendencias.md` H-31; `SEG-LOG-004` atualizado para apontar à mesma pendência; (f) `SEG-TKN-005` a `SEG-TKN-008` reescritos para formalizar a hierarquia entre validade do link e sessão ativa, explicitando que múltiplas sessões interrompidas são permitidas e que uma única sessão completa invalida o link permanentemente; (g) `SEG-ATR-003` elevado de SHOULD para MUST (dashboard compartilhado com Travelex é obrigação). Conversão para formato compacto; cross-refs atualizadas para `registros/*`.
0.1|2026-04-15|Guardline|Versão inicial.

## 3. Segurança

Segurança é o contrato inegociável da plataforma. Os controles aqui estabelecidos constituem o piso técnico abaixo do qual nenhuma instância da Guardline pode operar. Não substituem a diligência contínua de engenharia, monitoramento e resposta a ameaças; fixam, isso sim, o conjunto mínimo de proteções exigido para que a Travelex processe dados regulados (identidade, biometria, decisões PLD) com garantia demonstrável de confidencialidade, integridade, autenticidade e auditabilidade.

A seção está organizada em ordem da camada mais externa para a mais interna: criptografia em trânsito e em repouso, gestão de identidade e credenciais, perímetro de rede, segurança do iframe e do dispositivo do cliente, e observabilidade segura com detecção de anomalia. Controles que se estendem a outras seções (Contratos de integração na Seção 5, Dependências da Travelex na Seção 6, Auditoria e forense na Seção 9, Governança de configuração na Seção 10) aparecem aqui com o requisito normativo e uma referência cruzada explícita, sem duplicação.

### 3.1 TLS em transporte

Todo tráfego que envolve a plataforma Guardline, em qualquer camada (cliente, backend, webhook, consulta a bureau), ocorre sobre TLS em versão moderna, com validação de certificado e sem tolerância a fallback inseguro. HTTP puro é rejeitado. O piso mínimo é TLS 1.3; integrações legadas que ainda operem em TLS 1.2 precisam ser migradas antes do go-live e, se houver prazo de transição, o item é registrado em adendo explícito.

ID|Requisito|Nível
---|---|---
SEG-TLS-001|Todo tráfego entre o cliente (navegador, operador, sistema integrador) e a plataforma Guardline, e entre a plataforma Guardline e qualquer sistema externo (Travelex, bureaux), DEVE utilizar TLS 1.3 ou superior.|MUST
SEG-TLS-002|Conexões HTTP não criptografadas DEVEM ser rejeitadas ativamente, sem redirecionamento automático para HTTPS, evitando ataques de "first flight downgrade".|MUST
SEG-TLS-003|Endpoints HTTPS DEVEM emitir header `Strict-Transport-Security` com `max-age` de no mínimo 12 meses, `includeSubDomains` e elegibilidade a HSTS preload.|MUST
SEG-TLS-004|Cifras fracas, protocolos obsoletos (SSLv3, TLS 1.0, TLS 1.1 e TLS 1.2) e modos sem forward secrecy DEVEM ser desabilitados na configuração dos servidores Guardline.|MUST
SEG-TLS-005|Certificados de servidor expostos à internet pública DEVEM ser emitidos por CA pública reconhecida pelos navegadores e stores de sistema operacional de mercado.|MUST
SEG-TLS-006|A Guardline DEVERIA preferir cifras com forward secrecy (ECDHE) e curvas elípticas de padrão atual, revisando periodicamente as recomendações de mercado.|SHOULD

### 3.2 Autenticação mútua entre domínios (mTLS)

Guardline e Travelex trocam dados de alto risco regulatório em interfaces que atravessam fronteiras administrativas. API Key isolada, mesmo com assinatura HMAC de payload, não é suficiente para provar mutuamente a identidade dos endpoints. O DRNF eleva mTLS a obrigação sobre todo tráfego backend-to-backend (API Guardline consumida pela Travelex, API Travelex consumida pela Guardline, entrega de webhooks e endpoints de ack), mantendo a assinatura HMAC como camada adicional de integridade de payload, e não como alternativa.

ID|Requisito|Nível
---|---|---
SEG-MTLS-001|Todo tráfego backend-to-backend entre Guardline e Travelex DEVE utilizar TLS mútuo (mTLS) com validação de certificado em ambos os lados da conexão.|MUST
SEG-MTLS-002|Certificados DEVEM ser emitidos por CA interna da Guardline ou por autoridade acordada em adendo, com par dedicado por ambiente (sandbox e produção) e por contraparte (Travelex).|MUST
SEG-MTLS-003|A rotação de certificados DEVE ocorrer em prazo não superior a 90 dias, com janela de convívio de no mínimo 7 dias para evitar indisponibilidade durante a transição.|MUST
SEG-MTLS-004|A assinatura HMAC-SHA256 de payload em webhooks (`SEG-HMC-001`) DEVE ser mantida como controle adicional de integridade, independentemente do mTLS.|MUST
SEG-MTLS-005|Falha de validação de certificado DEVE resultar em recusa imediata da conexão, com log estruturado incluindo `request_id` e `trace_id` (cross-ref Seção 5), sem exposição de detalhes do certificado inválido ao cliente remoto.|MUST
SEG-MTLS-006|A Guardline DEVE prover à Travelex procedimento documentado para provisionamento inicial, renovação e revogação de certificados mTLS, incluindo pontos de contato técnicos e SLA de provisionamento.|MUST

### 3.3 Criptografia em repouso

Dados em repouso são protegidos em dois níveis complementares: o primeiro, criptografia de disco ou volume aplicada a toda a base e aos sistemas de arquivos; o segundo, criptografia em nível de campo para dados pessoais sensíveis, com chaves distintas das do disco. Esse desenho garante que exposição acidental do substrato (por exemplo, snapshot mal descartado, clone de volume) não revele PII em claro, e que acesso operacional autorizado a registros específicos dependa de chaves de campo geridas em KMS ou HSM.

ID|Requisito|Nível
---|---|---
SEG-CRP-001|Todo dado em repouso na plataforma Guardline DEVE estar criptografado em nível de disco ou volume com algoritmo em padrão atual de mercado (AES-256 ou equivalente validado).|MUST
SEG-CRP-002|Dados pessoais sensíveis (CPF, CNPJ, nome completo, data de nascimento, endereço, telefone, e-mail, dados bancários, passaporte, biometria, imagens de documentos, resultados de bureaux com vínculo pessoal, dados FATCA/CRS, scores individuais) DEVEM estar adicionalmente criptografados em nível de campo, com chaves distintas das chaves de disco.|MUST
SEG-CRP-003|Chaves de criptografia DEVEM ser custodiadas em serviço de KMS ou HSM, segregadas por ambiente.|MUST
SEG-CRP-004|Chaves de criptografia em nível de campo DEVEM ser rotacionáveis sem downtime, com suporte a re-envelope de registros em background.|MUST
SEG-CRP-005|Backups de dados DEVEM preservar o mesmo padrão de criptografia aplicado ao dado em produção, sem downgrade de proteção (cross-ref Seção 8).|MUST
SEG-CRP-006|Imagens cruas de documentos e biometria retidas pela Guardline DEVEM estar criptografadas em nível de campo adicional e em volume criptografado, e DEVEM ser acessíveis apenas a processos autorizados por RBAC explícito (cross-ref Seção 9).|MUST

### 3.4 Gestão de segredos e chaves

Credenciais e chaves são ativos críticos e recebem o mesmo rigor de dados sensíveis. A API Key emitida para a Travelex é um exemplo particular desse regime: nunca armazenada em claro, exibida uma única vez, renovada periodicamente e revogável em emergência. O mesmo princípio vale para chaves HMAC, certificados mTLS, segredos de infraestrutura e chaves de criptografia.

ID|Requisito|Nível
---|---|---
SEG-KEY-001|API Keys emitidas à Travelex DEVEM ser armazenadas na Guardline exclusivamente como hash SHA-256 do segredo, nunca em texto claro.|MUST
SEG-KEY-002|API Keys DEVEM ser exibidas em texto claro apenas no momento de criação, em canal autenticado, sem possibilidade de recuperação posterior.|MUST
SEG-KEY-003|A Guardline DEVE oferecer rotação periódica de API Keys em prazo não superior a 90 dias, com suporte a convívio de duas chaves simultâneas durante a transição, sem exigir downtime da Travelex.|MUST
SEG-KEY-004|A revogação de emergência de API Key DEVE propagar efeito em tempo real, com interrupção imediata de novos requests autenticados com a chave revogada.|MUST
SEG-KEY-005|API Keys DEVEM seguir o padrão de prefixação definido em `ARQ-ENV-005` (`gl_test_` em sandbox, `gl_live_` em produção).|MUST
SEG-KEY-006|Chaves criptográficas (disco, campo, HMAC, mTLS) DEVEM ser custodiadas em KMS ou HSM, com segregação por ambiente e controle de acesso programático auditado.|MUST
SEG-KEY-007|Nenhuma chave, segredo, token ou certificado privado DEVE aparecer em código fonte, repositórios de versionamento, logs, mensagens de erro, telemetria ou canais de comunicação operacional.|MUST
SEG-KEY-008|O inventário de segredos ativos (sem expor valores) DEVE ser auditável, com registro de data de emissão, data de rotação prevista, escopo e responsável.|MUST

### 3.5 Assinatura e integridade de payload

Além do mTLS que autentica os endpoints, payloads trafegados em webhooks carregam assinatura HMAC-SHA256 que garante integridade e origem. O timestamp incluído na assinatura previne reaplicação (replay) de requests capturados. A comparação de assinatura é constant-time por princípio, evitando timing attacks.

ID|Requisito|Nível
---|---|---
SEG-HMC-001|Payloads de webhook emitidos pela Guardline à Travelex DEVEM ser assinados com HMAC-SHA256 sobre a concatenação `{timestamp}.{body}`, onde `timestamp` é Unix epoch em segundos no momento da emissão.|MUST
SEG-HMC-002|A assinatura DEVE ser transmitida no header `X-Guardline-Signature`; o timestamp DEVE ser transmitido no header `X-Guardline-Timestamp`.|MUST
SEG-HMC-003|A Travelex DEVE rejeitar qualquer webhook cujo `timestamp` apresente desvio superior a 5 minutos em relação ao relógio do receptor, prevenindo replay de requests antigos.|MUST
SEG-HMC-004|A validação da assinatura DEVE usar comparação constant-time, evitando divulgação de informação por canal lateral de tempo.|MUST
SEG-HMC-005|A chave HMAC DEVE ser rotacionável em prazo alinhado ao da API Key (90 dias), com suporte a convívio de duas chaves durante a transição.|MUST
SEG-HMC-006|A Guardline DEVERIA prover biblioteca de referência em pelo menos uma linguagem de backend comum (Go, Java, Node.js ou Python) para validação da assinatura no lado Travelex, reduzindo risco de implementação incorreta.|SHOULD

### 3.6 Autenticação de API

A API Guardline exige dois controles combinados em todo request: certificado mTLS válido e API Key autorizada. Cada credencial é emitida com escopo explícito (endpoints permitidos, ambiente, tenant, rate limit), sob princípio de menor privilégio. A API Travelex, consumida pela Guardline, também exige mTLS; a autenticação adicional nessa direção é detalhada na Seção 6 quando acordada com a Travelex.

ID|Requisito|Nível
---|---|---
SEG-AUT-001|Todo request à API Guardline DEVE apresentar, simultaneamente, certificado mTLS válido (`SEG-MTLS-001`) e API Key válida no header `X-API-Key`.|MUST
SEG-AUT-002|Cada API Key DEVE ter escopo explícito declarado, cobrindo endpoints permitidos, ambiente (sandbox ou produção), tenant e rate limit aplicável.|MUST
SEG-AUT-003|O princípio de menor privilégio DEVE orientar a emissão de credenciais: uma API Key concede apenas as operações estritamente necessárias ao caso de uso que justificou sua emissão.|MUST
SEG-AUT-004|A ausência, invalidez ou expiração de qualquer um dos fatores (API Key ou certificado mTLS) DEVE resultar em resposta HTTP 401, sem distinguir qual fator falhou, para não informar um atacante ("authentication oracle resistance").|MUST
SEG-AUT-005|Tentativas repetidas de autenticação inválida DEVEM disparar controles de rate limit e, acima de limite configurado, bloqueio temporário do originador, com evento registrado em log de segurança (cross-ref Seção 9).|MUST

### 3.7 Autenticação e autorização na CMP

A CMP é a superfície operacional de maior criticidade na plataforma: analistas decidem aprovações, supervisores validam four-eyes, administradores configuram o motor FPP, auditores inspecionam trilhas. Todo acesso exige autenticação multifator robusta, controle de autorização baseado em papéis com segregação rígida, e reautenticação (step-up) em ações sensíveis. As garantias aqui estipuladas complementam os controles de four-eyes e log imutável tratados em detalhe na Seção 9.

ID|Requisito|Nível
---|---|---
SEG-MFA-001|O acesso à CMP DEVE exigir autenticação multifator em todo login, com segundo fator distinto e independente da senha.|MUST
SEG-MFA-002|O segundo fator aceito DEVE ser TOTP (autenticador por aplicativo) ou WebAuthn (chave de hardware ou biometria de plataforma). SMS NÃO DEVE ser aceito como segundo fator em nenhuma hipótese, dada a fragilidade a SIM swap.|MUST
SEG-RBAC-001|A CMP DEVE implementar controle de autorização baseado em papéis, com ao menos os seguintes papéis distintos: Analista N1 Cadastro, Analista N2 PLD, Supervisor PLD, Analista Fraude, Gerente Cadastro, Gerente Fraude, Administrador e Auditor.|MUST
SEG-RBAC-002|Um analista NÃO DEVE ter acesso a filas ou casos pertencentes a papéis distintos do seu, salvo concessão explícita de permissão temporária registrada em log.|MUST
SEG-RBAC-003|O papel Administrador configura a plataforma (por exemplo, parâmetros do motor FPP conforme Seção 10) mas NÃO DEVE decidir casos. A separação é enforced em código.|MUST
SEG-RBAC-004|O papel Auditor tem acesso de leitura abrangente para fins de investigação, inspeção e resposta a incidente, e NÃO DEVE executar nenhuma operação de escrita sobre casos, filas ou configuração.|MUST
SEG-RBAC-005|O mesmo usuário NÃO DEVE atuar simultaneamente como analista N2 PLD e como Supervisor PLD no mesmo caso. A restrição DEVE ser enforced em nível de banco de dados, não apenas em interface.|MUST
SEG-SES-001|A sessão de usuário na CMP DEVE expirar automaticamente após 30 minutos de inatividade, exigindo nova autenticação para retomada.|MUST
SEG-SES-002|Ações sensíveis (aprovação de four-eyes, reclassificação de score, alteração de configuração do FPP, download de Dossiê PDF, geração de relatório com PII) DEVEM exigir reautenticação (step-up) por segundo fator, imediatamente antes da execução.|MUST
SEG-SES-003|Logout forçado DEVE ser aplicado em eventos de segurança: rotação de credencial, revogação de acesso, desligamento do colaborador, suspeita de comprometimento ou incidente ativo.|MUST

### 3.8 Sessão e tokens do cliente no ONP

Tokens de sessão entregues ao cliente final no ONP autorizam o preenchimento da jornada e o envio de biometria. Têm entropia forte, tempo de vida limitado, são invisíveis a logs e telemetria da Guardline, e são invalidados permanentemente quando a execução atinge estado terminal.

Três janelas temporais coexistem e precisam ser interpretadas com rigor:

- Validade do link (padrão 7 dias a partir da emissão): prazo total em que o link pode ser aberto para iniciar ou retomar o cadastro.
- Sessão ativa do ONP (padrão 24 horas a partir da primeira abertura): duração de cada abertura do iframe. Dentro da validade do link, múltiplas sessões interrompidas PODEM ocorrer (por exemplo, timeout por inatividade, fechamento do navegador, queda de rede).
- Conclusão da sessão: quando o cliente submete o último step do formulário e a jornada atinge estado terminal, a sessão é considerada completa e o link é invalidado permanentemente. A partir desse momento, nenhuma nova sessão pode ser aberta pelo mesmo link.

No canal Parceiro, o link whitelabel (`SEG-WHL-002`) segue a mesma semântica com prazo reduzido (72h default). A integridade dessa cadeia impede que um token vazado ou reaplicado possa retomar uma jornada de outro titular.

ID|Requisito|Nível
---|---|---
SEG-TKN-001|Tokens de sessão do ONP DEVEM ter entropia mínima de 256 bits, gerados por fonte criptograficamente segura (por exemplo, 32 caracteres hexadecimais de um CSPRNG).|MUST
SEG-TKN-002|Tokens DEVEM ser tratados como dados sensíveis, em pé de igualdade com segredos, e armazenados na Travelex apenas quando estritamente necessário ao roteamento e sempre sob proteção equivalente.|MUST
SEG-TKN-003|Logs da plataforma Guardline NÃO DEVEM registrar o valor do token. Em telemetria e rastreamento DEVE ser utilizado apenas o `execution_id` (cross-ref Seção 5).|MUST
SEG-TKN-004|Rotas do ONP que contêm token no caminho DEVEM emitir header `Referrer-Policy: strict-origin-when-cross-origin`, impedindo vazamento do path em navegações subsequentes.|MUST
SEG-TKN-005|A sessão ativa do ONP DEVE ter duração máxima de 24 horas contadas a partir da primeira abertura do iframe. Dentro da validade do link, sessões interrompidas (por inatividade, fechamento ou falha de rede) DEVEM permitir retomada em nova sessão sem penalidade.|MUST
SEG-TKN-006|A validade do link de onboarding DEVE ter padrão de 7 dias a partir da emissão, configurável pela Travelex em limites definidos em adendo. Durante a janela de validade, múltiplas sessões interrompidas PODEM ocorrer; uma única sessão completa encerra o ciclo. Hierarquia formalizada em [`registros/pendencias.md`](../registros/pendencias.md) H-41.|MUST
SEG-TKN-007|A conclusão da sessão ao atingir estado terminal (approved, rejected, blocked) DEVE invalidar o token e o link permanentemente, impedindo qualquer reabertura subsequente. Expiração da validade do link sem conclusão também invalida o token, com caso marcado para retomada conforme DRF Step 2.|MUST
SEG-TKN-008|A retomada de execução em progresso (resumption) DEVE ocorrer automaticamente quando o cliente reabrir o iframe com o mesmo link válido, posicionando o fluxo no primeiro step pendente, sem permitir retrocesso a steps já submetidos.|MUST

### 3.9 Perímetro de rede

O trânsito entre Guardline e Travelex é limitado por whitelist bidirecional de IPs, e o egress da Guardline para bureaux externos passa por conjunto de IPs fixos rastreáveis. Esses controles dispensam exigência formal de VPN dedicada ou WAF obrigatório, sem impedir que qualquer das partes os adote voluntariamente. A garantia de confidencialidade e autenticidade em trânsito é fornecida pelas Seções 3.1 e 3.2.

ID|Requisito|Nível
---|---|---
SEG-NET-001|O tráfego entre a plataforma Guardline e os sistemas da Travelex (API Guardline consumida pela Travelex, API Travelex consumida pela Guardline, endpoints de webhook da Travelex) DEVE passar por whitelist bidirecional de IPs, documentada e sincronizada entre as partes.|MUST
SEG-NET-002|A Guardline DEVE prover à Travelex a lista de IPs de origem que utiliza em chamadas à API Travelex e na entrega de webhooks, com comunicação prévia de 30 dias para qualquer alteração.|MUST
SEG-NET-003|O egress da plataforma Guardline para bureaux externos (BigData Corp, PH3A, DataRuder, Nethone, BC Protege+, Receita Federal, Correios, ViaCEP, listas de sanções) DEVE ocorrer por conjunto de IPs fixos rastreáveis, registrados junto aos provedores quando o provedor suportar whitelisting.|MUST
SEG-NET-004|Nenhum fluxo de dados DEVE atravessar rede pública sem criptografia, reforçando `SEG-TLS-001` e `SEG-MTLS-001`.|MUST

### 3.10 Segurança do iframe ONP

O ONP é renderizado em iframe dentro do frontend da Travelex ou em link público com identidade visual Travelex. A superfície exige controles específicos: restrição de origens autorizadas a enquadrá-lo, política de permissões estritamente alinhada à biometria, validação de origem em eventos de mensagem e identificação inequívoca da fonte do evento.

ID|Requisito|Nível
---|---|---
SEG-IFR-001|O ONP DEVE emitir header `Content-Security-Policy` com diretiva `frame-ancestors` restrita às origens autorizadas da Travelex, bloqueando enquadramento por qualquer outra origem.|MUST
SEG-IFR-002|Rotas administrativas e de API da Guardline que não se destinam a enquadramento DEVEM emitir `X-Frame-Options: DENY` e `frame-ancestors: 'none'`.|MUST
SEG-IFR-003|O ONP DEVE emitir header `Permissions-Policy` autorizando exclusivamente os recursos necessários à jornada: câmera, acelerômetro, giroscópio e magnetômetro, esses três últimos indispensáveis ao liveness em mobile.|MUST
SEG-IFR-004|O atributo `sandbox` do elemento iframe NÃO DEVE ser utilizado pela Travelex na renderização do ONP, uma vez que restringe acesso a câmera e a formulários necessários à biometria.|MUST
SEG-IFR-005|A Travelex DEVE validar a origem de todo evento PostMessage recebido do ONP, aceitando apenas mensagens originadas em `https://{instance}.onp.{env}.guardline.com.br`, conforme padrão de URL definido em `ARQ-ENV-004`.|MUST
SEG-IFR-006|Mensagens PostMessage emitidas pelo ONP DEVEM incluir o campo `source: "guardline-onboarding"` para permitir identificação inequívoca pelo integrador.|MUST

### 3.11 Device posture do cliente

A coleta de biometria e documentos pelo ONP pressupõe dispositivo cliente em estado confiável. Ambientes comprometidos ou manipulados (root, jailbreak, emulador, máquina virtual, câmera virtual, navegador anônimo) oferecem superfície para fraude documental e spoofing biométrico. A plataforma opera em modo estrito: detecta esses indicadores e bloqueia ativamente o fluxo, sem fallback presencial no escopo deste DRNF.

ID|Requisito|Nível
---|---|---
SEG-DVC-001|O ONP DEVE operar em modo estrito, rejeitando ativamente ambientes de cliente que apresentem indicadores de fraude, adulteração ou execução em contexto manipulado.|MUST
SEG-DVC-002|Câmeras virtuais, mídia pré-gravada simulando captura e outros mecanismos de spoofing de dispositivo de captura DEVEM ser detectados e bloqueados antes e durante a coleta de biometria.|MUST
SEG-DVC-003|Dispositivos móveis com root (Android) ou jailbreak (iOS) DEVEM ser bloqueados, interrompendo o fluxo com mensagem orientativa ao cliente.|MUST
SEG-DVC-004|Emuladores móveis e máquinas virtuais desktop DEVEM ser detectados e bloqueados.|MUST
SEG-DVC-005|Navegadores em modo privado ou anônimo DEVEM ser bloqueados para a jornada de onboarding, dada a incompatibilidade com persistência mínima de sessão e com atestação de ambiente.|MUST
SEG-DVC-006|A recusa do cliente a conceder permissões essenciais (câmera, e sensores em mobile) DEVE resultar em bloqueio do fluxo, com mensagem orientativa. Fallback presencial não está escopado no DRNF.|MUST
SEG-DVC-007|A telemetria de inteligência de dispositivo coletada pelo provedor contratado pela Guardline DEVE compor evidência persistida no Dossiê PDF do caso (cross-ref Seção 9), sem acoplamento a vendor específico no texto normativo.|MUST
SEG-DVC-008|Extensões de navegador que interfiram no DOM do ONP, automatizem entrada ou manipulem captura DEVERIAM ser detectadas e tratadas como indicador de risco, sujeitas a bloqueio conforme política configurável.|SHOULD

### 3.12 Mascaramento de dados em logs

Logs da plataforma são úteis para operação, depuração e auditoria, mas não podem servir de canal de exposição de PII. Todo dado pessoal sensível recebe mascaramento determinístico em logs; tokens, chaves, segredos e payloads biométricos nunca aparecem em log sob nenhuma circunstância. O padrão específico de mascaramento (algoritmo por tipo de dado, regime de desmascarada em investigação autorizada, papel autorizado a desmascarar) está consolidado como pendência em [`registros/pendencias.md`](../registros/pendencias.md) H-31, referenciando também [`registros/aprofundamentos.md`](../registros/aprofundamentos.md) K.6.

ID|Requisito|Nível
---|---|---
SEG-LOG-001|Todos os logs estruturados da plataforma Guardline DEVEM aplicar mascaramento a dados pessoais sensíveis (CPF, CNPJ, nome completo, endereço, telefone, e-mail, passaporte, dados bancários, FATCA/CRS, biometria).|MUST
SEG-LOG-002|Tokens de sessão, API Keys, chaves HMAC, chaves de criptografia, certificados privados, payloads biométricos e imagens de documentos NÃO DEVEM aparecer em logs, mensagens de erro ou telemetria sob nenhuma circunstância.|MUST
SEG-LOG-003|O padrão específico de mascaramento por tipo de dado, o regime de desmascarada autorizada e a ferramenta de verificação automatizada no pipeline de CI são consolidados em [`registros/pendencias.md`](../registros/pendencias.md) H-31.|MUST
SEG-LOG-004|A desmascarada de dados em logs, quando necessária a investigação ou auditoria, DEVE ser restrita a papéis explicitamente autorizados, registrada em log de acesso privilegiado (cross-ref Seção 9) e sujeita ao regime de autoridade consolidado em H-31.|MUST
SEG-LOG-005|Logs DEVEM preservar identificadores operacionais não sensíveis (`execution_id`, `request_id`, `trace_id`, papel do usuário operador) em texto claro, permitindo correlação e investigação sem exposição de PII.|MUST

### 3.13 Detecção de anomalia comportamental

A ameaça interna (insider threat) é tratada com telemetria dedicada sobre operações da CMP. Padrões que se desviam de baselines configuradas disparam alertas automáticos para compliance, permitindo investigação precoce. Os parâmetros de detecção são configuráveis e versionados, para que a política de vigilância acompanhe a evolução do risco operacional.

Os limites numéricos mencionados abaixo (por exemplo, tempo médio mínimo de four-eyes) são defaults estruturais; os valores efetivos são parametrizáveis e consolidados em [`registros/pendencias.md`](../registros/pendencias.md) H-30.

ID|Requisito|Nível
---|---|---
SEG-ATR-001|A Guardline DEVE manter detecção ativa de anomalia comportamental em operações da CMP, com alertas automáticos enviados a compliance Guardline e compartilhados com compliance Travelex quando pertinentes.|MUST
SEG-ATR-002|Os alertas DEVEM cobrir, no mínimo, os seguintes padrões: volume de aprovações por analista em janela curta acima de limite configurado; tempo médio de four-eyes abaixo de limite configurado; acessos a Dossiês fora do horário comercial declarado pela Travelex; padrão recorrente de reclassificação favorável pelo mesmo analista; concentração anômala de aprovações em mesma região, mesmo CEP ou mesmo CNAE. Valores numéricos dos limites em H-30.|MUST
SEG-ATR-003|Alertas DEVEM ser visíveis em painel interno Guardline e DEVEM compor dashboard compartilhado com a Travelex nos alertas relevantes a compliance (cross-ref Anexo B).|MUST
SEG-ATR-004|Os parâmetros de detecção (limites, janelas temporais, horários de referência, papéis monitorados) DEVEM ser configuráveis pelo compliance da Travelex e versionados em trilha de auditoria, sob o mesmo regime de governança de configuração descrito na Seção 10.|MUST
SEG-ATR-005|A ocorrência de alerta NÃO DEVE interromper automaticamente a operação do analista em tempo real, mas DEVE gerar evento auditável em log de acesso privilegiado (cross-ref Seção 9) e fila de investigação em compliance.|MUST
SEG-ATR-006|A detecção DEVERIA incluir, como evolução subsequente, modelos baseados em histórico individual por analista, sinalizando desvios em relação ao perfil usual, e não apenas contra limites estáticos agregados.|SHOULD
