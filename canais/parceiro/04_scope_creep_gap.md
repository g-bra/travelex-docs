# Scope creep e scope gap: Canal Parceiro

Onboarding Travelex Bank sobre plataforma Guardline.

Registro formal dos casos em que a documentação da Travelex atribui a si mesma responsabilidade que é da Guardline (scope creep) ou deixa de planejar algo que deveria estar no escopo dela (scope gap), identificados na análise do canal Parceiro.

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
0.1|2026-04-17|Guardline|Versão inicial. Dois casos de scope creep confirmados em revisão anterior (OCR no OPERTVX-1764 e CEP no OPERTVX-1763). Scope gaps aguardando review sistemático.

## Escopo deste documento

Complementa `03_gaps_a_validar.md`. Enquanto aquele lista pontos dúbios ou incompletos na documentação, este aqui trata especificamente de erros de atribuição de responsabilidade entre Travelex e Guardline:

- Scope creep: documentação Travelex afirma fazer o que é responsabilidade Guardline. Distorce o contrato funcional e pode levar a duplicação de esforço, retrabalho, ou pior, a uma implementação que viola o modelo acordado.
- Scope gap: documentação Travelex não planeja o que deveria estar no escopo dela. Risco de descoberta tardia em produção, com gasto operacional inesperado.

Cada item tem ID estável (`ESC-CREEP-NNN` ou `ESC-GAP-NNN`), evidência, posição Guardline, proposta à Travelex, impacto e estado. Procedimento de resolução em §Procedimento ao final.

Este arquivo será substancialmente expandido no review sistemático descrito em §Review sistemático.

## Scope creep confirmado

### ESC-CREEP-001 OCR de documentos atribuído à Travelex em OPERTVX-1764

- Natureza: scope creep, responsabilidade de integração.
- Aplicabilidade: todos os canais (OCR é ação universal do Step 3).
- Origem: ticket OPERTVX-1764, descrição e critérios de aceite.

Evidência: o ticket OPERTVX-1764 descreve API de upload de documentos com OCR como se o processamento OCR fosse responsabilidade Travelex. Inclui seções sobre OCR standard, OCR IA, extração de campos (nome, CPF, CNPJ, data de nascimento, validade), comparação com dados do formulário e geração de flags de divergência, tudo atribuído ao lado Travelex.

Posição Guardline: OCR standard e OCR IA são componentes da plataforma Guardline (ONP e mecanismos internos de processamento documental). O ticket correto no lado Travelex se limitaria a receber os arquivos, armazená-los em storage seguro (S3 ou equivalente) e devolver URL segura para Guardline consumir. Toda a extração e comparação é feita pela Guardline.

Proposta à Travelex: reescrever o escopo do ticket OPERTVX-1764 para refletir apenas a camada de armazenamento. O bloco OCR sai do ticket e fica registrado como responsabilidade Guardline nas referências cruzadas.

- Destinatário: Travelex Produto, Travelex Engenharia.
- Impacto se não corrigido: duas implementações concorrentes de OCR, uma Travelex e uma Guardline, com risco de divergência nos resultados e duplicação de custo. Dúvida sobre qual fonte é autoritativa.
- Cross-reference: OPERTVX-1764, DRF Parceiro Step 3, DRNF Seção 10 (governança do motor), `registros/decisoes.md` (proposta de abrir decisão formal de reatribuição).
- Estado: Aberto. Confirmado por alinhamento anterior.

### ESC-CREEP-002 Consulta de CEP atribuída à Travelex em OPERTVX-1763

- Natureza: scope creep, responsabilidade de integração.
- Aplicabilidade: todos os canais (CEP é ação universal do Step 3).
- Origem: ticket OPERTVX-1763, descrição e critérios de aceite.

Evidência: o ticket OPERTVX-1763 descreve API de consulta de CEP com auto-complete de endereço e classificação interna de risco (Listas 1, 2 ou 3) como se fosse responsabilidade Travelex. Classifica o risco de forma oculta ao usuário e alimenta o motor de decisão com essa informação.

Posição Guardline: a consulta de CEP e a classificação de risco por CEP são responsabilidade Guardline. O ONP consulta provedor externo (ViaCEP, Correios ou equivalente) e a classificação interna é parte da calculadora de risco do FPP, conforme DRNF Seção 10. A Travelex não tem o motor nem a lista de classificação.

Proposta à Travelex: fechar o ticket OPERTVX-1763 como não aplicável, ou reescrever como pedido de dados (a Travelex informa quais CEPs quer classificados de forma específica; a Guardline opera a consulta e a classificação). A referência a Listas 1/2/3 sai do ticket.

