# Persona e journey map: Canal Parceiro

Onboarding Travelex Bank sobre plataforma Guardline.

Documento de referência que dá rosto ao usuário-fim do canal Parceiro e mapeia sua jornada macro. Serve como âncora humana para todos os artefatos subsequentes deste canal (DRF, copy deck, matriz anti tipping-off, testes).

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

## Persona primária: o parceiro correspondente cambial

### Pedro Machado

Campo|Valor
---|---
Idade|34 anos
Cargo|Gerente de operações
Empresa|TechFX Câmbio (correspondente cambial parceiro da Travelex)
Localização|Campinas, SP
Perfil|Representa um parceiro médio. Perfil análogo existe em cada um dos parceiros da rede.

### Rotina operacional

- Abre de 8 a 12 cadastros de clientes por semana, majoritariamente em dias úteis, horário comercial.
- Trabalha em desktop ou laptop, acessando o Portal do Parceiro da Travelex como ferramenta principal.
- Atende clientes presenciais e remotos, em operações de câmbio pronto, remessa internacional e câmbio turismo.
- Responde por um portfolio próprio: seus clientes, não compartilhados com outros parceiros.
- É orientado pelo comercial Travelex que gere o parceiro (ex: Fernanda, persona do canal Comercial).

### Visibilidade esperada

- Vê apenas os próprios cadastros (segregação por carteira, enforced pela consulta SOCC via OPERTVX-1761).
- Vê status genéricos: aprovado, em análise, pendenciado, não autorizado, aguardando cliente, link expirado.
- Não vê score, motivo de recusa, resultado de bureau, classificação de risco, fila interna de análise. Exigência regulatória anti tipping-off.

### Dores no processo atual

- Prazo de conclusão em semanas para cada cadastro, com re-trabalho manual frequente.
- Falta de visibilidade clara do estado do cadastro entre submissão e decisão.
- Quando há pendência ou recusa, dificuldade em orientar o cliente sem ter acesso a motivos.
- Renovação cadastral (Re-KYC) gerida por planilhas internas, sem alerta automático.

### Motivações no processo novo

- Reduzir tempo por cadastro de semanas para minutos ou horas.
- Ampliar volume semanal sem ampliar equipe.
- Ter ciclo de renovação automático, com alertas preventivos.
- Ter comunicação clara ao cliente via link whitelabel com a identidade visual da Travelex (não a do parceiro, por opção de marca).

## Perfil do cliente atendido pelo parceiro

Majoritariamente pessoas jurídicas de pequeno e médio porte que precisam de conta cambial. Os 11 segmentos PJ formalmente suportados aparecem todos no canal Parceiro:

Segmento|Característica|Risco calculado|Observação
---|---|---|---
CNR Comum|Conta de não residente, empresa sem regulação específica|Calculado pelo motor|Ticket médio
Fundo de Investimento|FIP, FII, FIDC e equivalentes|Calculado pelo motor|Estrutura societária complexa
CNR IF|Instituição financeira não residente|Calculado pelo motor|Documento de autorização BC
Correspondente cambial|Parceiro de câmbio autorizado pelo BC|Calculado pelo motor|Inclui os próprios pares de Pedro
Corretora de câmbio|Operadora autorizada pelo BC|Alto automático|Conta VOSTRO
Trading|Comércio exterior|Alto automático|Conta VOSTRO, registro Siscomex
Agência de turismo|Operadora de turismo|Alto automático|Conta VOSTRO
Remessadora|Empresa de remessa internacional|Alto automático|Conta VOSTRO
Facilitadora|Facilitadora de pagamentos|Alto automático|Conta VOSTRO
Fundos de ativos virtuais|PSAV nacional e estrangeira|Alto automático|Conta VOSTRO
Bets|Operadoras de apostas|Alto automático|Conta VOSTRO

Pessoas físicas aparecem em casos eventuais, tipicamente pelo link whitelabel quando o próprio cliente final conduz o preenchimento.

## Journey map macro

```mermaid
flowchart TD
    Login[Pedro acessa Portal do Parceiro] --> Painel[Painel do parceiro<br/>com últimos cadastros e status]
    Painel --> Escolha{Ação?}

    Escolha -->|Novo cadastro| Modo{Modo de cadastro?}
    Escolha -->|Atualização| Busca[Busca cliente existente]
    Escolha -->|Ver pendência| Pend[Responder pendência pelo portal]
    Escolha -->|Ver alerta Re-KYC| Renov[Iniciar renovação cadastral]

    Modo -->|Pelo parceiro| IframeP[Iframe Guardline<br/>no Portal, sem biometria]
    Modo -->|Link whitelabel| Link[Gera link e envia ao cliente<br/>via e-mail ou SMS]

    Link --> ClienteAcessa[Cliente acessa link<br/>em dispositivo próprio]
    ClienteAcessa --> IframeW[Iframe Guardline whitelabel<br/>com identidade Travelex<br/>e biometria obrigatória]

    IframeP --> KYC[Verificações bloqueantes<br/>identidade, Receita, listas, BC Protege]
    IframeW --> KYC
    Busca --> IframeU[Iframe em modo atualização<br/>dados pré-preenchidos]
    IframeU --> KYC
    Renov --> IframeU

    KYC -->|Bloqueio| MsgGen[Mensagem genérica<br/>ao parceiro e ao cliente]
    KYC -->|Prossegue| Form[Preenchimento do formulário<br/>e upload de documentos]

    Form --> Motor[Motor de decisão avalia o caso]

    Motor -->|Aprovação automática| Aprovado[Caso aprovado<br/>abertura de conta e dossiê]
    Motor -->|Revisão| Mesa[Mesa de decisão<br/>analistas em quatro olhos]
    Motor -->|Reprovação automática| NaoAut[Caso não autorizado<br/>mensagem genérica]

    Mesa -->|Aprova| Aprovado
    Mesa -->|Nega| NaoAut
    Mesa -->|Pendencia| Pend2[Pendência enviada ao parceiro]

    Pend2 --> RespPend[Parceiro contata cliente<br/>e responde pelo portal]
    Pend --> RespPend
    RespPend --> Mesa

    Aprovado --> CicloRK[Entra no ciclo de<br/>renovação cadastral periódica]
    CicloRK --> Renov
```

## Pontos de contato

### Pedro com a plataforma

- Portal do Parceiro (Travelex): dashboard, lista de cadastros, painel de pendências, alertas de Re-KYC.
- Iframe Guardline embedado no portal: preenchimento de dados, upload de documentos, revisão.
- Não opera a CMP, não vê o motor de decisão, não vê as filas internas.

### Pedro com o cliente final

- Fora do sistema, por telefone, e-mail ou presencialmente: captação, explicação do processo, coleta de documentos, orientação em caso de pendência.
- Via link whitelabel: Pedro envia o link e o cliente preenche sozinho; a comunicação subsequente (confirmações, avisos) é feita pelos canais da Travelex com a marca Travelex, não a do parceiro.

### Pedro com a Travelex

- Via comercial Travelex designado (ex: Fernanda): orientação comercial, resolução de casos fora do fluxo padrão, repasse de diretrizes.
- Via canal de suporte formal (a ser designado, pendência H-25 em `registros/pendencias.md`): incidentes, dúvidas técnicas sobre o portal.

## Convergência com outros canais

Embora este documento trate do canal Parceiro, o mesmo modelo de persona será produzido para os canais B2C (cliente direto) e Comercial (Fernanda e similares) em ciclos subsequentes. As três personas compartilham o mesmo pipeline automatizado; divergem em ponto de entrada, visibilidade e canal de comunicação, conforme detalhado no DRF consolidado em `drf/`.
