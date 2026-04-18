# Gaps a validar: Canal Parceiro

Onboarding Travelex Bank sobre plataforma Guardline.

Lista formal dos pontos dúbios, incompletos ou contraditórios identificados na análise do canal Parceiro e que precisam de resposta, decisão ou formalização pela Travelex antes do avanço bilateral do projeto. Cada gap tem ID estável (`GAP-NNN`), pergunta formulada, destinatário sugerido e impacto se não resolvido.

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
0.1|2026-04-17|Guardline|Versão inicial. 14 gaps identificados na análise do canal, sendo 7 canal-específicos e 7 globais com manifestação neste canal.

## Escopo deste documento

Este arquivo lista gaps descobertos nesta análise do canal Parceiro. Distingue-se de:

- `04_scope_creep_gap.md`: trata especificamente de scope creep (Travelex planejando o que é Guardline) e scope gap (Travelex não planejando o que deveria). Ambos são natureza distinta de gap.
- `registros/pendencias.md`: pendências globais (`H-*`) originadas no DRNF. Gaps globais listados aqui podem migrar para `H-*` após revisão bilateral.
- `registros/contradicoes.md`: contradições formais entre DRF, DRNF e tickets (`I-*`). Gaps que se confirmarem como contradições migram para lá.
- `registros/incertezas.md`: incertezas abertas (`J-*`). Gaps cuja resolução depende de amadurecimento operacional podem migrar para lá.

Procedimento de fechamento em §Procedimento ao final.

## Gaps específicos do canal

### GAP-001 Sobreposição entre OPERTVX-1772 e OPERTVX-1773

- Natureza: regra de negócio, integração Step 5.
- Aplicabilidade: Parceiro (manifestação direta), Comercial (mesmo pipeline PJ corporate), B2C (pouco provável na prática).
- Origem: DRF Parceiro Step 5, tickets OPERTVX-1771, 1772 e 1773.

Descrição: o DRF Parceiro atualmente bifurca liberação de Internet Banking em dois caminhos após aprovação de PJ correntista: IB Reais via OPERTVX-1771 e IB Imp/Exp via OPERTVX-1772. O ticket OPERTVX-1773 descreve um terceiro fluxo Matera para SOCC com estrutura semelhante ao 1772, grupo fixo "IB ANTIGO" e três perfis também fixos. O 1773 não é mencionado no DRF Parceiro.

Pergunta à Travelex: os tickets 1772 e 1773 representam dois caminhos concorrentes, fluxos complementares acionados em momentos distintos, ou um substitui o outro? Qual é o critério de roteamento entre eles por caso? Onde o DRF Parceiro Step 5 deve encaixar 1773?

- Destinatário: Travelex Produto, Travelex Engenharia.
- Impacto se não resolvido: bloqueia definição completa do Step 5 para PJ corporate.
- Cross-reference: OPERTVX-1771, OPERTVX-1772, OPERTVX-1773, IDD `EP-TVX-012`, `EP-TVX-013`, `registros/pendencias.md` H-11.
- Estado: Aberto.

### GAP-002 Biometria whitelabel falida

- Natureza: regra de negócio, experiência do cliente no modo whitelabel.
- Aplicabilidade: Parceiro (exclusivo, pois whitelabel só existe neste canal).
- Origem: DRF Parceiro Step 3, biometria facial obrigatória no link whitelabel.

Descrição: a biometria facial no fluxo whitelabel usa Liveness + Antispoof + Facematch. O DRF não especifica política de repetição quando o cliente falha (qualidade de câmera, iluminação, spoof detectado). Não há fallback para iframe do parceiro, nem critério de escalação após N tentativas.

Pergunta à Travelex: quantas tentativas de biometria são permitidas em uma sessão whitelabel? O que acontece após esgotadas (novo link, escalação ao parceiro, análise manual)? A falha de biometria afeta o dossiê pós-aprovação (flag interna)?

- Destinatário: Travelex Produto, Travelex Compliance.
- Impacto se não resolvido: cliente pode travar a jornada sem saída formal, parceiro não sabe como ajudar.
- Cross-reference: DRF Parceiro Step 3, `registros/pendencias.md` H-04.
- Estado: Aberto.

