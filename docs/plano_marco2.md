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
| Diagramas conceitual e lógico (brModelo Web, Chen) | P1-Q2 | `modelagem/modelo_*_marco2.json`, `relatorio/marco-2/figuras/`, cópias em `docs/modelos/` | Feito no brModelo Web, nomenclatura do Marco 1, figuras em pé (página inteira) |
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

## Modelos

Cópias das figuras do relatório, desenhadas e exportadas no [brModelo Web](https://github.com/brmodeloweb/brmodelo-app). Os modelos estão em `modelagem/modelo_conceitual_marco2.json` e `modelagem/modelo_logico_marco2.json`, no formato em que o brModelo Web os grava.

Para abrir na versão local do brModelo Web (`pnpm run:fe`, porta 9000): no console do navegador, em `http://localhost:9000`, execute `localStorage.setItem('brmw.model.' + m._id, JSON.stringify(m))`, com `m` igual ao conteúdo do arquivo JSON, e recarregue a página. A versão hospedada (app.brmodeloweb.com) não importa arquivo; nela os modelos precisam ser recriados a partir das figuras.

### Modelo conceitual (Peter Chen)

![Modelo conceitual](modelos/modelo_conceitual_marco2.png)

### Modelo lógico

![Modelo lógico](modelos/modelo_logico_marco2.png)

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
| Commits até `21cb2a5` | No remoto (`origin/marco-2`) |
| Commits `2944880`, `c8bc053`, `b211906` e o da revisão dos modelos | Apenas locais |

## Pendências

| # | Pendência | Regra |
|---|---|---|
| 1 | ~~Desenhar os modelos conceitual e lógico no brModelo~~ Feito no brModelo Web, na vertical (figuras em pé, sem girar a página; ver [Modelos](#modelos)). Conferir a legibilidade impressa | 1, 3 |
| 2 | ~~Preencher Anexos B e F~~ Feito: links públicos do repositório (`README.md` na raiz indica cada material). Falta o push para os links mostrarem a versão atual | 2 |
| 3 | ~~Compilar o relatório no modelo SBC~~ Feito, sem erros | 4 |
| 4 | Testar o roteiro do Anexo E no pgAdmin e incluir capturas de tela | 3, 5 |
| 5 | ~~Medição fora da stack~~ Feito: medição e resumo rodam no próprio PostgreSQL (`medicao_*.sql`), executáveis no pgAdmin | 5 |
| 6 | ~~Revisar os índices por consulta~~ Feito: índices usados conferidos por `EXPLAIN`. O critério de escolha das 20 consultas segue da medição preliminar | 3 |
| 7 | Medição refeita para o novo P3 (Ryzen 7 5700X, Linux). Refazer na máquina final, se o grupo preferir | |
| 8 | Fazer push dos commits locais | |
| 9 | ~~Parar e remover a instância temporária do PostgreSQL~~ Feito: o contêiner de teste foi removido | |
| 10 | Conferência final das Regras 1 a 9 | |
| 11 | ~~`GENERATED ALWAYS AS IDENTITY`~~ Feito: carga passa sem informar ids | 6 |
| 12 | ~~Bloquear revisor com conflito de interesse~~ Feito: três gatilhos em `sql/DDL_gatilhos.sql`, testados | |
| 13 | ~~Mostrar plano de execução (`EXPLAIN ANALYZE`) no relatório~~ Feito: A13, baseline e Plano 1 (seção 2.5.6) | |

## Regras

| Regra | Penalidade | Situação |
|---|---|---|
| 1 brModelo, Chen | Invalida | Feito no brModelo Web (notação de Chen) |
| 2 Links públicos | Invalida | Links nos Anexos B e F; depende do push |
| 3 Imagens legíveis | Invalida | Figuras em pé, página inteira, PNG em alta resolução (também em `docs/modelos/`); conferir impressas |
| 4 Modelo SBC | −3 | Mesmo padrão SBC do relatório do Marco 1 |
| 5 Só PostgreSQL e pgAdmin | −3 | Atendida: carga, consultas, medição e resumo rodam no PostgreSQL |
| 6 SQL ISO/IEC 9075 | −3 | Termos proibidos conferidos por script. Exceção única e justificada: funções PL/pgSQL dos gatilhos, isoladas em `DDL_gatilhos.sql` |
| 7 e 8 Estrutura das consultas | −0,25 cada | Conferidas por script |
| 9 RF explícito por consulta | −0,25 cada | Feito |
