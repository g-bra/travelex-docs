# DRNF Seção 11. Requisitos específicos de canal

Projeto de Onboarding Travelex Bank sobre plataforma Guardline.

Seção dedicada aos requisitos não funcionais que decorrem de particularidades de canal de atendimento (B2C, Comercial, Parceiro). Complementa as Seções 1 a 10, que tratam o projeto de forma universal. Cada canal tem subseção própria, com requisitos categorizados por área do DRNF (Segurança, Privacidade, Integração, Dependências, Auditoria).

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
0.2|2026-04-23|Guardline|Atualização de `SEG-WHL-002` e `SEG-WHL-003` para explicitar a hierarquia entre validade do link (72h default configurável) e sessões do cadastro: múltiplas sessões interrompidas são permitidas dentro da validade; uma única sessão completa encerra o ciclo e invalida o link permanentemente, em simetria com `SEG-TKN-005..008`. Cross-ref a H-41.
0.1|2026-04-17|Guardline|Versão inicial. 15 requisitos para o canal Parceiro organizados em 6 áreas (segregação de visibilidade, segurança do link whitelabel, integração com Portal, dependências Travelex, auditoria, LGPD). Canais B2C e Comercial reservados para iteração futura.

## 11.1 Apresentação

As Seções 1 a 10 tratam o DRNF de forma universal: aplicam-se a todos os casos, independentemente do canal por onde o cliente entra. Esta seção complementa aquelas com requisitos que emergem especificamente de um canal, seja por diferença operacional (quem opera, como se autentica, como se comunica), seja por diferença regulatória (coleta direta versus indireta, segregação por carteira).

A organização interna segue o mesmo modelo das demais seções: cada requisito tem ID estável conforme convenção do MANIFESTO, verbo normativo RFC 2119, enunciado descritivo, aplicabilidade explícita e cross-reference para Steps do DRF e itens do IDD.

O canal Parceiro (B2B2C) é o primeiro canal detalhado, por ser o de maior complexidade operacional e o que exige maior volume de requisitos específicos. Os canais B2C e Comercial ficam como subseções reservadas, a serem populadas em iterações subsequentes.

## 11.2 Canal Parceiro

O canal Parceiro (B2B2C) opera em dois modos principais, iframe direto no Portal do Parceiro e link whitelabel enviado ao cliente. Gera requisitos específicos em torno de segregação de visibilidade por carteira do parceiro, segurança do link whitelabel, contrato com o Portal externo mantido pela Travelex e auditoria que identifique o parceiro originador.

### 11.2.1 Segregação de visibilidade por carteira

#### SEG-SEG-001 Segregação por carteira do parceiro enforced em BD

- Aplicabilidade: Parceiro.
- Nível: MUST.
- Enunciado: a plataforma Guardline DEVE garantir que toda consulta de listagem, busca ou detalhe de caso originado no canal Parceiro seja filtrada por CNPJ do parceiro autenticado, em nível de banco de dados. A segregação NÃO DEVE depender exclusivamente de filtro em UI ou em API layer. Consulta que não carregue o CNPJ do parceiro no contexto DEVE retornar conjunto vazio, não todos os casos.
- Cross-reference: DRF `PAR-RN-1-04`, `PAR-CA-1-05`; IDD `RF-PTL-003`, `EP-TVX-017` (OPERTVX-1761).

### 11.2.2 Segurança do link whitelabel

#### SEG-WHL-001 Token criptograficamente seguro

- Aplicabilidade: Parceiro.
- Nível: MUST.
- Enunciado: o link whitelabel DEVE embutir token único de no mínimo 32 caracteres hexadecimais, gerado por fonte criptograficamente segura. Colisão de tokens NÃO DEVE ocorrer; colisão detectada DEVE invalidar ambos os tokens e gerar evento de incidente.

#### SEG-WHL-002 Validade temporal configurável

- Aplicabilidade: Parceiro.
- Nível: MUST.
- Enunciado: o link whitelabel DEVE ter validade temporal configurável pela Travelex por parceiro ou globalmente, com valor padrão de 72 horas. Durante a validade, o cliente PODE iniciar múltiplas sessões interrompidas do ONP (por exemplo, timeout por inatividade, fechamento do navegador, queda de rede); cada sessão individual segue o ciclo definido em `SEG-TKN-005`. Transcorrida a validade do link sem conclusão, o token DEVE ser marcado como expirado e nenhum acesso subsequente DEVE ser permitido. Cross-ref: `registros/pendencias.md` H-41.