### GAP-003 Link whitelabel, reuso após expiração

- Natureza: regra de negócio, geração e uso do link.
- Aplicabilidade: Parceiro (exclusivo).
- Origem: DRF Parceiro Step 1, RF-PTL-002.

Descrição: o link whitelabel tem expiração configurável (72 horas default). O DRF diz que não pode ser reutilizado após expirar. Não clarifica se o parceiro pode gerar um novo link para o mesmo cliente, se o sistema preserva dados parciais entre um link e outro, ou se cada link é uma sessão independente.

Pergunta à Travelex: após expiração de um link whitelabel, o parceiro pode gerar novo link para o mesmo cliente? Se o cliente tiver preenchido parte do cadastro antes da expiração, o novo link retoma esses dados ou começa em branco? Há limite de reenvios?

- Destinatário: Travelex Produto.
- Impacto se não resolvido: cliente frustrado, dados perdidos, parceiro sem instrumento claro.
- Cross-reference: DRF Parceiro Step 1, IDD `IDD-EVT-OPEN-004`, `registros/pendencias.md`.
- Estado: Aberto.

### GAP-004 Dados do cliente após término da parceria

- Natureza: regra de negócio, LGPD, operacional.
- Aplicabilidade: Parceiro (exclusivo).
- Origem: inferência a partir do modelo de segregação por carteira.

Descrição: cada cliente cadastrado pelo parceiro fica associado ao CNPJ do parceiro via SOCC (OPERTVX-1761). Quando a relação Travelex-Parceiro termina (rompimento contratual, saída da rede, falência), o DRF não trata o destino dos clientes já cadastrados por esse parceiro. Há impacto potencial em LGPD (base legal de retenção), em atribuição comercial futura, em direito do parceiro de portar dados.

Pergunta à Travelex: qual o procedimento quando uma parceria termina? Os clientes são reatribuídos a outro parceiro, a um comercial direto ou ficam em carteira "órfã"? O parceiro tem direito à portabilidade dos dados que coletou? Quais bases legais LGPD se aplicam?

- Destinatário: Travelex Compliance, Travelex Legal, Travelex Comercial.
- Impacto se não resolvido: risco jurídico em rompimento, risco operacional de descontinuidade para o cliente final.
- Cross-reference: DRNF `LGP-OPR-*`, `LGP-DIR-*`.
- Estado: Aberto.

### GAP-005 Exportação do Dossiê PDF pelo parceiro

- Natureza: regra de negócio, visibilidade.
- Aplicabilidade: Parceiro (exclusivo).
- Origem: DRF Parceiro Step 5, pós-aprovação.

Descrição: o dossiê PDF é gerado automaticamente ao final de um cadastro aprovado e contém dados cadastrais, resultados de verificação e decisão. O DRF não especifica se o parceiro tem direito a baixar o dossiê ou apenas a Travelex o custodia. Se disponível, o dossiê teria que ser filtrado para não expor score, motivos de recusa ou resultado de bureaux (anti tipping-off).

Pergunta à Travelex: o parceiro pode exportar o dossiê PDF dos clientes que cadastrou? Em que formato e com que redações (versão filtrada)? Como isso interage com LGPD e com o princípio anti tipping-off?

- Destinatário: Travelex Produto, Travelex Compliance.
- Impacto se não resolvido: parceiro fica sem artefato formal para seus próprios registros.
- Cross-reference: DRNF `AUD-DOS-*`, `LGP-DOS-*`, `registros/pendencias.md` `IDD-DAT-OPEN-003`.
- Estado: Aberto.

### GAP-006 Pendências múltiplas simultâneas, UX do portal

- Natureza: regra de negócio, experiência no portal.
- Aplicabilidade: Parceiro (manifestação primária), Comercial (mesmo padrão na CMP).
- Origem: DRF Parceiro Step 7.

Descrição: um caso pode gerar mais de uma pendência simultaneamente (ex: analista pede novo comprovante de endereço e esclarecimento sobre renda no mesmo caso). O DRF Parceiro não especifica se as pendências devem ser respondidas na ordem criada, em paralelo, ou se o caso só retorna à mesa quando todas estiverem respondidas.

