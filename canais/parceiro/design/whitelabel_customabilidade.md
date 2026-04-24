# Whitelabel e customabilidade no canal Parceiro

Onboarding Travelex Bank sobre plataforma Guardline.

Documento de referência descritivo. Mapeia o que a plataforma ONP da Guardline oferece genericamente, o que a Travelex pode configurar como cliente da plataforma, o que o parceiro pode ajustar dentro do modo whitelabel e o que permanece fixo mesmo no whitelabel. Não produz artefato visual; serve como contrato de expectativa entre Guardline, Travelex e parceiros futuros.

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
0.1|2026-04-17|Guardline|Versão inicial. Inventário das competências do ONP, níveis de customização (Travelex e parceiro) e elementos fixos no whitelabel. Identifica um ponto de ambiguidade bilateral sobre identidade visual do link whitelabel.

## Propósito e escopo

Este documento existe por três razões:

- Deixar explícito o que é capacidade da plataforma e o que depende de configuração ou customização.
- Evitar expectativa indevida do parceiro sobre personalização do iframe ou do link whitelabel.
- Servir de referência ao time Guardline Engenharia quando for implementar o painel administrativo de provisionamento por parceiro.

Está fora deste documento qualquer especificação visual (wireframe, mockup, paleta, tipografia, componentes renderizados). Esse nível de detalhe viverá em artefato próprio da Travelex quando for produzido, conforme decisão estratégica do projeto.

## Competências genéricas do ONP

Capacidades nativas da plataforma de onboarding Guardline, disponíveis a qualquer cliente, sem configuração específica.

### Infraestrutura e segurança

- Embed como iframe em portal do cliente, com permissões de câmera, sensores de orientação e CSP configurável por origem.
- Sessão de 24 horas com auto-save contínuo a cada alteração de campo e timeout de inatividade de 15 minutos.
- TLS 1.3 ou superior obrigatório conforme `SEG-TLS-001`; mTLS para comunicação backend-to-backend, conforme DRNF `SEG-MTLS-*`.
- Device posture: bloqueio ativo de root, jailbreak, emuladores, câmeras virtuais e navegadores privados, conforme DRNF `SEG-DVC-*`.
- Cookies first-party via CNAME opcional, eliminando restrições de ITP e ETP em Safari e Firefox.

### Coleta de dados e documentos

- Formulário de múltiplos passos com navegação para frente e para trás, validação por campo no blur, progresso visual.
- Máscara dinâmica para CPF e CNPJ alfanumérico, validação de dígito verificador em tempo real.
- Upload de arquivos em formatos PDF, JPG e PNG, com limite de 8 MB por arquivo e scan antivírus.
- Auto-complete de endereço a partir de CEP, com classificação interna de risco oculta ao usuário.

### Biometria

- Biometria facial via iProov: Liveness Detection, Antispoof e Facematch.
- Biometria comportamental via Nethone, com coleta desde a primeira tela.

### OCR

- OCR standard para identificação de documentos de ID (RG, CNH, passaporte) com documentoscopia para autenticidade.
- OCR IA para documentos societários (contrato social, estatuto, atas) com extração de dados e geração de matriz de firmas e poderes.

### Integração

- API REST versionada (v1) com autenticação por API Key, idempotência via `Idempotency-Key` e propagação de `trace_id` e `request_id`, conforme DRNF `INT-*`.
- Webhooks com assinatura HMAC-SHA256, retries em backoff exponencial até 10 tentativas ao longo de 12 horas, e fila de dead-letter com endpoint de polling alternativo.
- PostMessage events do iframe para comunicação com portal host (`ready`, `step-changed`, `completed`, `blocked`, `error`, `height-changed`).

### Acessibilidade e idioma

- Prática de acessibilidade alinhada ao padrão de mercado (contraste de cor, navegação por teclado, labels semânticos), sem certificação WCAG formal neste escopo, conforme DRNF §1.5.
- Suporte a pt-BR, en-US e es com detecção automática de idioma do navegador e fallback.

## Customização Travelex sobre o ONP

Configurações disponíveis à Travelex como cliente da Guardline, via painel administrativo. Aplicáveis a todos os canais (B2C, Comercial, Parceiro).

### Identidade visual

- Logotipo exibido no cabeçalho do iframe.
- Cor primária da marca Travelex.
- Nome do sistema exibido em títulos genéricos.
- Domínio customizado via CNAME para cookies first-party e URL embed.

### Conteúdo textual

- Revisão e aprovação das strings visíveis ao usuário final, centralizadas em `copy/copy_deck.json` do canal.
- Autodeclaração de termos regulatórios (LGPD, FATCA, CRS, KYC, GGIR) com versionamento.

### Comportamento operacional

- Thresholds do motor de decisão (ALLOW, REVIEW, BLOCK) sob governança conforme DRNF Seção 10.
- Parâmetros da calculadora de risco, por perfil (PF nacional, PF estrangeiro, PJ).
- Listas de Bloqueio, Permissão, Monitoramento e Revisão.
- Ativação e configuração do workflow permissivo GoodGuys (pendente, `registros/pendencias.md` H-03).
- Prazos de Re-KYC por nível de risco (3, 2 e 1 anos; pendente, H-02).

