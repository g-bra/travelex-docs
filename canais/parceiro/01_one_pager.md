# One-pager: Canal Parceiro (B2B2C)

Onboarding Travelex Bank sobre plataforma Guardline.

Documento estratégico de apresentação do projeto de onboarding via canal Parceiro. Público destinatário: diretoria Travelex (Produto, Compliance, Comercial, Legal), diretoria Guardline e representantes dos parceiros correspondentes cambiais.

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
0.1|2026-04-17|Guardline|Versão inicial.

## Contexto

A Travelex Bank opera com uma base de parceiros correspondentes cambiais que cadastram clientes para operações de câmbio (remessa pessoal, importação, exportação, câmbio turismo). Um parceiro médio abre de 8 a 12 cadastros por semana. O processo atual envolve etapas manuais extensas, prazo de semanas, re-trabalho frequente em mesa e controle ad hoc de renovação cadastral. A consequência é atrito na aquisição de novos clientes, custo operacional elevado, risco regulatório latente e impossibilidade de escalar a rede de parceiros.

## Solução

Onboarding digital ponta a ponta via plataforma Guardline, integrado ao Portal do Parceiro da Travelex. O parceiro inicia o cadastro pelo portal e escolhe entre dois modos:

- Preencher pelo próprio parceiro, dentro de iframe embedado no portal, sem biometria do cliente.
- Enviar ao cliente um link whitelabel com identidade visual Travelex, para o cliente preencher autonomamente, com biometria facial obrigatória.

A plataforma executa automaticamente:

- Verificações de conformidade (identidade, óbito, Receita Federal, restrição do Banco Central, listas internas).
- Classificação de risco pelo motor de decisão.
- Análise humana de casos que exigem revisão, sob princípio de quatro olhos.
- Ciclo de pendências com comunicação ao parceiro por webhook.
- Monitoramento automático de renovação cadastral com alertas escalonados.

O parceiro é sempre informado do estado do caso em linguagem genérica (aprovado, em análise, pendenciado, não autorizado). Nunca tem visibilidade de detalhes de compliance, score ou motivo de recusa, conforme exigência regulatória de anti tipping-off.

## Por que o canal Parceiro é a primeira jornada a ser aprovada

Quatro razões:

1. Concentração de stakeholders. O canal Parceiro é o único que envolve simultaneamente Produto, Compliance, Comercial, Legal e parte externa (o parceiro correspondente). Aprovar este destrava os demais.
2. Complexidade máxima. Duplo modo (iframe e whitelabel), segregação de visibilidade por carteira, comunicação bidirecional com portal externo, biometria condicional. Se o modelo documental funciona aqui, funciona nos demais.
3. Reaproveitamento. Estimativa de que 70% do conteúdo produzido serve aos canais B2C e Comercial com ajustes pontuais.
4. Marco comercial. O contrato-tipo com parceiros depende da consolidação bilateral do Documento de Requisitos Funcionais do canal. Sem isto, a Travelex Legal não tem como negociar adesão de novos correspondentes.

## Stakeholders e aprovação necessária

Stakeholder|Aprovação sobre
---|---
Travelex Produto|Requisitos funcionais, critérios de aceite, mensagens ao usuário
Travelex Compliance e PLD|Princípio anti tipping-off, matriz de bloqueio, governança do motor de decisão
Travelex Comercial|Segregação de visibilidade por carteira, experiência do time comercial
Travelex Legal|Contrato-tipo com parceiros e matriz de responsabilidades
Parceiros piloto|Viabilidade operacional, experiência do portal
Guardline Produto|Coordenação do ciclo, dono do projeto pela Guardline
Guardline Engenharia|Viabilidade técnica e implementação

Matriz detalhada de aprovação por artefato em `stakeholders/matriz_raci.md`. Sequência formal em `stakeholders/plano_aprovacao.md`.

## Escopo

Dentro do escopo deste ciclo:

- Canal Parceiro completo, nos oito steps (entrada, KYC Básico, formulário, motor de decisão, pós-decisão, mesa, pendências, renovação cadastral).
- Ambos os modos (iframe do parceiro e link whitelabel ao cliente).
- Documentação funcional, não funcional, integração, conteúdo, testes e governança.

Fora do escopo deste ciclo:

- Canais B2C e Comercial, previstos para ciclos subsequentes seguindo o mesmo modelo.
- Implementação do Portal do Parceiro em si, de responsabilidade Travelex.
- Infraestrutura de envio de e-mail, SMS e WhatsApp pela Travelex.
- Governança detalhada de modelos de inteligência artificial, prevista como aprofundamento futuro.
- Certificações formais externas (SOC 2, ISO 27001 e equivalentes).

## Métricas candidatas de sucesso

Do ciclo de aprovação:

- Documentos funcional, não funcional e de integração do canal Parceiro elevados ao estado Homologado pela Travelex.
- Gaps bilaterais identificados em `03_gaps_a_validar.md` resolvidos e migrados para `registros/decisoes.md`.
- Contrato-tipo com primeiros parceiros piloto acordado por Travelex Legal.

Do go-live (a validar bilateralmente):

- Taxa de aprovação automática pelo motor (sem passar pela mesa).
- Taxa de bloqueio automático.
- Tempo médio de onboarding do cliente em link whitelabel.
- Aderência a prazo de renovação cadastral.
- Tempo médio de resposta a pendência pelo parceiro.

Números concretos serão acordados em adendo pós-homologação, com base na volumetria real declarada pela Travelex.

## Próximo passo esperado

Aprovação pela Travelex Produto do Documento de Requisitos Funcionais consolidado em `drf/`. A partir dessa aprovação, os demais stakeholders entram em paralelo nas camadas subsequentes (compliance, comercial, legal).
