# Registro de decisões tomadas

Livro-razão cronológico das decisões tomadas ao longo da consolidação da documentação. Cada entrada preserva o ID do item original, registra a decisão, identifica itens correlatos que foram fechados por cascata e lista os documentos atualizados em consequência.

Entradas são cronológicas, mais recentes no topo.

## 2026-04-17

### D-004. Raiz CNPJ como consulta ao SOCC Travelex

- Item original: `IDD-CTX-OPEN-004`
- Itens correlatos fechados por cascata: parcial sobre `IDD-EPT-TVX-OPEN-002` (reduz o conjunto de itens bloqueados a IB PF e IB PJ; Raiz CNPJ deixa de ser "sem story", passa a ser endpoint Travelex a formalizar)
- Decisão: a verificação de Raiz CNPJ (primeiros 8 dígitos para identificar filial ou matriz) é responsabilidade da Travelex, implementada como consulta ao SOCC. A Guardline chama endpoint Travelex que verifica se a raiz do CNPJ já consta no SOCC e retorna o status.
- Documentos atualizados: IDD §2.1 (nota atualizada), IDD §8.1 (BUR associada se aplicável). A pendência `H-13` do DRNF passa a descrever "formalização do endpoint Travelex de consulta por raiz do CNPJ no SOCC", e não mais "ausência de story"; permanece em pendências até adendo de contrato.
- Observação: apesar de a responsabilidade estar decidida, o endpoint técnico e seu contrato ainda dependem de formalização pela Travelex; o item permanece como pendência operacional específica no registro de pendências.

### D-003. Rota da Receita Federal direta pela Guardline

- Item original: `IDD-CTX-OPEN-003`
- Itens correlatos fechados por cascata: `IDD-EPT-TVX-OPEN-005`, `IDD-SEQ-S1-OPEN-003`, `IDD-BUR-OPEN-001` (parte Receita)
- Decisão: a consulta de status de CPF e CNPJ na Receita Federal é executada diretamente pela Guardline, sem intermediação Travelex. A Guardline assume a custódia do contrato de integração com o provedor da consulta à Receita Federal.
- Documentos atualizados: IDD §2.1 (notas de leitura), IDD §8.1 (tabela de bureaux, BUR-002 passa a ter rota "direta pela Guardline").

### D-002. Rota do BC Protege+ via intermediação Travelex

- Item original: `IDD-CTX-OPEN-002`
- Itens correlatos fechados por cascata: `IDD-EPT-TVX-OPEN-004`, `IDD-SEQ-S1-OPEN-002`, `IDD-BUR-OPEN-001` (parcialmente, ver D-003)
- Decisão: o BC Protege+ é consultado pela Guardline via intermediação da Travelex, usando a integração Travelex JD. A Guardline não chama o SRC do Banco Central diretamente; a chamada trafega através de endpoint exposto pela Travelex que intermedia a consulta ao BC.
- Documentos atualizados: IDD §2.1 (notas de leitura), IDD §8.1 (tabela de bureaux, rota confirmada para BUR-001).
- Efeito no Anexo I do DRNF: a entrada I-02 ("BC Protege+ bloqueante versus REVIEW") mantém-se como contradição já resolvida no DRNF (bloqueante); a rota passa a ser definitivamente via Travelex JD.

### D-001. Orquestração da cadeia pós-aprovação Travelex

- Item original: `IDD-CTX-OPEN-001`
- Itens correlatos fechados por cascata: `IDD-SEQ-S1-OPEN-001`, `IDD-ORC-OPEN-001`, `IDD-PRI-OPEN-001`
- Decisão: a cadeia pós-aprovação no lado Travelex (registro SOCC, abertura Matera ou NAT ou TEDCIP, liberação IB, disparo de canal ao cliente) é orquestrada internamente pela Travelex, a partir do recebimento do webhook `onboarding.approved` emitido pela Guardline. A Guardline não chama individualmente cada endpoint dessa cadeia em sucessão.
- Documentos atualizados: IDD §2.1 (notas de leitura), IDD §9.1 (sequência S1 deixa de apresentar o bloco "ordem a confirmar com Travelex"), IDD §10.1 (matriz de orquestração em linha com `IDD-ORC-002`).
- Referência simétrica no DRNF: `DEP-OPR-001` e itens subsequentes.