### Integrações

- Endpoint dos webhooks da Travelex que recebem eventos da Guardline (URL, método de autenticação: HMAC, OAuth 2.0, mTLS ou combinação).
- Mapeamento de eventos canônicos para canais de comunicação Travelex, pendente em `IDD-CNL-OPEN-004`.

## Customização do parceiro no fluxo whitelabel

O parceiro não customiza o ONP diretamente. O que o parceiro tem controle no fluxo whitelabel:

### Geração e envio do link

- Seleção do método de envio: e-mail, SMS ou cópia do link para envio por canal próprio.
- Captura do destinatário (e-mail ou telefone do cliente) no portal, com validação de formato.
- Validade do link configurável dentro de um intervalo definido pela Travelex (padrão 72 horas).

### Identificação do parceiro

- Associação automática do caso ao CNPJ do parceiro via consulta SOCC (OPERTVX-1761), sem intervenção manual.
- Segregação de visibilidade: o parceiro vê apenas os casos da própria carteira no painel.

### Customização visual individual do parceiro

Nenhuma no estado atual do escopo. A identidade visual do link whitelabel é uniformemente Travelex, conforme `copy_deck.json` `PAR-COPY-ENT-08`. Logos, cores ou marcas do parceiro específico não aparecem no iframe apresentado ao cliente final.

Este ponto tem ambiguidade identificada entre passagens do DRF do canal: alguns trechos sugerem identidade visual do parceiro. Registrado como ponto a validar bilateralmente em iteração do `03_gaps_a_validar.md` (candidato a novo gap).

## Elementos fixos no whitelabel

Mesmo no fluxo whitelabel, elementos abaixo são não negociáveis, por exigência regulatória, técnica ou de produto.

### Por exigência regulatória

- Princípio anti tipping-off: mensagens de bloqueio são genéricas. Redação detalhada em `matriz_anti_tipping_off.md`.
- Status externos restritos ao vocabulário canônico: Aprovado, Em Análise, Pendenciado, Não Autorizado, Aguardando cliente, Link expirado.
- Opt-in de termos regulatórios com registro de timestamp, hash, IP e geolocalização (DRNF `LGP-BSL-005`).
- Campo de autodeclaração "obrigação fiscal em outro país" exibido a todos os clientes (DRF Step 3 RN09A).
- Biometria facial obrigatória no fluxo whitelabel (Liveness, Antispoof, Facematch).

### Por exigência técnica da plataforma

- Componentes nativos do ONP (input mascarado, biometria, upload, OCR), não substituíveis por implementação externa.
- Timeout de sessão (24 horas), timeout de inatividade (15 minutos) e política de auto-save.
- Device posture e CSP aplicadas uniformemente.
- Eventos PostMessage canônicos para integração com portal host.

### Por exigência de produto

- Identidade visual Travelex prevalece sobre identidade do parceiro no iframe apresentado ao cliente final (ver ambiguidade acima).
- Paleta de cores dos status: verde, vermelho, amarelo, laranja, cinza, fixa no mapeamento canônico.
- Ícones de sucesso, erro e alerta vindos do design system do ONP.

## Processo de provisionamento e alteração

### Provisionamento inicial

- Configuração por instância (single-tenant dedicado à Travelex, conforme DRNF `ARQ-TNT-*`).
- Guardline fornece painel administrativo à Travelex para upload de logo, definição de cor primária, configuração de CNAME, revisão de copy e configuração de webhooks.
- Parceiros são provisionados pela Travelex via cadastro no SOCC e associação comercial a um ID único, consultável pela Guardline via OPERTVX-1761.

### Alteração posterior

- Mudanças em identidade visual ou copy seguem o fluxo de revisão previsto no `plano_aprovacao.md` do canal.
- Mudanças em parâmetros do motor seguem a governança de configuração do motor descrita em DRNF Seção 10 (proposição, revisão, aprovação final, snapshot).
- Mudanças em endpoint de webhook ou método de autenticação exigem coordenação de janela de manutenção conforme DRNF `MUD-JAN-*`.

### Rollback

- Configurações têm snapshot numerado e preservado por 10 anos (DRNF `GOV-VER-*`), permitindo reprocessamento histórico com a configuração vigente à época de qualquer caso.

## Pontos em aberto

- Identidade visual do link whitelabel: Travelex ou do parceiro? Passagens conflitantes no DRF. Candidato a novo item em `03_gaps_a_validar.md`.
- Grau de customização permitido ao parceiro sobre o e-mail ou SMS de envio do link (corpo da mensagem, assinatura). Candidato a discussão com Travelex Produto.
- Painel administrativo de auto-atendimento para parceiros (se existirá, com quais funcionalidades). Fora do escopo desta versão.