- Destinatário: Travelex Produto, Travelex Engenharia.
- Impacto se não corrigido: duplicação da consulta de CEP e risco de divergência na classificação de risco entre duas implementações.
- Cross-reference: OPERTVX-1763, DRF Parceiro Step 3 RN47, DRNF Seção 10, `registros/decisoes.md`.
- Estado: Aberto. Confirmado por alinhamento anterior.

## Scope gap confirmado

Nenhum item confirmado até 2026-04-17. Entradas serão abertas no review sistemático.

## Candidatos a scope creep ou scope gap sob análise

Lista preliminar de pontos suspeitos identificados durante o estudo consolidado do canal Parceiro. Cada item precisa ser validado em reunião bilateral antes de subir a `ESC-CREEP-*` ou `ESC-GAP-*` formal. Listado aqui para não perder a pista.

Candidato|Origem|Natureza provável|Observação
---|---|---|---
Política de disparo de canais ao cliente|DRNF `DEP-OPR-005` vs tickets Travelex|scope gap|Travelex é dona do envio (e-mail/SMS/WhatsApp), mas nenhum ticket formaliza a infraestrutura; candidato a abrir `ESC-GAP-001`.
Templates de notificação de encerramento|DRF Encerramento, histórias `OPERTVX-ENC-*`|scope gap|Histórias existem mas sem ticket OPERTVX formal para a camada de envio.
Gestão do portal do parceiro|DRF Parceiro|scope creep parcial|Travelex é dona do portal, mas algumas telas e estados descritos no DRF pertencem mais à camada iframe (Guardline); separar o que é responsabilidade de cada lado.
Classificação de risco por CEP (Listas 1/2/3)|OPERTVX-1763|scope creep|Confirmado como parte do ESC-CREEP-002. Monitorar se o conceito "Listas 1/2/3" aparece em outros tickets.
Documentoscopia no upload|DRF Step 3 e OPERTVX-1764|scope creep|Documentoscopia é responsabilidade Guardline; verificar se o ticket referencia como responsabilidade Travelex.
Kevin IA, narrativa na mesa|DRF Step 6|—|Confirmar que Travelex entende que é componente Guardline, não Travelex.
Dossiê PDF de encerramento e reativação|DRF Encerramento|scope gap potencial|Quem gera, em que formato, e quem armazena após encerramento? Pode haver lacuna.

## Procedimento de resolução

Um item listado aqui percorre um dos caminhos:

1. Confirmado em revisão bilateral com evidência aceita pela Travelex: o ticket Jira afetado é corrigido ou fechado, e o item aqui muda para estado Resolvido com cross-reference para o ticket atualizado. Entrada adicionada em `registros/decisoes.md` com ID `D-NNN`.
2. Contestado pela Travelex com contra-argumento: se aceito, o item é retirado daqui e passa a constar apenas no histórico de alterações com nota. Se não aceito, vira contradição formal em `registros/contradicoes.md` como `I-NN`.
3. Confirmado mas sem disposição imediata para corrigir: permanece aberto aqui com estado Reconhecido, aguardando próximo ciclo de alinhamento.
4. Escalação a Legal: casos em que a Guardline assume o custo de implementar o que a Travelex deveria (ou vice-versa) precisam de clareza contratual. Item escalado para adendo de contrato.

Em todos os casos, o ID `ESC-CREEP-NNN` ou `ESC-GAP-NNN` é preservado.

## Review sistemático

Planejado com o usuário: revisão ticket por ticket dos 14 tickets ativos do épico OPERTVX-1760 (1761, 1762, 1763, 1764, 1765, 1766, 1767, 1768, 1769, 1771, 1772, 1773, 1776, 1777), em lotes de 3-4 tickets por sessão. Formato de cada sessão:

1. Guardline apresenta briefing por ticket: escopo afirmado no ticket versus responsabilidade real segundo DRNF/IDD.
2. Candidatos a scope creep ou scope gap são apontados com evidência.
3. Usuário confirma, contesta ou rejeita cada candidato.
4. Candidatos confirmados viram `ESC-CREEP-NNN` ou `ESC-GAP-NNN` neste arquivo.
5. Candidatos contestados podem migrar para `registros/contradicoes.md` como `I-NN` para reconciliação bilateral.

Saídas esperadas do review completo:

- Lista final de correções solicitadas à Travelex, por ticket.
- Matriz de responsabilidades atualizada (Guardline x Travelex) por área funcional.
- Eventual errata formal Guardline → Travelex em adendo.

## Histórico de fechamentos

Nenhum item fechado até 2026-04-17.
