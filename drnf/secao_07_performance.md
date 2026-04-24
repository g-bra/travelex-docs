# DRNF, Seção 7: Performance

Documento de Requisitos Não Funcionais. Projeto de Onboarding Travelex Bank sobre plataforma Guardline.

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
0.2|2026-04-23|Guardline|Conversão para formato compacto; padronização de metadata; valores de throughput-alvo e picos sazonais consolidados como pendência H-30; cross-refs atualizadas.
0.1|2026-04-15|Guardline|Versão inicial.

## 7. Performance

Performance é tratada neste DRNF pelas três lentes que importam para a experiência operacional: latência de componentes individuais, tempo fim a fim por jornada e capacidade de absorver carga com degradação previsível. Os alvos estabelecidos aqui refletem os compromissos assumidos pela Guardline frente à Travelex e orientam escolhas de arquitetura (cache, replicação, escala horizontal). Quando um valor numérico depende da volumetria esperada do projeto, dado ainda pendente de consolidação com a Travelex, o requisito é estrutural e o valor numérico específico consta de [`registros/pendencias.md`](../registros/pendencias.md) H-30 e [`registros/incertezas.md`](../registros/incertezas.md) J-01, J-02, J-10.

### 7.1 Princípios de desempenho

A plataforma é dimensionada para atender o fluxo de onboarding com latência previsível e capacidade de escala proporcional à demanda. Medições são expressas em percentis (P50, P95, P99), com P95 como referência default quando um valor é citado sem qualificador. A observabilidade de latência é contínua, com alertas em desvio sustentado do SLO.

ID|Requisito|Nível
---|---|---
PRF-PRI-001|A Guardline DEVE medir latência de toda chamada a endpoint externo, toda operação interna relevante e todo fluxo de usuário, em percentis P50, P95 e P99, com retenção mínima compatível com análise de tendência mensal.|MUST
PRF-PRI-002|Desvios sustentados acima do P95 acordado para qualquer componente DEVEM disparar alerta operacional conforme Anexo A (Observabilidade).|MUST
PRF-PRI-003|A plataforma DEVERIA preferir caminho de execução bloqueante para operações essenciais à decisão do usuário e caminho assíncrono para operações derivadas (geração de Dossiê, emissão de webhook, reporte regulatório), preservando a percepção de velocidade na superfície do cliente.|SHOULD

### 7.2 Latência por componente

Os alvos de latência abaixo são compromissos da Guardline. Alvos aplicáveis à API Travelex estão na Seção 6 e são obrigação da contraparte. Valores expressam a janela P95 observada em condições operacionais normais; o P99 correspondente não DEVE ultrapassar o dobro do P95 para o mesmo componente, salvo exceção justificada em adendo.

ID|Requisito|Nível
---|---|---
PRF-LAT-001|Endpoints da API Guardline consumidos pela Travelex DEVEM apresentar latência P95 inferior a 500 ms em produção, medida da chegada da requisição até a emissão da resposta pelo backend Guardline.|MUST
PRF-LAT-002|O motor FPP DEVE concluir o pipeline de scoring (stages Blocking, Cadastro e PLD, Fraude) em P95 inferior a 3 segundos, considerando execução sequencial dos stages e consolidação final.|MUST
PRF-LAT-003|O carregamento inicial do iframe do ONP, da chegada do primeiro byte à emissão do evento PostMessage `ready`, DEVE ocorrer em P95 inferior a 2 segundos sob rede dentro dos limites definidos em 7.5.|MUST
PRF-LAT-004|A tipificação e extração por OCR IA sobre documento societário DEVE concluir em P95 inferior a 5 segundos para arquivos dentro do limite de 8 MB. Tempos superiores DEVEM ser tratados de forma assíncrona, com o usuário notificado do processamento em andamento.|MUST
PRF-LAT-005|A geração de narrativa pela Kevin IA como insumo ao N2 PLD DEVE concluir em P95 inferior a 10 segundos. A narrativa é operação de apoio e não bloqueia a decisão humana.|MUST
PRF-LAT-006|A entrega de webhook ao endpoint da Travelex, da geração do evento até a primeira tentativa de POST, DEVE ocorrer em P95 inferior a 1 segundo após a decisão que origina o evento.|MUST
PRF-LAT-007|Consultas a bureaux externos aplicam timeouts individuais definidos na Seção 8. A latência percebida pelo pipeline FPP incorpora esses timeouts e o caminho de fallback quando aplicável.|MUST

### 7.3 Tempo fim a fim por jornada

Os tempos fim a fim refletem a experiência completa do cliente ou do operador, da abertura da jornada ao desfecho. Os valores abaixo são alvos operacionais; desvios relevantes DEVEM ser investigados como potencial degradação de produto.

ID|Requisito|Nível
---|---|---
PRF-FLX-001|O fluxo de onboarding, da primeira interação do cliente com o ONP até a emissão de decisão automática ALLOW ou BLOCK pelo motor FPP, DEVE concluir em P95 inferior a 10 minutos, excluído o tempo livre do cliente no preenchimento.|MUST
PRF-FLX-002|O fluxo REVIEW, da chegada do caso à CMP até a primeira ação registrada por analista, DEVE iniciar em janela compatível com o SLA da fila; casos VIP DEVEM ser priorizados com SLA de 4 horas conforme DRF.|MUST
PRF-FLX-003|O fluxo de Re-KYC, da abertura da sessão de atualização à conclusão da reclassificação pelo motor FPP, DEVE concluir em P95 inferior a 20 minutos, excluído o tempo livre do cliente no preenchimento.|MUST
PRF-FLX-004|Transições entre steps do ONP DEVEM ocorrer em P95 inferior a 1 segundo, medidas entre submissão do step pelo cliente e renderização do próximo.|MUST