#### SEG-WHL-003 Uso único e invalidação em estado terminal

- Aplicabilidade: Parceiro.
- Nível: MUST.
- Enunciado: o link whitelabel DEVE ser invalidado permanentemente quando uma sessão completa do ONP for concluída (aprovado, não autorizado, bloqueado), em simetria com `SEG-TKN-007`. Sessões interrompidas antes da conclusão NÃO invalidam o link e permitem retomada em nova sessão dentro da janela de validade. Acesso com token inválido DEVE retornar mensagem genérica de sessão inválida, sem revelar o motivo real da invalidação.

#### SEG-WHL-004 Registro de acesso ao link

- Aplicabilidade: Parceiro.
- Nível: MUST.
- Enunciado: cada acesso ao link whitelabel DEVE gerar evento de log com timestamp, IP, user agent, status da sessão resultante. Logs DEVEM ser preservados por 10 anos conforme `LGP-RET-001` e `AUD-LOG-*`.

### 11.2.3 Portal do Parceiro como consumidor da API Guardline

#### INT-PTL-001 Contrato de consumo da API Guardline

- Aplicabilidade: Parceiro.
- Nível: MUST.
- Enunciado: o Portal do Parceiro, mantido pela Travelex, DEVE consumir a API Guardline exclusivamente pelas operações documentadas no IDD (listagem de casos, detalhe de caso, geração de link whitelabel, envio de resposta de pendência, consulta de alertas de Re-KYC). Endpoints não documentados NÃO DEVEM ser expostos.

#### INT-PTL-002 Filtragem obrigatória por CNPJ do parceiro autenticado

- Aplicabilidade: Parceiro.
- Nível: MUST.
- Enunciado: toda chamada do Portal à API Guardline DEVE incluir identificação do parceiro autenticado no portal (CNPJ ou identificador derivado). A Guardline DEVE aplicar filtragem por esse identificador conforme `SEG-SEG-001`, independentemente de filtro declarado na requisição.

#### INT-PTL-003 Anti tipping-off em respostas ao Portal

- Aplicabilidade: Parceiro.
- Nível: MUST.
- Enunciado: respostas da API Guardline ao Portal do Parceiro DEVEM conter apenas status canônico externo (Aprovado, Em Análise, Pendenciado, Não Autorizado, Aguardando cliente, Link expirado). Score, motivo real de hit, fila interna de análise, nome de analista, classificação ABR NÃO DEVEM constar nas respostas.

### 11.2.4 Responsabilidades da Travelex no Portal

#### DEP-PTL-001 Autenticação e autorização do Portal

- Aplicabilidade: Parceiro.
- Nível: MUST.
- Enunciado: a Travelex DEVE operar autenticação do parceiro no Portal com fator adicional além de senha (MFA, conforme DRNF `SEG-MFA-*`) ou equivalente acordado. Autorização por papel dentro da empresa parceira é responsabilidade da Travelex.

#### DEP-PTL-002 Entrega efetiva do link whitelabel ao cliente final

- Aplicabilidade: Parceiro.
- Nível: MUST.
- Enunciado: a entrega efetiva do link whitelabel ao cliente final (envio por e-mail, SMS ou outro canal) é operada pela Travelex. A Guardline gera o token e fornece a URL segura; a Travelex é responsável por confidencialidade do canal de envio e por garantir que o destinatário é o cliente intencional.

#### DEP-PTL-003 Disponibilidade do Portal e dos endpoints de integração

- Aplicabilidade: Parceiro.
- Nível: MUST.
- Enunciado: a Travelex DEVE garantir disponibilidade mínima do Portal do Parceiro e dos endpoints que recebem webhooks da Guardline. Valores específicos de SLA pendentes de formalização em adendo, ver `registros/pendencias.md` H-22.

### 11.2.5 Auditoria específica do canal

#### AUD-PAR-001 Log de ações no Portal identificando o parceiro originador

- Aplicabilidade: Parceiro.
- Nível: MUST.
- Enunciado: toda ação relevante originada no Portal do Parceiro (login, início de cadastro, geração de link whitelabel, envio de resposta de pendência, visualização de caso) DEVE gerar log contendo CNPJ do parceiro, identificador do usuário do parceiro, ação, timestamp, IP. Retenção 10 anos.

#### AUD-PAR-002 Auditoria cruzada de visibilidade

