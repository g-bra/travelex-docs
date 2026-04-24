# DRNF, Anexo F: Ambiente do cliente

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
0.2|2026-04-23|Guardline|Conversão para formato compacto; padronização de metadata. Nota adicionada sobre H-32 (política de cookies do ONP em contexto cross-origin) como pendência que evoluirá a requisito próprio.
0.1|2026-04-15|Guardline|Versão inicial.

## Anexo F. Ambiente do cliente

Este anexo consolida requisitos relacionados ao ambiente em que o cliente acessa o ONP: navegadores suportados, dispositivos móveis suportados, restrições de ambiente aplicáveis (device posture, por extensão dos requisitos de segurança da Seção 3.11) e internacionalização (idiomas, formatos localizados). Requisitos de rede do cliente estão na Seção 7.5.

A política específica de cookies do ONP em contexto cross-origin (SameSite, Secure, HttpOnly, CNAME first-party, fallback para navegadores com cookies bloqueados) está consolidada em [`registros/pendencias.md`](../../registros/pendencias.md) H-32 e evoluirá a requisito próprio em próxima iteração deste anexo.

### F.1 Navegadores suportados em desktop

O ONP é testado e suportado nas versões atuais das principais engines de navegador. Versões abaixo dos mínimos declarados recebem mensagem orientando atualização. Compatibilidade total com navegadores muito antigos ou alternativos não está escopada.

ID|Requisito|Nível
---|---|---
CLI-DSK-001|O ONP DEVE ser totalmente funcional nos seguintes navegadores desktop, em versões mínimas: Google Chrome e Chromium v90 ou superior; Microsoft Edge v90 ou superior; Mozilla Firefox v88 ou superior; Apple Safari v14 ou superior.|MUST
CLI-DSK-002|Navegadores abaixo dos mínimos declarados DEVEM receber mensagem orientativa ao cliente, com indicação da versão mínima e sugestão de atualização, sem permitir avanço na jornada.|MUST
CLI-DSK-003|O ONP DEVE ser testado periodicamente nas versões vigentes dos navegadores suportados, com suite automatizada cobrindo fluxos críticos.|MUST
CLI-DSK-004|Navegadores não listados (por exemplo, Opera, Brave) PODEM funcionar com base em compatibilidade Chromium, sem garantia formal. Incidentes reportados em navegadores não listados são tratados em melhor esforço.|MAY

### F.2 Dispositivos móveis suportados

O ONP suporta mobile iOS e Android, com dependência de acesso a câmera e sensores essenciais para biometria. Versões de sistema operacional mínimas refletem suporte a APIs necessárias.

ID|Requisito|Nível
---|---|---
CLI-MOB-001|O ONP DEVE ser totalmente funcional em iOS v14 ou superior, via Safari mobile, e em Android com Chrome Mobile v90 ou superior ou Firefox Mobile v88 ou superior.|MUST
CLI-MOB-002|Sensores essenciais ao liveness (acelerômetro, giroscópio, magnetômetro) e câmera frontal DEVEM estar disponíveis e autorizados pelo cliente. Recusa de permissão segue `SEG-DVC-006` (bloqueio do fluxo com mensagem orientativa).|MUST
CLI-MOB-003|Aplicativos in-app browsers (por exemplo, webview de aplicativos de terceiros) PODEM apresentar restrições sobre acesso a câmera e sensores. Quando detectados, o ONP DEVERIA orientar o cliente a abrir o link no navegador padrão do dispositivo.|SHOULD
CLI-MOB-004|O ONP DEVE adaptar sua interface a orientação de tela (portrait ou landscape), densidade de pixels variável e dimensão de viewport comum em dispositivos mobile recentes.|MUST

### F.3 Restrições de ambiente

Ambientes com indicadores de fraude ou manipulação (root, jailbreak, emulador, navegador anônimo, câmera virtual) são bloqueados, conforme Seção 3.11. Este anexo detalha os bloqueios do ponto de vista do cliente, consolidando o contrato de experiência.

ID|Requisito|Nível
---|---|---
CLI-AMB-001|O ONP DEVE aplicar os bloqueios definidos em `SEG-DVC-001` a `SEG-DVC-008`: câmera virtual e mídia pré-gravada; dispositivos com root ou jailbreak; emuladores móveis e máquinas virtuais desktop; navegadores em modo privado ou anônimo; recusa de permissão a recursos essenciais; extensões suspeitas quando detectadas.|MUST
CLI-AMB-002|O cliente bloqueado por posture de dispositivo DEVE receber mensagem clara e orientativa, no idioma detectado, indicando a razão genérica do bloqueio (por exemplo, ambiente detectado como não suportado) sem expor detalhes técnicos que facilitem contorno.|MUST
CLI-AMB-003|Mensagens de bloqueio DEVEM orientar o cliente a utilizar navegador padrão, dispositivo sem comprometimento detectado e permissões mínimas autorizadas. Fallback presencial não é escopado neste DRNF (cross-ref `SEG-DVC-006`).|MUST
CLI-AMB-004|O ONP NÃO DEVE persistir informação no dispositivo do cliente além do estritamente necessário à sessão em andamento, respeitando `SEG-TKN-002` e minimizando exposição local. A política específica de cookies e storage em contexto cross-origin está consolidada em [`registros/pendencias.md`](../../registros/pendencias.md) H-32.|MUST

### F.4 Internacionalização

A plataforma suporta três idiomas: português brasileiro como padrão, inglês e espanhol. A seleção ocorre por detecção automática do cabeçalho `Accept-Language` do navegador, com possibilidade de troca manual pelo cliente. Mensagens, rótulos de formulário, e-mails emitidos à Travelex (para envio ao cliente) e páginas de erro DEVEM estar cobertas em todos os idiomas suportados.

ID|Requisito|Nível
---|---|---
CLI-INT-001|O ONP DEVE oferecer interface completa em português brasileiro (pt-BR) como idioma padrão, inglês (en) e espanhol (es), cobrindo rótulos de formulário, mensagens de status, mensagens de erro e textos de orientação.|MUST
CLI-INT-002|A detecção inicial de idioma DEVE ser baseada no header `Accept-Language` do navegador, com preferência por pt-BR quando o cabeçalho for ambíguo ou incluir apenas locales não suportados.|MUST
CLI-INT-003|O cliente DEVE poder alternar o idioma manualmente durante a sessão, via controle visível na interface, sem perda de estado preenchido.|MUST
CLI-INT-004|Mensagens emitidas via canais Travelex (e-mail, SMS, WhatsApp) sob orquestração da Guardline DEVEM observar o idioma selecionado pelo cliente na sessão.|MUST
CLI-INT-005|Formatos localizados (datas, números, moedas, telefones na apresentação ao cliente) DEVEM seguir convenções de cada locale, enquanto APIs e logs mantêm os formatos canônicos de §1.4.3 (ISO 8601 em UTC, telefone E.164, CPF e CNPJ em dígitos).|MUST
CLI-INT-006|Traduções DEVEM ser revisadas por profissional qualificado na respectiva língua, evitando traduções automáticas sem revisão humana em textos regulatórios ou de compliance.|MUST
CLI-INT-007|Novos idiomas além dos três suportados PODEM ser introduzidos via adendo, com atualização deste anexo e revisão de escopo.|MAY
