# Registros

Repositório vivo de pendências, contradições, incertezas, aprofundamentos futuros e decisões tomadas, centralizando o que antes ficava espalhado em anexos do DRNF e em tabelas de "Pontos de detalhamento" dos capítulos do IDD.

## Arquivos

- [Pendências](pendencias.md): itens aguardando decisão externa (tipicamente Travelex).
- [Contradições](contradicoes.md): inconsistências identificadas entre DRF, RNF anterior, tickets Jira e documentação derivada.
- [Incertezas](incertezas.md): questões abertas que dependem de informação, experiência operacional ou decisão estratégica ainda indisponível.
- [Aprofundamentos](aprofundamentos.md): temas com cobertura estrutural intencionalmente reduzida, adiados para ciclos subsequentes.
- [Decisões](decisoes.md): livro-razão cronológico das decisões tomadas, com referência ao item original, cascatas resolvidas e documentos atualizados.

## Convenção

Cada arquivo (exceto `decisoes.md`) segue segmentação de dois níveis:

- Tipo primário: o tipo do registro, refletido no nome do arquivo. Um item aparece em um único arquivo de tipo.
- Origem secundária: por artefato. Seções `DRNF` e `IDD` aparecem em todos os arquivos; seções adicionais (`ED`, `Contratos`) aparecem quando houver conteúdo desses artefatos.

IDs são estáveis. Um item migrado entre arquivos (por exemplo, pendência que se revelou incerteza persistente) preserva o ID original, com registro em histórico em ambos os lados.

Quando um item é resolvido, ele sai do seu arquivo de tipo e entra em `decisoes.md` com data, responsável, decisão, itens correlatos fechados por cascata e documentos atualizados em consequência.

## Como os documentos de origem referenciam este registro

- DRNF: os Anexos H, I, J, K do DRNF passam a ser redirecionamentos curtos para os arquivos correspondentes desta pasta. A numeração H-01 a H-29, I-01 a I-21, J-01 a J-21 permanece estável e endereçável por ID dentro de `pendencias.md`, `contradicoes.md`, `incertezas.md` e `aprofundamentos.md`.
- IDD: as tabelas "Pontos de detalhamento" ao final de cada capítulo e a lista mestre do Arquivo 4 §14 foram substituídas por ponteiros a esta pasta. A numeração `IDD-CTX-OPEN-*`, `IDD-CNL-OPEN-*`, etc. permanece estável.

## Cadência de revisão

Revisão conjunta Guardline e Travelex recomendada mensalmente, com varredura dos cinco arquivos. Itens fechados migram para `decisoes.md` na mesma ocasião.
