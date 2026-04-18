# DRF 0. Apresentação

Projeto de Onboarding Travelex Bank sobre plataforma Guardline.

Fixa escopo, convenções, público-alvo, enums canônicos e termos transversais do Documento de Requisitos Funcionais. É o primeiro artefato a ser lido no DRF; os nove steps subsequentes assumem os conceitos aqui estabelecidos.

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
0.1|2026-04-17|Guardline|Versão inicial. Define escopo, convenções de ID, aplicabilidade, vocabulários controlados (tipo_cadastro, status externo, perfis de cliente, segmentos PJ, classificação ABR, níveis de risco, modos de cadastro, filas da mesa) e matriz de bureaux.

## Propósito

O DRF define o que o sistema faz em termos de regras de negócio e critérios de aceite, como contrato funcional Guardline canônico. Não define como é dito ao usuário (copy deck, em `canais/<canal>/copy/`), como se comporta não funcionalmente (DRNF), nem como se integra tecnicamente (IDD).

## Público-alvo

- Travelex Produto (aprovação funcional).
- Travelex Compliance e PLD (aprovação regulatória, ABR, anti tipping-off).
- Travelex Comercial (validação de visibilidade e roteamento).
- Travelex Legal (insumo para contrato-tipo com parceiros).
- Guardline Engenharia (entrada para design e implementação).
- Guardline QA (entrada para testes de aceite).

## Escopo

Dentro do escopo do DRF:

- Regras de negócio universais do pipeline de onboarding em 9 steps (Entrada, KYC Básico, Formulário, Motor, Pós-Decisão, Mesa, Pendências, Re-KYC, Encerramento).
- Regras de negócio exclusivas de cada canal (B2C, Comercial, Parceiro).
- Critérios de aceite associados a cada regra.
- Enums canônicos e vocabulários controlados.
- Matriz de aplicabilidade por canal.
- Cross-references para DRNF, IDD e registros.

Fora do escopo do DRF:

- Copy literal visível ao usuário (vive em `canais/<canal>/copy/copy_deck.json`).
- Wireframes, mockups, design tokens e spec visual (canal específico, em `canais/<canal>/design/`).
- Contratos técnicos de API e sintaxe de endpoints (vive em OpenAPI futuro e em `idd/`).
- Requisitos de segurança, privacidade, performance, disponibilidade, auditoria e governança do motor (vivem em `drnf/`).
- Especificações de infraestrutura, provedores, ambientes.

## Convenções

### Identificadores

- Regras de negócio universais: `DRF-RN-S-NN`, onde S é o step (1 a 9) e NN é sequencial de dois dígitos. Exemplo: `DRF-RN-2-09`.
- Critérios de aceite universais: `DRF-CA-S-NN`. Exemplo: `DRF-CA-2-01`.
- Regras e critérios exclusivos de canal: `<CANAL>-RN-S-NN` e `<CANAL>-CA-S-NN`. Exemplos: `PAR-RN-1-03`, `B2C-CA-3-05`, `COM-RN-6-02`.
- IDs são estáveis. Uma vez atribuído, não muda de prefixo nem de número. Se removido, não é reaproveitado.

### Aplicabilidade

Toda regra ou critério declara explicitamente seu campo Aplicabilidade. Valores válidos:

- `Todos`: B2C, Comercial e Parceiro.
- Lista separada por vírgula: `B2C, Parceiro`, `Comercial, Parceiro`, etc.
- `B2C`, `Comercial`, `Parceiro` isolados quando exclusivo.

Regras universais (prefixo `DRF-`) têm Aplicabilidade `Todos` por default, mas o campo é sempre escrito para evitar ambiguidade.

### Verbos normativos

Segue RFC 2119: DEVE, NÃO DEVE, DEVERIA, NÃO DEVERIA, PODE. Em caixa alta.

## Canais

Canal|Código|Entrada do fluxo|Quem preenche dados|Biometria
---|---|---|---|---
B2C, cliente direto|`B2C`|Site Travelex|Cliente|Obrigatória (Liveness + Antispoof + Facematch)
Comercial interno|`COM`|CMP Guardline|Comercial Travelex|Não aplicável
Parceiro correspondente cambial (B2B2C)|`PAR`|Portal Parceiro da Travelex|Parceiro ou cliente (via link whitelabel)|Obrigatória somente no fluxo whitelabel

## Perfis de cliente

Perfil|Código|Canal aplicável|Observação
---|---|---|---
PF Brasileiro|`PF_BR`|Todos|Cliente residente fiscal no Brasil
PF Estrangeiro|`PF_EST`|Todos|Inclui cliente não residente fiscal, exige FATCA/CRS
PF Menor de idade|`PF_MIN`|Todos|Fluxo `kyc_minor`, exige representante legal; inclusão no MVP sob discussão (ver `registros/incertezas.md` J-21)
PJ Comum|`PJ_COM`|Todos|Bucket para PJ não enquadrada em segmento específico; semântica pendente (ver `registros/pendencias.md` H-28)
PJ, segmentos específicos|`PJ_<SEG>`|Todos|Onze segmentos listados abaixo; sete são VOSTRO com risco ALTO automático