### 7.4 Throughput e capacidade

A capacidade de absorver carga depende da volumetria real do projeto. Enquanto os valores absolutos não estão formalizados, a plataforma assume padrão estrutural de escalabilidade e absorção previsível de picos, com dimensionamento revisto após a primeira janela operacional. Os valores numéricos pendentes estão em [`registros/pendencias.md`](../registros/pendencias.md) H-30 e [`registros/incertezas.md`](../registros/incertezas.md) J-01 e J-02.

ID|Requisito|Nível
---|---|---
PRF-TPS-001|A plataforma DEVE ser dimensionada para o throughput-alvo acordado com a Travelex, com folga mínima de 30% acima do pico esperado em horário normal de operação.|MUST
PRF-TPS-002|A plataforma DEVE absorver picos sazonais declarados pela Travelex em adendo (por exemplo, janela de campanha, fim de ano, retorno de feriado) sem violação dos SLOs de latência em 7.2 e 7.3. Calendário de picos consolidado em [`registros/incertezas.md`](../registros/incertezas.md) J-02.|MUST
PRF-TPS-003|Em degradação por saturação, a plataforma DEVE priorizar operações de decisão em curso (fluxos ativos) sobre operações de fundo (geração de relatórios, reprocessamentos em lote), preservando a experiência do cliente final.|MUST
PRF-TPS-004|Limites de rate limiting aplicados à API Guardline (`INT-API-008`) DEVEM ser dimensionados acima da taxa máxima prevista de uso legítimo pela Travelex e ajustáveis sob demanda com aviso prévio.|MUST
PRF-TPS-005|A Guardline DEVE revisar o dimensionamento ao menos trimestralmente, com base em métricas observadas de volumetria e latência, ajustando capacidade horizontal conforme necessário.|MUST

### 7.5 Requisitos de rede para o cliente

A jornada B2C e a jornada Parceiro com link whitelabel dependem de rede do cliente. Abaixo dos limites definidos, a biometria e o carregamento de documentos podem falhar de forma sistemática. O ONP detecta condições adversas e orienta o cliente antes de interromper o fluxo.

ID|Requisito|Nível
---|---|---
PRF-NET-001|O ONP DEVE operar com banda mínima de 1 Mbps em mobile e em desktop, dimensionada para suportar captura de biometria e upload de documentos.|MUST
PRF-NET-002|A latência de rede aceitável entre cliente e ONP DEVE ser inferior a 150 ms em RTT. Acima desse limite, o ONP DEVERIA orientar o cliente a alternar rede antes de iniciar biometria.|MUST
PRF-NET-003|A perda de pacotes aceitável DEVE ser inferior a 1%. Perda superior detectada em tempo real DEVE disparar mensagem orientativa ao cliente, com possibilidade de retomada posterior.|MUST
PRF-NET-004|O ONP DEVE detectar interrupções de rede em captura biométrica e em upload de documento e retomar automaticamente sem perda de progresso quando a conexão for restabelecida dentro da janela de sessão (`SEG-TKN-005`).|MUST

### 7.6 Escalabilidade

A escalabilidade da plataforma é horizontal por default, com componentes sem estado de longa duração em instâncias de aplicação e estado persistente em camadas dedicadas (banco de dados, cache, armazenamento de documentos). Cache de sessão é usado para manter a experiência do iframe fluida, e réplicas de leitura descarregam consultas de alto volume.

ID|Requisito|Nível
---|---|---
PRF-SCL-001|Componentes de aplicação Guardline (backend da API, processadores do FPP, workers de OCR IA, workers de Kevin IA) DEVEM escalar horizontalmente, sem exigência de afinidade de sessão fora do estritamente necessário à coleta biométrica.|MUST
PRF-SCL-002|A plataforma DEVE utilizar cache distribuído (tipicamente Redis ou equivalente) para estados de sessão do ONP e para consolidação de scores intermediários, com políticas de expiração alinhadas aos ciclos de vida definidos em 3.8.|MUST
PRF-SCL-003|O banco de dados de produção DEVE operar com réplicas de leitura para absorver consultas de CMP, relatórios e telemetria sem degradar o caminho transacional.|MUST
PRF-SCL-004|Auto-scaling DEVE ser configurado por componente com gatilhos de escala proporcional à carga observada (CPU, memória, profundidade de fila, latência P95), com janelas de descalada conservadoras para evitar oscilação.|MUST
PRF-SCL-005|Componentes com estado de longa duração (banco de dados, armazenamento de documentos) DEVEM ter plano de escala vertical documentado, com janelas de manutenção coordenadas com a Travelex conforme `DEP-SLA-003`.|MUST
PRF-SCL-006|A plataforma DEVERIA oferecer isolamento de tráfego entre classes de operação (por exemplo, API cliente, API interna CMP, pipeline FPP, ingestão de webhook) em clusters ou filas dedicadas, reduzindo propagação de contenção cruzada.|SHOULD
