# Princípios de design do ONP

Projeto de Onboarding Travelex Bank sobre plataforma Guardline.

Documento descritivo dos princípios genéricos do módulo ONP (Onboarding Portal) da Guardline, aplicáveis a qualquer canal e a qualquer cliente da plataforma. Descreve o que é oferecido nativamente, o que é customizável pela Travelex como cliente institucional, e o que permanece fixo por exigência regulatória, técnica ou de produto. Não produz artefato visual; serve como contrato de expectativa entre Guardline e clientes da plataforma.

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
0.1|2026-04-17|Guardline|Versão inicial. Princípios de responsividade, acessibilidade, consistência, feedback, i18n, estado e device posture. Catálogo de tokens de base (genérico), componentes nativos e camadas de customização.

## Propósito e escopo

Este documento existe para fixar o contrato descritivo do Design System do ONP. Tem três objetivos complementares:

- Declarar o que a plataforma oferece por padrão, sem necessidade de customização por cliente.
- Definir as camadas de customização disponíveis ao cliente institucional (Travelex no contexto deste projeto).
- Diferenciar elementos fixos (por regulação, técnica ou produto) dos elementos customizáveis.

Está fora do escopo: wireframes, mockups, design tokens efetivos em JSON, paleta concreta, tipografia exata, componentes Figma. Esses materiais vivem no design system produzido pelo cliente ou em projeto dedicado fora deste repositório.

Artefatos relacionados:

- `canais/parceiro/design/whitelabel_customabilidade.md` aprofunda a camada de customização no fluxo whitelabel do canal Parceiro.
- `canais/<canal>/copy/copy_deck.json` contém as strings textuais de cada canal; a aparência das strings segue os princípios aqui declarados.

## Princípios gerais

### Responsividade

O ONP DEVE operar em desktop e mobile com layout totalmente responsivo. O iframe reporta mudanças de altura ao portal host via PostMessage (`height-changed`). Não há versão mobile-only nem versão desktop-only; é um mesmo fluxo com renderização adaptativa. Suporte a navegadores conforme DRNF Anexo F.

### Acessibilidade

O ONP adota boas práticas de acessibilidade (contraste, navegação por teclado, labels semânticos em formulários, foco visível, mensagens de erro descritivas). Não há certificação formal WCAG neste escopo, conforme DRNF §1.5; auditoria formal pode ser contratada separadamente.

### Consistência visual

Componentes nativos mantêm comportamento, terminologia e padrões de interação consistentes em todos os steps e em todos os canais que consomem o iframe. Um usuário que viu a tela de input de CPF em um canal reconhecerá a mesma tela em outro canal, mesmo com personalização de marca distinta.

### Feedback contínuo ao usuário

Toda ação do usuário DEVE ter retorno visual em tempo real: validação inline por campo (on blur), indicadores de progresso (loading), badges de estado, mensagens de confirmação pós-submissão. O usuário nunca é deixado em espera sem feedback.

### Internacionalização

O ONP suporta português do Brasil, inglês americano e espanhol. Detecção automática via `Accept-Language` com fallback; o cliente pode forçar idioma via parâmetro de inicialização do iframe. Strings traduzíveis vivem em copy decks por canal.

### Estado e persistência

O ONP preserva o estado de preenchimento em auto-save contínuo. Timeout de inatividade de 15 minutos expira a sessão, preservando dados para retomada. Sessão ativa tem validade de 24 horas. Ver DRNF `SEG-TKN-*` e DRF `DRF-RN-3-01`.

### Device posture

O ONP aplica verificações de device posture em tempo de execução: bloqueia navegadores privados, root, jailbreak, emuladores, câmeras virtuais conforme DRNF `SEG-DVC-*`. Verificação ocorre antes de etapas sensíveis (upload, biometria). Cliente não customiza essa política.

## Tokens de base do ONP

A plataforma oferece sistema de design tokens em categorias padrão. Valores concretos ficam em biblioteca interna da Guardline e são parametrizáveis pela Travelex conforme §Customização.

Categoria|Finalidade|Exemplos conceituais
---|---|---
Cor de marca|Paleta primária e secundária do cliente|Primária, secundária, hover, focus
Cor de estado|Estados semânticos uniformes|Sucesso, atenção, erro, neutro, informação
Cor de fundo|Hierarquia de superfícies|Fundo primário, secundário, elevado
Cor de texto|Contraste adequado em cada fundo|Texto primário, secundário, desabilitado
Tipografia|Famílias, pesos, tamanhos, espaçamento|Título, subtítulo, corpo, rótulo, código
Espaçamento|Grid de espaçamento base (ex: múltiplos de 4)|Espaço 1, 2, 3, 4, 5
Bordas e raios|Raios padrão para inputs, cards, botões|Raio pequeno, médio, completo
Sombras|Elevação de componentes|Sombra 1, 2, 3
Animações|Durações e curvas padrão|Curta, média, longa; ease-in, ease-out

## Componentes nativos

O ONP fornece biblioteca interna de componentes com comportamento padronizado. Lista não exaustiva:

- Input de texto com máscara dinâmica (CPF, CNPJ, E.164 para telefone, datas).
- Input com validação em tempo real (dígito verificador, regex, completude).
- Campo auto-completado com badge de origem (SERPRO, SOCC).
- Dropdown com busca e multi-seleção.
- Date picker com restrições de faixa.
- Upload drag-and-drop com validação de formato e tamanho, barra de progresso e preview.
- Biometria facial com SDK iProov (Liveness, Antispoof, Facematch).
- Captura de documento com overlay de guia.
- Badge de status (estados canônicos, ver §Elementos fixos).
- Barra de progresso por step.
- Modal de confirmação e revisão.
- Checkbox de opt-in com timestamp, hash, IP e geolocalização.
- Notificações inline (toast) para sucesso, erro e informação.