## Segmentos PJ

Código|Segmento|VOSTRO|Risco|Observação
---|---|---|---|---
`CNR_COMUM`|CNR Comum|Não|Calculado|Empresa comum sem regulação financeira específica
`FUNDO_INV`|Fundo de Investimento|Não|Calculado|FIP, FII, FIDC e equivalentes
`CNR_IF`|CNR Instituição Financeira|Não|Calculado|IF não residente não correspondente nem VOSTRO
`CORRESPONDENTE`|Correspondente Cambial|Não|Calculado|Inclui os próprios pares de parceiros correspondentes
`CORRETORA_CAMBIO`|Corretora de Câmbio|Sim|ALTO automático|GGIR-FR28 exigido
`TRADING`|Trading (importação e exportação)|Sim|ALTO automático|Registro Siscomex exigido
`AG_TURISMO`|Agência de Turismo|Sim|ALTO automático|GGIR-FR43 exigido
`REMESSADORA`|Remessadora|Sim|ALTO automático|GGIR-FR43 exigido
`FACILITADORA`|Facilitadora de Pagamentos|Sim|ALTO automático|GGIR-FR43 exigido
`FUNDO_AV`|Fundos de Investimento em Ativos Virtuais|Sim|ALTO automático|GGIR-FR50 e FR51 exigidos
`BETS`|Bets (apostas)|Sim|ALTO automático|GGIR-FR32 exigido

## Enum tipo_cadastro

Definido no Step 2 a partir do resultado da consulta SOCC, preservado sem alteração ao longo da jornada.

Valor|Condição|Pré-preenchimento
---|---|---
`CADASTRO_NOVO`|SOCC não encontra o documento|Nenhum
`ATUALIZACAO_OBRIGATORIA`|SOCC Ativo com última atualização há mais de 12 meses|Dados do SOCC
`ATUALIZACAO`|SOCC Ativo com última atualização há 12 meses ou menos|Dados do SOCC
`RETOMADA`|SOCC status Parcial|Dados salvos da tentativa anterior
`JORNADA_SIMPLIFICADA`|CNPJ filial cuja matriz já está no SOCC|Dados da matriz como referência, porém rito de cadastro novo completo

## Status externos canônicos

Visíveis nas interfaces de usuário-fim (Portal Parceiro, site Travelex, e-mail e SMS). Nunca usar "Rejeitado", "Reprovado", "Review" ou "Em Revisão" em comunicação externa; são estados internos.

Status externo|Semântica|Mapeamento interno
---|---|---
`Aprovado`|Caso aprovado pelo motor ou pela mesa|`APPROVED`
`Em Análise`|Caso em fila interna (N1 Cadastro, N2 PLD ou Fraude)|`IN_REVIEW`
`Pendenciado`|Mesa criou pendência aguardando resposta|`PENDING`
`Não Autorizado`|Caso reprovado pelo motor (BLOCK) ou pela mesa (negação)|`NOT_AUTHORIZED`
`Bloqueado`|Caso bloqueado por regra bloqueante no Step 2 ou por decisão estratégica|`BLOCKED`
`Aguardando cliente`|Link whitelabel enviado, cliente ainda não acessou (somente Parceiro)|`AWAITING_CLIENT`
`Link expirado`|Link whitelabel expirado sem acesso do cliente (somente Parceiro)|`LINK_EXPIRED`
`Encerrado`|Caso concluído com encerramento de relacionamento|`CLOSED`

## Classificação ABR (Atividades Baseadas em Risco)

Classificação|Ação do sistema|Nível de risco
---|---|---
Proibida|Bloqueio total do cadastro|N/A
Sensível|Escalação para N2 PLD|Alto
Especial|Escalação para N2 PLD com flag "especial atenção"|Alto

Lista operacional das atividades por classe sob governança de Travelex Compliance, parametrizável no sistema conforme DRNF Seção 10.

## Níveis de risco e Re-KYC

Nível de risco|Prazo de Re-KYC|Observação
---|---|---
Baixo|3 anos|
Médio|2 anos|
Alto|1 ano|
VOSTRO|1 ano|Risco ALTO atribuído automaticamente, sem passar pela calculadora

## Thresholds do motor FPP

Faixa|Score|Decisão|Destino
---|---|---|---
ALLOW|0 a 299|Aprovação automática|Step 5
REVIEW|300 a 599|Análise manual|Step 6
BLOCK|600 ou superior|Reprovação automática|Step 5 em estado Não Autorizado

Workflow permissivo GoodGuys: thresholds alternativos (0-399, 400-699, 700+) aplicáveis quando caso for positivo em GoodGuys SOCC. Valores e critério de ativação pendentes, ver `registros/pendencias.md` H-03.

## Filas da mesa

Fila|Tipos de hit|Aprovação em four-eyes
---|---|---
N1 Cadastro|Divergências documentais, inconsistências, BC Protege hit, empresas SA, PEP|Gerente de Cadastro
N2 PLD|Sanções, mídias negativas, atividades sensíveis, atividades especiais (ABR)|Supervisor PLD, enforced em banco
Fraude|R6 DataRuder, biometria suspeita, facematch zona cinza, fraude documental|Gerente de Fraude

