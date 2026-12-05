# Marco 2 (OCRA): situação

Prazo de entrega: 05/12/2026, 12h.

## Retorno do Marco 1 (nota 6,75)

| # | Ponto apontado | Tratamento | Situação |
|---|---|---|---|
| 1 | `BIGSERIAL`, `TEXT`, `DROP IF EXISTS` (Regra 6) | `GENERATED ALWAYS AS IDENTITY`, `VARCHAR(n)`, `DROP TABLE` simples | Feito |
| 2 | RF7 sem garantia no banco | `tbl_submissao.ce_autor_responsavel` e `ce_topico_principal` (NOT NULL) com FKs compostas `DEFERRABLE INITIALLY DEFERRED` para a autoria e os tópicos da submissão: ao menos um autor, exatamente um responsável (que é autor) e ao menos um tópico, garantidos pelo banco | Feito (testado no PostgreSQL 18) |
| 3 | Evento autorreferente com pai igual a si e ciclos | `tbl_evento`, `tbl_edicao`, `tbl_trilha` sem auto-relacionamento | Feito |
| 4 | Autor revisor com `ind_conflito=FALSE` | `tbl_conflito_interesse` e três gatilhos (`sql/DDL_gatilhos.sql`) que rejeitam atribuição ativa de autor ou de revisor com conflito impeditivo. A17 e A20 seguem como auditoria. Gatilho exige PL/pgSQL (exceção à Regra 6, justificada: `CREATE ASSERTION` não é suportado) | Feito (testado no PostgreSQL 18) |
| 5 | Receio de explosão de tabelas | 15 tabelas, 4 novas. RFs fora de escopo justificados | Feito |

## Escopo

15 tabelas: `tbl_instituicao`, `tbl_pessoa`, `tbl_pessoa_instituicao`, `tbl_evento`, `tbl_edicao`, `tbl_trilha`, `tbl_topico`, `tbl_submissao`, `tbl_pessoa_submissao`, `tbl_submissao_topico`, `tbl_pessoa_topico`, `tbl_atribuicao_revisao`, `tbl_conflito_interesse`, `tbl_imp_revisao`, `tbl_imp_decisao`.

RFs no escopo: RF1 a RF7, RF9, RF10, RF13, RF15 a RF20, RF25, RF26, RF31, RF32, RF37, RF39, RF42, RF44, RF45.

RFs fora: RF8, RF41, RF11, RF12, RF35, RF14, RF21 a RF24, RF27, RF40, RF28 a RF30, RF33, RF34, RF36, RF38, RF43, e RF42-xiv.

## Entregáveis

| Item | Rubrica | Arquivo | Situação |
|---|---|---|---|
| Plano de readequação e normalização | P1-Q1 | `relatorio/marco-2/main.tex` (seção 1) | Feito |
| Diagramas conceitual e lógico (brModelo, Chen) | P1-Q2 | `modelagem/modelo_*_marco2.xml`, `relatorio/marco-2/figuras/` | Feito, nomenclatura do Marco 1 |
| DDL em SQL padrão | P1-Q3 | `sql/DDL_schema.sql`, `sql/DDL_gatilhos.sql`, `sql/DROP_schema.sql` | Feito, testado no PostgreSQL 18. Sem índices secundários (são o baseline do P3) |
| População | P1-Q3 | `sql/populate_*.sql` (13; `populate_submissao.sql` carrega submissão, autoria e tópicos numa transação) | Feito (5 tabelas com mais de 5 mil linhas) |
| Validação de integridade | P1-Q3 | `sql/validacao_dados.sql` | Feito, 0 violações |
| 30 consultas intermediárias | P2-Q1 | `sql/consultas.sql` (I01 a I30) | Feito |
| 20 consultas avançadas | P2-Q2 | `sql/consultas.sql` (A01 a A20) | Feito |
| Catálogo com RF e justificativa | P2 | `docs/catalogo_consultas.md` | Feito |
| 20 consultas descritas pela complexidade | P3-Q1 | Tabela de seleção (seção 2.4 do relatório) | Feito |
| Três planos de indexação | P3-Q1 | `sql/otimizacao/plano1_criar.sql` (10 índices simples em FK), `plano2_criar.sql` (8 compostos), `plano3_criar.sql` (6 de cobertura), com `planoN_remover.sql` | Feito |
| Reescritas por álgebra relacional (20), estudo complementar | | `sql/otimizacao/algebra/` | Feito, resultados idênticos aos originais |
| Medição: baseline sem índices + 3 planos + álgebra, 20 execuções | P3-Q2 | `sql/otimizacao/medicao_criar.sql`, `medicao_executar.sql` (tudo no PostgreSQL, sem ferramenta externa), `docs/resultados/*.csv` | Feito (PostgreSQL 18.7) |
| Plano de execução (`EXPLAIN ANALYZE`) da A13, baseline e Plano 1 | P3-Q3 | `sql/otimizacao/explain_a13.sql`, seção 2.5.6 do relatório | Feito |
| Speedup médio e desvio padrão | P3-Q3 | `sql/otimizacao/medicao_resumo.sql` (SQL padrão), `docs/resultados/resumo.csv`, seção 2.7 do relatório | Feito |
| Relatório | | `relatorio/marco-2/main.tex`, `main.pdf` | Compilado no padrão SBC do Marco 1 |
| Referências | | `relatorio/marco-2/referencias_marco2.bib` | Feito |

