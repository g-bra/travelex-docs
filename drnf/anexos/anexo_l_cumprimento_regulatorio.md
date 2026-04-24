# DRNF, Anexo L: Cumprimento regulatório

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
0.2|2026-04-23|Guardline|Conversão para formato compacto; padronização de metadata. L.4 marca "Resolução 4373/2014" como pendente de revalidação ([`registros/pendencias.md`](../../registros/pendencias.md) H-38) em razão de possíveis substituições em normativos mais recentes do BCB; L.6 marca "Resolução Conjunta BCB/CVM sobre PSAV" como pendente de revalidação frente à Lei 14.478/2022 e à Resolução BCB 330/2023 (H-39).
0.1|2026-04-15|Guardline|Versão inicial.

## Anexo L. Cumprimento regulatório

Este anexo oferece a vista regulatória do DRNF: mapa síntese entre controles declarados nas seções anteriores e as normas a que esses controles atendem. O objetivo é permitir que a Travelex, como controladora e regulada, demonstre a cobertura de cada obrigação por meio de referência estável a requisitos numerados deste DRNF. O anexo NÃO estabelece novos requisitos; consolida e correlaciona os existentes.

A lista de normas não é exaustiva. Cobre as normas de maior aplicabilidade direta ao escopo de onboarding, compliance PLD, proteção de dados pessoais e segurança da informação no projeto. Padrões internacionais de mercado (ISO 27001, SOC 2, PCI DSS) aparecem como referência de aderência técnica, sem exigência formal de certificação, conforme §1.5 e [`registros/aprofundamentos.md`](../../registros/aprofundamentos.md) K.4.

### L.1 CMN 3978/2020 e BCB 277/2022 (PLD)

A Resolução CMN 3978/2020 e a Resolução BCB 277/2022 estabelecem, entre outras obrigações, retenção mínima de dados cadastrais e de operações, abordagem baseada em risco, due diligence diferenciada por perfil, monitoramento contínuo, tratamento reforçado de PEP, trilha auditável de decisões e guarda de registros que permita reconstituição histórica.

Obrigação|Requisitos DRNF que atendem
---|---
Retenção mínima de 10 anos de dados|`LGP-RET-001`, `DSP-BKP-005`, `AUD-RET-001`
Abordagem baseada em risco|Seção 10 (Governança de configuração), Anexo B (Telemetria), Seção 9 (Auditoria)
Due diligence diferenciada por perfil|DRF + Seção 10 (matrizes por perfil parametrizáveis)
Monitoramento contínuo|Seção 8.7 (refresh de listas e reprocessamento), `DSP-REF-001..005`, Anexo B
Tratamento de PEP|DRF Step 4 + Seção 10 + Seção 9 (trilha imutável)
Four-eyes em decisão regulada|`SEG-RBAC-005`, `AUD-LOG-004`, `AUD-LOG-005`, `GOV-APR-001..008`
Trilha auditável de decisões e de alterações de configuração|`AUD-LOG-001..006`, `AUD-CFG-001..005`
Reconstituição histórica|`GOV-VER-001..005`, `GOV-REP-001..004`, `AUD-DOS-001..006`
Comunicação à autoridade competente em incidente regulado|`INC-LGPD-001..005`, `DEP-OPR-004`, Anexo G

### L.2 LGPD (Lei nº 13.709/2018)

A LGPD disciplina o tratamento de dados pessoais, inclusive sensíveis (biometria), com obrigações sobre base legal, finalidade, minimização, retenção, direitos do titular, transferência internacional, responsabilidade de controladora e operadora, e comunicação de incidente.

Obrigação|Requisitos DRNF que atendem
---|---
Base legal explícita e finalidade declarada|`LGP-BSL-001..005`
Minimização|`LGP-MIN-001..004`
Retenção e eliminação|`LGP-RET-001..006`
Direitos do titular (art. 18)|`LGP-DIR-001..008`, API LGPD dedicada, SLA 15 dias corridos
Transferências internacionais (arts. 33 a 36)|`LGP-INT-001..005`
Relacionamento controladora e operadora (arts. 38 e 39)|`LGP-OPR-001..006`
Comunicação de incidente|`INC-LGPD-001..005`, Anexo G
Segurança no tratamento (art. 46)|Seção 3 integral (TLS 1.3, mTLS, criptografia em repouso, MFA, RBAC, device posture, mascaramento)
Trilha de auditoria e accountability|Seção 9 integral
Evidência de consentimento|`LGP-BSL-005`

### L.3 FATCA e CRS

Obrigações internacionais de reporte tributário. A Travelex, como instituição financeira, opera o reporte via e-Financeira à Receita Federal. A Guardline coleta e transmite os dados pertinentes, sem executar o reporte diretamente.

