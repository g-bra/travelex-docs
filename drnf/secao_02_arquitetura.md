# DRNF, Seção 2: Arquitetura e ambientes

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

## 2. Arquitetura e ambientes

### 2.1 Visão da plataforma

A plataforma Guardline é um conjunto de componentes que atuam em coordenação para oferecer à Travelex a capacidade de onboarding de clientes Pessoa Física e Pessoa Jurídica nos três canais do projeto (B2C, Comercial e Parceiro). Cada componente tem responsabilidade distinta, interfaces bem definidas e ciclo de vida operacional próprio. Esta seção limita-se a descrever a topologia da plataforma e a fixar os requisitos estruturais de implantação, isolamento e fronteiras de dados. Os requisitos de segurança, contrato de integração, performance, resiliência, auditoria e governança de configuração dos componentes aparecem nas seções específicas (3, 5, 7, 8, 9 e 10) e não são duplicados aqui.

- ONP, Onboarding Platform, é a superfície de coleta de dados, documentos e biometria do cliente, renderizada em iframe dentro do frontend da Travelex ou acessada por link público com identidade visual Travelex.
- FPP, Fraud Prevention Platform, é o motor de decisão que aplica a matriz de risco apropriada ao perfil do cliente, executa as listas de Bloqueio, Permissão, Monitoramento e Revisão e determina os desfechos ALLOW, REVIEW ou BLOCK.
- CMP, Case Manager Platform, é a mesa operacional na qual os analistas N1 Cadastro, N2 PLD e Fraude, com seus respectivos supervisores e gerentes, executam four-eyes, decisões, pendências, reclassificações e monitoramento de Re-KYC.
- Kevin IA é o serviço que gera narrativa automática consolidando dados do caso como insumo ao N2 PLD, sem substituir a decisão humana.
- OCR IA é o serviço que tipifica documentos societários automaticamente, extrai dados estruturados e compõe a matriz de firmas e poderes utilizada pelo N1 Cadastro.

Complementam a plataforma as APIs REST expostas à Travelex e os webhooks emitidos para endpoints da Travelex, ambos detalhados na Seção 5, e a infraestrutura de operação, observabilidade, backup, recuperação e telemetria, detalhada nas Seções 7 a 9 e no Anexo A.

### 2.2 Responsabilidades da Travelex

A Travelex é responsável pelos sistemas que compõem o lado banco do onboarding e pelos dois conjuntos de endpoints que conectam esses sistemas à plataforma Guardline. De um lado, os endpoints REST da API Travelex, consumidos pela Guardline para consultar e atualizar os sistemas Travelex ao longo do fluxo (por exemplo, registrar o cliente aprovado no SOCC, abrir conta no Matera, solicitar cálculo de VDO ao SAGA/GDAE). De outro, os endpoints de webhook da Travelex, que recebem as notificações emitidas pela Guardline ao longo do ciclo de vida do onboarding (aprovação, reprovação, bloqueio, pendência, alertas de Re-KYC). A Guardline não especifica nem prescreve a implementação interna dos sistemas Travelex; estabelece, entretanto, os contratos desses endpoints, os SLAs de resposta e os comportamentos mínimos exigidos, consolidados na Seção 6.

Os sistemas Travelex envolvidos no projeto são:

- SOCC: golden record cadastral consultado e atualizado durante todo o ciclo de vida do cliente.
- Matera: core bancário responsável pela abertura, consulta e encerramento de contas correntes.
- Change: sistema que gerencia contas TEDCIP e operações complementares no fluxo de clientes não correntistas.
- IB Reais: Internet Banking para clientes Pessoa Física e Pessoa Jurídica em moeda corrente nacional.
- SAGA/GDAE: calculadora interna de VDO para clientes não VOSTRO.
- NAT: procedimento operacional interno vinculado à abertura de conta ADM.
- TEDCIP: canal Travelex de habilitação de operações para clientes não correntistas.
- Canais de comunicação com o cliente: e-mail, SMS e WhatsApp operados pela Travelex nas jornadas B2C e Parceiro com link whitelabel.

A Seção 6 consolida os SLAs de latência, os timeouts, as políticas de retry e circuit breaker e os comportamentos exigidos desses sistemas pela plataforma Guardline.

### 2.3 Modelo de implantação

A plataforma Guardline é entregue à Travelex em modelo single-tenant. A Travelex recebe uma instância dedicada de backend, base de dados, armazenamento de documentos e frontend, sem compartilhamento de dados nem de recursos de execução com instâncias de outros clientes Guardline. A Travelex é um tenant único no presente contrato; não há previsão de coabitação multi-tenant e esse pressuposto informa o desenho dos ambientes, o provisionamento de credenciais, a rotação de chaves e a topologia de rede, cujos requisitos específicos estão na Seção 3.

| ID | Requisito | Nível |
|---|---|---|
| ARQ-TNT-001 | A plataforma Guardline DEVE ser provisionada à Travelex em modelo single-tenant, com backend, base de dados, armazenamento de documentos e frontend dedicados e sem compartilhamento com outros tenants da Guardline. | MUST |
| ARQ-TNT-002 | Credenciais, chaves, certificados e segredos DEVEM ser distintos por tenant e por ambiente, sem reuso entre a instância Travelex e qualquer outra instância da Guardline, e sem reuso entre sandbox e produção. | MUST |
| ARQ-TNT-003 | Qualquer alteração no modelo de implantação (por exemplo, migração futura para multi-tenant parcial) DEVE ser formalmente comunicada à Travelex com antecedência mínima de 90 dias e registrada em adendo a este DRNF. | MUST |