Pergunta à Travelex: pendências múltiplas devem ser respondidas em ordem ou em paralelo? O caso reanálise após cada resposta individual ou apenas quando todas forem respondidas? O portal exibe as pendências em lista única ou em fluxo sequencial?

- Destinatário: Travelex Produto.
- Impacto se não resolvido: parceiro sem orientação clara, risco de re-trabalho e de atrasos desnecessários.
- Cross-reference: DRF Parceiro Step 7, `registros/pendencias.md` `IDD-SEQ-S4-OPEN-001`.
- Estado: Aberto.

### GAP-007 Re-KYC, vencimento de documento individual versus ciclo completo

- Natureza: regra de negócio, UX do portal.
- Aplicabilidade: Parceiro (manifestação), Comercial (similar), B2C (análogo).
- Origem: DRF Parceiro Step 8.

Descrição: o DRF distingue Re-KYC completo (trigger por tempo, 3/2/1 anos por risco) de vencimento de documento individual (ex: comprovante de endereço 90 dias, documento de identidade no fim da validade). Quando é só um documento que vence, o DRF diz que "não inicia Re-KYC completo, apenas solicita troca do documento". O portal deve exibir um badge diferente para essas duas situações, mas o DRF não detalha.

Pergunta à Travelex: como o portal do parceiro deve diferenciar vencimento de documento individual vs Re-KYC completo? Badge distinto, aba separada, comportamento de alerta escalonado diferente?

- Destinatário: Travelex Produto.
- Impacto se não resolvido: parceiro confunde urgência e escopo de ação.
- Cross-reference: DRF Parceiro Step 8, `registros/pendencias.md` H-02.
- Estado: Aberto.

## Gaps globais com manifestação neste canal

### GAP-008 Critério para tipo de conta no Step 5

- Natureza: regra de negócio, Step 5.
- Aplicabilidade: todos os canais.
- Origem: DRF Step 5.

Descrição: o Step 5 bifurca abertura em correntista (Matera), Conta ADM (NAT) ou não correntista (TEDCIP). O DRF menciona "Pendente definição" sobre o critério que determina cada rota. Não está claro se a decisão é pelo motor, por regra de segmento PJ, por opção explícita no formulário ou por analista de mesa.

Pergunta à Travelex: qual é o critério determinístico para classificar a conta como correntista, ADM ou não correntista? Decisão automática a partir de qual campo? Ou decisão manual por qual papel?

- Destinatário: Travelex Produto.
- Impacto se não resolvido: bloqueia toda a cadeia pós-aprovação do Step 5.
- Cross-reference: DRF Step 5, `registros/pendencias.md` H-01.
- Estado: Aberto. Já rastreado globalmente em H-01; listado aqui por manifestar-se diretamente no canal.

### GAP-009 Patrimônio elevado acima de R$5 milhões, ação isolada versus combinada

- Natureza: regra de negócio, motor de decisão.
- Aplicabilidade: todos os canais.
- Origem: DRF Step 3, campos patrimônio e classificação VIP.

Descrição: patrimônio declarado acima de R$5 milhões gera flag "patrimônio elevado" para monitoramento. O DRF em outros pontos diz que VIP SLA 4h se aplica a "patrimônio alto combinado com PEP ou figura pública". Não está claro se patrimônio elevado sozinho (sem PEP, sem figura pública) dispara algum tratamento diferenciado, ou se é apenas flag silenciosa.

Pergunta à Travelex: patrimônio elevado sozinho aciona alguma regra operacional (fila, SLA, escalação) ou é exclusivamente flag de monitoramento? Se combinado com outros fatores (PEP, figura pública), qual a precedência?

- Destinatário: Travelex Compliance, Travelex PLD.
- Impacto se não resolvido: motor de decisão e mesa não sabem se devem tratar esses clientes com prioridade.
- Cross-reference: DRF Step 3, Step 6.
- Estado: Aberto.

### GAP-010 FATCA/CRS, relação entre nacionalidade estrangeira e autodeclaração fiscal

- Natureza: regra de negócio, formulário.
- Aplicabilidade: todos os canais.
- Origem: DRF Step 3.