- Aplicabilidade: Parceiro.
- Nível: SHOULD.
- Enunciado: a Guardline DEVERIA disponibilizar mecanismo de auditoria que permita à Travelex (ou a terceiro independente) verificar a aderência efetiva à segregação por carteira, consultando amostra de logs e verificando que casos de um parceiro não foram acessados por outro. Periodicidade mínima semestral.

### 11.2.6 LGPD na coleta indireta via whitelabel

#### LGP-PAR-001 Coleta indireta pelo parceiro

- Aplicabilidade: Parceiro.
- Nível: MUST.
- Enunciado: no modo iframe direto, os dados do cliente são declarados pelo parceiro (coleta indireta). A Travelex, como controladora, DEVE assegurar base legal para essa coleta e preservar registro de que a origem dos dados é o parceiro, não o titular diretamente. Cross-reference: `LGP-BSL-*`.

#### LGP-PAR-002 Consentimento do titular no fluxo whitelabel

- Aplicabilidade: Parceiro.
- Nível: MUST.
- Enunciado: no fluxo whitelabel, o consentimento do titular DEVE ser coletado diretamente do próprio cliente, via opt-in digital com timestamp, hash, IP e geolocalização conforme `LGP-BSL-005`. O parceiro NÃO atua como intermediário da manifestação de consentimento.

## 11.3 Canal B2C

Reservado para iteração futura. Requisitos específicos antecipados incluem:

- Comunicação ao cliente via e-mail, SMS e WhatsApp operada pela Travelex, já parcialmente em `DEP-OPR-005`.
- Tipificação prévia do cliente no site Travelex antes do iframe.
- Retomada de carrinho abandonado com cadência configurável.
- Fluxo `kyc_minor` com representante legal, sob validação para inclusão no MVP conforme `registros/incertezas.md` J-21.

Subseção 11.3 será populada no ciclo dedicado ao canal B2C.

## 11.4 Canal Comercial

Reservado para iteração futura. Requisitos específicos antecipados incluem:

- Acesso direto à CMP Guardline sem iframe.
- Segregação de visibilidade por portfólio do comercial (análogo a `SEG-SEG-001`, mas por comercial em vez de parceiro).
- Papel de acesso à CMP com MFA obrigatório conforme `SEG-MFA-*`.
- Ausência de biometria facial em todo o fluxo, com ajuste de ponderação no Stage 3 do motor conforme `COM-RN-4-01`.

Subseção 11.4 será populada no ciclo dedicado ao canal Comercial.

## 11.5 Cross-references

Seção|Relação
---|---
Seção 3 (Segurança)|Base para `SEG-SEG-*` e `SEG-WHL-*`; relação direta com `SEG-MTLS-*`, `SEG-TKN-*`, `SEG-MFA-*`, `SEG-LOG-*`.
Seção 4 (Privacidade e LGPD)|Base para `LGP-PAR-*`; relação direta com `LGP-BSL-*`, `LGP-OPR-*`, `LGP-RET-*`.
Seção 5 (Contratos de integração)|Base para `INT-PTL-*`; relação direta com `INT-API-*`, `INT-WHK-*`, `INT-IFR-*`.
Seção 6 (Dependências Travelex)|Base para `DEP-PTL-*`; relação direta com `DEP-API-*`, `DEP-WHK-*`, `DEP-OPR-*`.
Seção 9 (Auditoria e forense)|Base para `AUD-PAR-*`; relação direta com `AUD-LOG-*`, `AUD-DOS-*`, `AUD-RET-*`.
DRF Step 1|`DRF-RN-1-*`, `PAR-RN-1-*`, `PAR-CA-1-*`.
DRF Step 2|`DRF-RN-2-*`, `PAR-RN-2-*`.
IDD Arquivo 1|§2.1 (diagrama C4), §3 (canais de comunicação).
IDD Arquivo 2|§5.1 (endpoints Travelex), `RF-PTL-002`, `RF-PTL-003`, `RF-PTL-005`.
IDD Arquivo 3|Sequências `S_PAR_01`, `S_PAR_02`, `S_PAR_03`, `S_PAR_05`, `S_PAR_07` (a produzir em iteração do IDD).
Registros|Pendências H-22 (SLAs API Travelex), H-25 e H-26 (canais de incidente e pontos de contato); contradição I-02 (BC Protege+), reconciliada via D-002.
Canais|`canais/parceiro/04_scope_creep_gap.md` (OCR e CEP como Guardline); `canais/parceiro/design/whitelabel_customabilidade.md` (escopo de customização).