Obrigação|Requisitos DRNF que atendem
---|---
Coleta de dados relevantes no onboarding|DRF Step 3 (formulário FATCA/CRS), tratada como dado sensível em Seção 4
Transmissão segura à Travelex|`SEG-MTLS-001`, `SEG-CRP-002`, Seção 5
Transferência internacional quando aplicável (e-Financeira e correspondentes)|`LGP-INT-001..005`
Trilha auditável de coleta|Seção 9, `AUD-LOG-001..006`

### L.4 Resoluções BCB sobre câmbio

O mercado de câmbio e os serviços da Travelex operam sob regulamentação específica do Banco Central. A Resolução CMN 4373/2014, citada historicamente no escopo do projeto, está sob revalidação quanto à sua vigência e eventual substituição por normativos mais recentes do BCB (por exemplo, Resolução BCB 277/2022 e Resolução BCB 356/2023). A pendência está consolidada em [`registros/pendencias.md`](../../registros/pendencias.md) H-38 e DEVE ser resolvida antes da elevação deste DRNF a Homologado.

Obrigação|Requisitos DRNF que atendem
---|---
VDO obrigatório antes da ativação|DRF + Seção 10 (regra configurável por perfil e por tipo de cliente)
Classificação e tratamento de cliente VOSTRO|DRF + Seção 10 (matriz de risco dedicada)
Registro de operações e decisões|Seção 9 + Anexo B (telemetria) + Anexo C (relatórios)
Trilha de configuração do motor|Seção 10 e `AUD-CFG-001..005`

### L.5 GAFI / FATF

As recomendações do GAFI orientam a política internacional de PLD, incluindo fatores de risco por país. O DRNF endereça esses fatores por meio da matriz PF Estrangeiro (risco-país) e das rotas de tratamento de PEP e sanções.

Obrigação|Requisitos DRNF que atendem
---|---
Fator de risco por país de origem|DRF (matriz PF Estrangeiro) + Seção 10 (parametrizável)
Sanções internacionais (listas CSNU, OFAC, HMT, OFSI, UN, UE)|DRF Step 4 + `DSP-REF-001..005` + `AUD-LOG-001`
PEP|DRF + Seção 10
Trilha de configuração|`AUD-CFG-001..005`

### L.6 Marco dos Ativos Virtuais e regulação de PSAV

Prestadores de Serviços de Ativos Virtuais (PSAV) recebem tratamento específico como atividade especial em ABR, com análise N2 PLD e flag de "especial atenção". A base regulatória citada historicamente como "Resolução Conjunta BCB/CVM sobre PSAV" está sob revalidação frente à Lei 14.478/2022 (Marco dos Ativos Virtuais) e à Resolução BCB 330/2023, conforme [`registros/pendencias.md`](../../registros/pendencias.md) H-39. A pendência DEVE ser resolvida antes da elevação deste DRNF a Homologado.

Obrigação|Requisitos DRNF que atendem
---|---
Classificação ABR como atividade especial|DRF + Seção 10 (configuração ABR)
Roteamento para N2 PLD|DRF Step 6 + `SEG-RBAC-005`
Monitoramento contínuo|Anexo B + `DSP-REF-001..005`

### L.7 Padrões internacionais de mercado (referência de aderência)

ISO 27001, ISO 27701, SOC 2 e PCI DSS são referências de aderência técnica que informam o desenho dos controles, sem certificação formal exigida no DRNF. A Guardline mantém aderência voluntária onde pertinente.

Padrão|Aderência via DRNF
---|---
ISO 27001 (SGSI)|Seção 3 (segurança), Seção 8 (continuidade), Seção 9 (auditoria), Anexo D (testes e pentest)
ISO 27701 (privacidade)|Seção 4 (LGPD), `LGP-OPR-001..006`, Anexo L.2
SOC 2 (Trust Service Criteria)|Seções 3, 7, 8, 9 e Anexo A (observabilidade)
PCI DSS|Não aplicável direto ao escopo deste DRNF (dados de cartão não são tratados pela plataforma de onboarding). Referência mantida para avaliação futura caso escopo evolua.

### L.8 Síntese e acompanhamento

O mapa deste anexo é revisto em cada ciclo de revisão do DRNF e acompanhado pelo relatório de auditoria semestral (`REP-AUD-003`), que correlaciona cumprimento observado a cada bloco regulatório. Evoluções normativas que afetem o projeto DEVEM disparar revisão conjunta Guardline e Travelex conforme `DEP-OPR-008`, com atualização coordenada do DRNF, do DRF e dos parâmetros do motor FPP quando aplicável.

As revalidações pendentes em H-38 (L.4) e H-39 (L.6) são tratadas como bloqueios para elevação do DRNF a Homologado.