Descrição: o DRF tem dois gatilhos para FATCA/CRS: nacionalidade estrangeira (RN17) e autodeclaração "obrigação fiscal no exterior" igual a Sim (RN18A). Algumas passagens sugerem relação OR (qualquer gatilho basta), outras parecem sugerir AND (só se estrangeiro E autodeclaração). Brasileiro com bens no exterior deveria precisar FATCA, mesmo sem ser estrangeiro.

Pergunta à Travelex: a obrigatoriedade de formulário FATCA/CRS é OR (qualquer gatilho dispara) ou AND (ambos necessários)? A resposta correta é OR, mas precisamos de confirmação formal.

- Destinatário: Travelex Compliance.
- Impacto se não resolvido: cliente brasileiro com obrigação fiscal externa pode passar sem FATCA, expondo a banco a falha regulatória.
- Cross-reference: DRF Step 3.
- Estado: Aberto.

### GAP-011 BC Protege+, ordem de execução no pipeline

- Natureza: regra de negócio, sequência de verificações.
- Aplicabilidade: todos os canais.
- Origem: DRF Step 2 (RN10) versus Step 4 Stage 1 do motor.

Descrição: o DRF Step 2 afirma que BC Protege+ é consulta bloqueante da Etapa 1 (KYC Básico), antes de bureaux externos. O Step 4 Stage 1 (Blocking do motor) também menciona tratamento de restrições absolutas, incluindo conceitualmente BC Protege. Há ambiguidade sobre se BC Protege aparece duas vezes no pipeline (Step 2 bloqueante e Stage 1 como revalidação) ou somente no Step 2.

Pergunta à Travelex: BC Protege+ é consultado uma única vez no Step 2 e o resultado propaga, ou é revalidado no Stage 1 do motor? A decisão D-002 fixou a rota (via JD Travelex), mas não a posição no pipeline.

- Destinatário: Travelex Engenharia, Travelex Compliance.
- Impacto se não resolvido: duplicação de consulta, incerteza sobre qual estado é autoritativo, risco de divergência temporal.
- Cross-reference: DRF Step 2 RN10, DRF Step 4, `registros/contradicoes.md` I-02, `registros/decisoes.md` D-002.
- Estado: Aberto.

### GAP-012 VDO, ordem de execução entre Step 5 e Step 6

- Natureza: regra de negócio, sequência.
- Aplicabilidade: todos os canais.
- Origem: DRF Step 5 e Step 6.

Descrição: Verificação Documental Obrigatória (VDO) aparece em Step 5 ("obrigatório antes da ativação da conta") e em Step 6 ("N1 Cadastro calcula VDO não-VOSTRO no SAGA/GDAE"). Não está claro se VDO para casos ALLOW diretos do motor é executado em Step 5 automaticamente, e se para casos REVIEW é executado em Step 6 pelo analista antes do parecer.

Pergunta à Travelex: para ALLOW direto do motor, quem executa o VDO, em que momento? Para REVIEW que vai à mesa, o VDO é parte do trabalho do analista antes da decisão ou vem depois? Quem preenche o sistema SAGA/GDAE nos casos não-VOSTRO?

- Destinatário: Travelex Produto, Travelex Compliance.
- Impacto se não resolvido: bloqueia definição do pós-aprovação automático e do fluxo da mesa.
- Cross-reference: DRF Step 5, DRF Step 6, `registros/pendencias.md` H-06.
- Estado: Aberto.

### GAP-013 Normalização do score comportamental Nethone

- Natureza: regra de negócio, motor de decisão.
- Aplicabilidade: todos os canais.
- Origem: DRF Step 4 Stage 3 (Fraude).

Descrição: Nethone devolve score típico de 0 a 100. O motor FPP opera em escala 0 a 1000. Não está documentado se o score Nethone é pesado como fator bruto (peso máximo 60 pontos no score final) ou se é normalizado previamente. Sem isso, não é possível reproduzir o cálculo final do score.

Pergunta à Travelex: qual a função de transformação do score Nethone para a contribuição no score FPP? É linear (score_fpp = nethone × 0,6), escalonada (faixas de risco), ou outro esquema?

- Destinatário: Travelex PLD, Guardline Engenharia.
- Impacto se não resolvido: motor não é auditável nem reproduzível.
- Cross-reference: DRF Step 4 Stage 3, DRNF Anexo D (testes), `registros/aprofundamentos.md` K.2.
- Estado: Aberto.