### 2.4 Ambientes

A plataforma Guardline opera em dois ambientes para a Travelex: sandbox e produção. Sandbox é o ambiente de integração, homologação e testes; produção é o ambiente operacional em que tráfego real de clientes é processado. Os dois ambientes são isolados em todos os planos: rede, banco de dados, credenciais, chaves, armazenamento, observabilidade e operação.

As URLs dos componentes seguem padrão determinístico por instância:

- Sandbox: `https://{instance}.onp.dev.guardline.com.br`
- Produção: `https://{instance}.onp.prod.guardline.com.br`

Onde `{instance}` é o identificador único da Travelex, provisionado pela Guardline durante o setup inicial.

| ID | Requisito | Nível |
|---|---|---|
| ARQ-ENV-001 | A Guardline DEVE oferecer à Travelex dois ambientes distintos e isolados: sandbox e produção. | MUST |
| ARQ-ENV-002 | Sandbox e produção DEVEM utilizar infraestrutura, credenciais, chaves, certificados e armazenamento independentes, sem qualquer canal de trânsito entre si que permita propagação de dados ou de estado operacional. | MUST |
| ARQ-ENV-003 | Dados de produção NÃO DEVEM trafegar, ser copiados ou ser restaurados em sandbox sob nenhuma hipótese. Para testes em sandbox, a Travelex e a Guardline DEVEM utilizar dados sintéticos ou dados de produção anonimizados por processo documentado e auditável. | MUST |
| ARQ-ENV-004 | As URLs dos componentes em cada ambiente DEVEM seguir o padrão `https://{instance}.onp.{env}.guardline.com.br`, onde `{env}` é `dev` para sandbox e `prod` para produção, e `{instance}` é o identificador único da Travelex. | MUST |
| ARQ-ENV-005 | Chaves de API emitidas para a Travelex DEVEM utilizar prefixo `gl_test_` em sandbox e `gl_live_` em produção, permitindo identificação inequívoca do ambiente de origem em logs, em telemetria e em inspeção de tráfego. | MUST |
| ARQ-ENV-006 | A Guardline DEVERIA oferecer, mediante solicitação da Travelex e planejamento conjunto, um ambiente adicional de homologação quando houver necessidade de validação em paralelo com uso contínuo de sandbox. O provisionamento e as garantias operacionais desse ambiente seguem o padrão de produção. | SHOULD |

### 2.5 Fronteiras de dados e zonas de confiança

A plataforma divide o tratamento de dados em três zonas de confiança, com controles distintos de autenticação, autorização, criptografia e observabilidade:

1. Zona pública: navegador do cliente final na jornada B2C e do operador na jornada Comercial e Parceiro. Nenhum dado sensível persiste localmente, à exceção do armazenamento temporário de sessão do ONP, sujeito às restrições da Seção 3.
2. Zona de plataforma Guardline: backend, base de dados, armazenamento de documentos, motor FPP, CMP, Kevin IA e OCR IA. Dados sensíveis em repouso e em trânsito conforme Seção 3. Acessos operacionais controlados por MFA e RBAC conforme Seção 3.
3. Zona de integração Travelex: sistemas Travelex acessados pela Guardline via API Travelex e endpoints de webhook da Travelex acessados pela Guardline. Comunicação entre zonas por TLS mútuo conforme Seção 3.

Bureaux e provedores externos (BigData Corp, PH3A, DataRuder, Nethone, BC Protege+, Receita Federal, Correios, ViaCEP, listas de sanções) são acessados a partir da zona de plataforma Guardline por egress controlado, com requisitos específicos na Seção 3.

| ID | Requisito | Nível |
|---|---|---|
| ARQ-ZON-001 | A plataforma Guardline DEVE implementar fronteiras explícitas entre as três zonas de confiança definidas (pública, plataforma Guardline, integração Travelex), com controles independentes de autenticação e autorização em cada fronteira. | MUST |
| ARQ-ZON-002 | Dados pessoais do cliente, documentos, biometria e resultados de bureaux NÃO DEVEM ser persistidos fora da zona de plataforma Guardline, excetuado o armazenamento temporário de sessão no ONP, que segue as restrições da Seção 3. | MUST |
| ARQ-ZON-003 | O trânsito de dados entre zonas DEVE utilizar TLS em versão mínima definida na Seção 3 e autenticação mútua conforme `SEG-MTLS-001`. | MUST |
| ARQ-ZON-004 | O trânsito da zona de plataforma Guardline para bureaux externos DEVE ocorrer por egress controlado, com conjunto de IPs fixos rastreáveis e whitelisting nos provedores quando o provedor suportar esse controle, conforme Seção 3. | MUST |
| ARQ-ZON-005 | A propagação dos identificadores `trace_id` e `request_id` entre zonas DEVE ser preservada em toda chamada síncrona e assíncrona, conforme requisitos específicos nas Seções 5 e 6. | MUST |