Planos de otimização: consultas escolhidas I05, I11, I12, I17, I18, I22, I23, I24, I25, I29, A01, A02, A03, A06, A07, A11, A13, A15, A16, A19.

## Resultados da medição

Baseline: consultas originais sem índices secundários (só os índices de `PRIMARY KEY` e `UNIQUE`).

| Plano | Speedup médio | Sem A13 |
|---|---|---|
| Plano 1: índices simples em FK | 1,57 | 1,00 |
| Plano 2: índices compostos | 1,57 | 1,00 |
| Plano 3: índices de cobertura | 1,59 | 0,99 |
| Álgebra (complementar) | 3,78 | 2,57 |

Só a A13 ganha com índices (cerca de 12 a 13 vezes em qualquer plano). As demais agregam tabelas inteiras e o otimizador mantém leitura sequencial. Maiores ganhos da álgebra: A13 (26,8), A03 (19,9), A07 (5,2). Resultados da versão anterior (baseline com índices de FK) em `docs/resultados/versao_anterior/`.

## Versionamento

| Item | Situação |
|---|---|
| Branch `marco-2` e tag `marco-1` | Criadas |
| Commits `e8f93ac`, `790ad2f` | No remoto |
| Commits `01a4d42`, `3fafc7b` | Apenas locais |

## Pendências

| # | Pendência | Regra |
|---|---|---|
| 1 | ~~Desenhar os modelos conceitual e lógico no brModelo~~ Feito. Conferir a legibilidade das figuras impressas | 1, 3 |
| 2 | Publicar anexos e repositório em link sem login. Preencher Anexos B e F | 2 |
| 3 | ~~Compilar o relatório no modelo SBC~~ Feito, sem erros | 4 |
| 4 | Testar o roteiro do Anexo E no pgAdmin e incluir capturas de tela | 3, 5 |
| 5 | ~~Medição fora da stack~~ Feito: medição e resumo rodam no próprio PostgreSQL (`medicao_*.sql`), executáveis no pgAdmin | 5 |
| 6 | ~~Revisar os índices por consulta~~ Feito: índices usados conferidos por `EXPLAIN`. O critério de escolha das 20 consultas segue da medição preliminar | 3 |
| 7 | Medição refeita para o novo P3 (Ryzen 7 5700X, Linux). Refazer na máquina final, se o grupo preferir | |
| 8 | Fazer push dos commits locais | |
| 9 | Parar e remover a instância temporária do PostgreSQL (porta 5433, dados em `%TEMP%\pgtest`) | |
| 10 | Conferência final das Regras 1 a 9 | |

## Regras

| Regra | Penalidade | Situação |
|---|---|---|
| 1 brModelo, Chen | Invalida | Feito |
| 2 Links públicos | Invalida | Pendente |
| 3 Imagens legíveis | Invalida | Figuras em página inteira; conferir impressas |
| 4 Modelo SBC | −3 | Mesmo padrão SBC do relatório do Marco 1 |
| 5 Só PostgreSQL e pgAdmin | −3 | Atendida: carga, consultas, medição e resumo rodam no PostgreSQL |
| 6 SQL ISO/IEC 9075 | −3 | Termos proibidos conferidos por script. Exceção única e justificada: funções PL/pgSQL dos gatilhos, isoladas em `DDL_gatilhos.sql` |
| 7 e 8 Estrutura das consultas | −0,25 cada | Conferidas por script |
| 9 RF explícito por consulta | −0,25 cada | Feito |