### GAP-014 Retomada de cadastro que já passou pelo motor

- Natureza: regra de negócio, fluxo de atualização.
- Aplicabilidade: todos os canais.
- Origem: DRF Step 2 (enum `tipo_cadastro = RETOMADA`).

Descrição: o enum `tipo_cadastro` inclui `RETOMADA` para cadastros marcados como Parcial no SOCC. O DRF diz que a jornada "retoma de onde parou". Não está claro o que acontece se o cadastro anterior já foi ao motor e recebeu um score (e depois ficou parcial por algum motivo): o novo score é recalculado do zero, somado ao anterior, ou o caso aproveita o veredito anterior se ainda válido?

Pergunta à Travelex: na retomada, o motor recalcula o score do zero com os dados completos, ou há alguma lógica de reuso do score anterior? Existe janela de validade do score (ex: 30 dias)?

- Destinatário: Travelex PLD, Travelex Produto.
- Impacto se não resolvido: retomadas podem gerar decisões inconsistentes com a jornada original.
- Cross-reference: DRF Step 2, DRF Step 4.
- Estado: Aberto.

## Gaps globais já rastreados em `registros/`

Itens que afetam o canal Parceiro mas cuja resolução é gerida globalmente nos registros do projeto. Incluídos aqui apenas por rastreabilidade.

ID|Tema|Arquivo|Relevância ao Parceiro
---|---|---|---
H-03|Thresholds GoodGuys|`registros/pendencias.md`|Afeta decisão do motor em casos com histórico positivo
H-09|Contratos SOCC Registro e Matera Abertura (RF-API-005, RF-API-006)|`registros/pendencias.md`|Cadeia pós-aprovação; 1766 cobre Matera, SOCC Registro ainda pendente
H-13 / D-004|Raiz CNPJ|`registros/pendencias.md`, `registros/decisoes.md`|Detecção de filial no Step 2
H-17|Mensagens de reprovação por classe|`registros/pendencias.md`|Insumo direto da matriz anti tipping-off deste canal
H-20|Volumetria acordada|`registros/pendencias.md`|Dimensionamento do portal e da CMP
H-25 / H-26|Canais formais de incidente e pontos de contato|`registros/pendencias.md`|Suporte operacional ao parceiro
H-28|Semântica de "PJ Comum"|`registros/pendencias.md`|Classificação de segmento no Step 3
I-02|BC Protege+ bloqueante vs REVIEW|`registros/contradicoes.md`|Reconciliada em D-002; ordem detalhada em GAP-011
IDD-CNL-OPEN-004|Política de disparo de canais cliente|`registros/pendencias.md`|Qual evento dispara e-mail/SMS/WhatsApp ao parceiro
IDD-CNL-OPEN-005|Conteúdo de mensagens anti tipping-off|`registros/pendencias.md`|Insumo direto da matriz anti tipping-off deste canal
IDD-EVT-OPEN-004|`secure_link_url` em `onboarding.pending`|`registros/pendencias.md`|Relacionado a GAP-003

## Procedimento de resolução

Um gap listado aqui percorre um dos caminhos:

1. Resolvido bilateralmente no ciclo de revisão: migra para `registros/decisoes.md` com ID `D-NNN` e ID `GAP-NNN` preservado como referência de origem. Entrada atualizada em Histórico de fechamentos (§abaixo) e remoção da lista acima.
2. Confirmado como contradição entre artefatos: migra para `registros/contradicoes.md` como `I-NN` com nota de origem do `GAP-NNN`.
3. Confirmado como incerteza estratégica persistente: migra para `registros/incertezas.md` como `J-NN`.
4. Confirmado como tema estruturalmente adiado: migra para `registros/aprofundamentos.md` como `K.N`.
5. Revelado como scope creep ou scope gap: migra para `04_scope_creep_gap.md` como `ESC-CREEP-NNN` ou `ESC-GAP-NNN`.

Em todos os casos, o ID `GAP-NNN` é preservado na entrada de destino para rastreabilidade; não é reaproveitado.

## Histórico de fechamentos

Nenhum gap fechado até 2026-04-17.
