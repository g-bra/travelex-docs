# DRNF, Documento de Requisitos Não Funcionais

Projeto de Onboarding Travelex Bank sobre plataforma Guardline.

Estado atual da coleção: corpo (seções 1 a 11) e anexos A-G, L em versão 0.2 (Proposto); anexos H-K migrados para `registros/` em versão 0.3/0.4 (redirecionamentos estáveis). Snapshot de 2026-04-23, ciclo pré-apresentação bilateral.

## Corpo

1. [Apresentação](secao_01_apresentacao.md)
2. [Arquitetura e ambientes](secao_02_arquitetura.md)
3. [Segurança](secao_03_seguranca.md)
4. [Privacidade e LGPD](secao_04_privacidade_lgpd.md)
5. [Contratos de integração](secao_05_contratos_integracao.md)
6. [Dependências da Travelex](secao_06_dependencias_travelex.md)
7. [Performance](secao_07_performance.md)
8. [Disponibilidade, resiliência e continuidade](secao_08_disponibilidade_resiliencia_continuidade.md)
9. [Auditoria e forense](secao_09_auditoria_forense.md)
10. [Governança de configuração do motor](secao_10_governanca_configuracao_motor.md)
11. [Requisitos específicos de canal](secao_11_canais.md)

## Anexos

- [A: Observabilidade](anexos/anexo_a_observabilidade.md)
- [B: Telemetria de produto](anexos/anexo_b_telemetria_produto.md)
- [C: Relatórios regulatórios](anexos/anexo_c_relatorios_regulatorios.md)
- [D: Testes e qualidade](anexos/anexo_d_testes_qualidade.md)
- [E: Gestão de mudança e release](anexos/anexo_e_gestao_mudanca_release.md)
- [F: Ambiente do cliente](anexos/anexo_f_ambiente_cliente.md)
- [G: Incidente](anexos/anexo_g_incidente.md)
- [H: Pendências a alinhar com Travelex](anexos/anexo_h_pendencias_travelex.md) (migrado, redirecionamento)
- [I: Contradições e inconsistências encontradas](anexos/anexo_i_contradicoes_drf_rnf.md) (migrado, redirecionamento)
- [J: Incertezas abertas](anexos/anexo_j_incertezas_abertas.md) (migrado, redirecionamento)
- [K: Aprofundamentos futuros](anexos/anexo_k_aprofundamentos_futuros.md) (migrado, redirecionamento)
- [L: Cumprimento regulatório](anexos/anexo_l_cumprimento_regulatorio.md)

## Leitura recomendada

Primeira passada: Seção 1 (Apresentação) para entender escopo, convenções e fora de escopo. Depois o corpo na ordem natural 2 a 10, que vai do contexto arquitetural aos controles transversais. A Seção 11 agrupa requisitos específicos por canal (Parceiro populado na versão 0.2; B2C e Comercial reservados para iteração futura) e é lida após a 10. Os anexos A a G podem ser lidos por demanda. Os anexos H, I, J, K são redirecionamentos para `registros/` e são consultados lá diretamente. L é o mapa regulatório, útil em auditoria.