As três filas decidem independentemente. Ações possíveis: Aprovar, Negar, Pendenciar, Escalar.

## Tipos de conta (pós-aprovação)

Tipo|Abertura|Observação
---|---|---
Correntista|Matera + IB (OPERTVX-1766, 1771 ou 1772)|Padrão para PF e PJ Comum
Conta ADM|SOCC + procedimento NAT|Padrão para PJ VOSTRO
Não correntista|Flag SOCC + conta TEDCIP (OPERTVX-1769)|Alternativa sem conta corrente

Critério determinístico para a classificação em cada tipo ainda pendente, ver `canais/parceiro/03_gaps_a_validar.md` GAP-008.

## Modos de cadastro (por canal)

Modo|Canais|Biometria|Observação
---|---|---|---
Iframe direto pelo parceiro|Parceiro|Não|Parceiro preenche dentro do Portal Travelex
Link whitelabel|Parceiro|Obrigatória|Cliente preenche em dispositivo próprio, identidade visual Travelex
Iframe pelo cliente no site|B2C|Obrigatória|Cliente preenche no site Travelex
CMP direta|Comercial|Não aplicável|Comercial preenche na CMP Guardline

## Verificações bloqueantes do Step 2

Verificação|Sistema|Ticket|Aplicação
---|---|---|---
SOCC|Travelex|OPERTVX-1776|Todos os casos
Óbito|Base interna Guardline|Não se aplica|Somente CPF
Receita Federal|Serviço externo direto da Guardline (D-003)|Não se aplica|CPF e CNPJ
BadGuys SOCC|Travelex|OPERTVX-1777|Todos os casos
Raiz CNPJ|Travelex via SOCC (D-004)|Sem ticket formal (H-13)|Somente CNPJ
BC Protege+|Travelex via JD e SRC do Banco Central (D-002)|OPERTVX-1765|Todos os casos, bloqueante

## Bureaux do Step 4

Bureau|Função|Fallback
---|---|---
Bigdata Corp|PEP, mídias negativas, listas de sanções|PH3A
PH3A|Idem|Bigdata Corp
DataRuder|R6 (fraude grave)|Nenhum, vai para Fraude
Nethone|Biometria comportamental|Flag para análise
GoodGuys SOCC|Lista positiva interna Travelex|Flag para análise

## Relação com outros eixos

- DRNF em `drnf/` restringe o DRF em segurança, privacidade, performance, disponibilidade, auditoria e governança. Requisitos DRNF com potencial de variação por canal também declaram Aplicabilidade.
- IDD em `idd/` instancia as regras do DRF em sequências operacionais concretas, endpoints e eventos. Sequências universais em `S1` a `S9`; variações de canal em `S_PAR_*`, `S_B2C_*`, `S_COM_*`.
- Registros em `registros/` rastreiam pendências, contradições, incertezas, aprofundamentos e decisões. Itens em aberto que afetem o DRF estão referenciados em cada Step.
- Canais em `canais/<canal>/` instanciam persona, copy, anti tipping-off, stakeholders e whitelabel (quando aplicável). Não duplicam regras do DRF.

## Pendências abertas com impacto transversal

Itens ativos nos registros que afetam múltiplos steps. Detalhamento em `registros/pendencias.md`.

ID|Tema|Impacto
---|---|---
H-01|Critério determinístico de tipo de conta|Step 5
H-02|Prazos de Re-KYC e atribuição de nível|Step 8
H-03|Thresholds GoodGuys|Step 4
H-09|Contratos RF-API-005 (SOCC Registro) e RF-API-006 (Matera Abertura, coberto por OPERTVX-1766)|Step 5
H-13|Raiz CNPJ, formalização do endpoint Travelex|Step 2
H-17|Mensagens de reprovação por classe|Step 2 e Step 5
H-28|Semântica de "PJ Comum"|Step 3
GAP-001|Sobreposição entre OPERTVX-1772 e OPERTVX-1773|Step 5
GAP-010|FATCA/CRS, relação entre nacionalidade e autodeclaração|Step 3
GAP-011|BC Protege+, ordem no pipeline|Step 2
GAP-012|VDO, ordem de execução|Step 5 e Step 6

## Notação em cada step

Cada arquivo do DRF (Steps 1 a 9 + Encerramento) seguirá a mesma estrutura:

1. Controle do documento e histórico.
2. Resumo do step.
3. Objetivos.
4. Pré-requisitos.
5. Regras universais (`DRF-RN-S-NN`), cada uma com Aplicabilidade, descrição, cross-reference.
6. Regras exclusivas de canal (`PAR-RN-S-NN`, `B2C-RN-S-NN`, `COM-RN-S-NN`), no mesmo formato.
7. Critérios de aceite universais (`DRF-CA-S-NN`) e exclusivos de canal.
8. Saída para o step seguinte.
9. Cross-references para DRNF, IDD, registros, canais.