Cada componente respeita a camada de customização sobreposta pelo cliente institucional.

## Camadas de customização

### Customização Travelex como cliente institucional

Configurações disponíveis pela Travelex em painel administrativo da Guardline, aplicáveis globalmente aos canais da Travelex:

- Logotipo no cabeçalho do iframe.
- Cor primária da marca.
- Cor secundária, quando aplicável.
- Nome do sistema exibido em títulos genéricos.
- Domínio customizado (CNAME) para cookies first-party.
- Fonte tipográfica principal, dentro de opções pré-aprovadas pela Guardline.
- Copy textual completo (via copy deck por canal).
- Mapeamento de ícones de marca, quando aplicável.

### Customização no nível do canal

Canais específicos dentro da Travelex podem sobrescrever configurações globais em contextos limitados. No canal Parceiro, especificamente no fluxo whitelabel, o detalhamento está em `canais/parceiro/design/whitelabel_customabilidade.md`. Na versão atual, a identidade visual do link whitelabel é Travelex (não do parceiro), com ambiguidade a ser confirmada bilateralmente.

### Customização não disponível ao parceiro individual

Parceiros individuais (ex: TechFX Câmbio no canal Parceiro) não têm customização própria na plataforma. Toda a customização é operada pela Travelex. Parceiros podem, no máximo, escolher método de envio do link whitelabel (e-mail, SMS, copiar) e destinatário (e-mail ou telefone do cliente).

## Elementos fixos

Elementos abaixo permanecem uniformes independentemente de customização, por exigência regulatória, técnica ou de produto.

### Por exigência regulatória

- Princípio anti tipping-off: mensagens de bloqueio padronizadas, sem revelar motivo real. Matriz detalhada em `canais/<canal>/copy/matriz_anti_tipping_off.md`.
- Vocabulário controlado de status externos: Aprovado, Em Análise, Pendenciado, Não Autorizado, Aguardando cliente, Link expirado. Jamais "Rejeitado", "Reprovado" ou "Em Revisão" em comunicação externa.
- Opt-in declaratório com registro de timestamp, hash, IP e geolocalização.
- Mensagens obrigatórias específicas do BC Protege+ com orientação ao Sisbacen.

### Por exigência técnica da plataforma

- Componentes nativos do ONP (input mascarado, upload com OCR, biometria) não podem ser substituídos por implementação externa.
- Timeouts de sessão e inatividade conforme DRNF.
- Device posture aplicado uniformemente.
- Eventos PostMessage canônicos para integração com portal host.

### Por exigência de produto

- Paleta de cores dos status (verde para aprovação, vermelho para bloqueio, amarelo para alerta, laranja para pendência, cinza para neutro). Semântica fixa mesmo que o cliente customize o tom específico.
- Iconografia de estado: check, X, alerta, spinner de loading.
- Progressão por steps numerados com barra visível.
- Hierarquia visual entre campos obrigatórios e opcionais.

## Processo de provisionamento

### Provisionamento inicial

- Configuração por instância (single-tenant dedicado à Travelex, conforme DRNF `ARQ-TNT-*`).
- Guardline fornece painel administrativo para upload de assets (logo), definição de cores, configuração de CNAME, revisão de copy por canal.
- Validação de contraste mínimo (acessibilidade) ocorre no painel; customizações que violem contraste são rejeitadas.

### Alteração posterior

- Mudanças em identidade visual ou copy seguem fluxo de revisão do cliente. Para Travelex, o fluxo é o de `canais/<canal>/stakeholders/plano_aprovacao.md`.
- Mudanças não quebram sessões ativas; aplicam-se a novas sessões ou no próximo auto-save.
- Mudanças com impacto regulatório (por exemplo, copy de mensagem anti tipping-off) exigem aprovação de Compliance Travelex conforme RACI.

### Rollback

- Versões anteriores de configuração são preservadas e podem ser restauradas pelo painel administrativo. Snapshot retido por 10 anos conforme DRNF `GOV-VER-*`.

## Pontos em aberto

- Suporte a dark mode não está no escopo atual do ONP; a ser avaliado em ciclo futuro.
- Extensões de componentes por cliente (além da paleta e logotipo) não são oferecidas; casos específicos exigem conversa bilateral.
- Certificação WCAG formal está em `registros/aprofundamentos.md` K.7 e DRNF §1.5 como fora de escopo; uma futura solicitação de certificação exigiria escopo próprio.
- Identidade visual do link whitelabel (Travelex versus do parceiro) permanece em validação bilateral no canal Parceiro; rebatido em `canais/parceiro/03_gaps_a_validar.md` como ponto de ambiguidade no DRF.

## Relação com outros eixos

- DRNF: Seção 1 (escopo de acessibilidade), Seção 2 (arquitetura single-tenant), Seção 3 (device posture, CSP, mTLS), Seção 4 (armazenamento biométrico), Anexo F (compatibilidade de navegadores), Seção 10 (governança de tokens e copy).
- IDD: §3.5 (iframe ONP com PostMessage), §2.1 (Portal Parceiro como consumidor), §4 (endpoints), §6 (webhooks).
- DRF: `DRF-RN-3-01` (auto-save), `DRF-RN-3-03` a `DRF-RN-3-04` (pré-preenchimento e readonly), `PAR-RN-3-01` a `PAR-RN-3-03` (biometria por modo, visibilidade VIP), `B2C-RN-3-*` (biometria em B2C).
- Canais: `canais/parceiro/design/whitelabel_customabilidade.md` (detalhes canal-específicos de whitelabel).
