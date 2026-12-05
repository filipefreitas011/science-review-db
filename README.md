# ScienceReview — Marco 2 (OCRA)
**Disciplina:** MATA60 — Bancos de Dados (UFBA)  
**Equipe:** Equipe 01 (Filipe dos Santos Freitas, Larissa Vitória Maturino Assis, Letícia Silva Oliveira, Lucas dos Santos Lima, Lucy Cassia Cerqueira Silva)

---

## 1. Estrutura do Pacote de Entrega

* **Raiz do pacote:**
  * `main.pdf` — Relatório técnico (formato SBC Capítulo de Livro)
  * `README.md` — Este roteiro de reprodução
  * `modelo_conceitual_marco2.png` — Diagrama Conceitual (Peter Chen / BrModelo)
  * `modelo_logico_marco2.png` — Diagrama Lógico Relacional
* **`docs/resultados/`:**
  * `p0_baseline.csv` — Tempos brutos do Baseline (sem índices secundários)
  * `p1_indices_fk.csv` — Tempos brutos do Plano 1 (Índices em FKs)
  * `p2_indices_compostos.csv` — Tempos brutos do Plano 2 (Índices Compostos)
  * `p3_indices_cobertura.csv` — Tempos brutos do Plano 3 (Índices de Cobertura)
  * `resumo.csv` — Tabela consolidada (média, desvio padrão e speedup)
* **`sql/`:**
  * `DROP_schema.sql` — Remoção completa das tabelas do esquema
  * `DDL_schema.sql` — Criação das 15 tabelas normalizadas (SQL ANSI)
  * `DDL_gatilhos.sql` — Gatilhos de integridade (conflito de interesses)
  * `populate_*.sql` — 13 scripts de carga volumétrica dos dados
  * `validacao_dados.sql` — Verificação de volumetria e integridade
  * `consultas.sql` — 50 consultas (30 intermediárias + 20 avançadas)
* **`sql/otimizacao/`:**
  * `baseline/` — 20 consultas selecionadas para o estudo (`I01`–`I30`, `A01`–`A20`)
  * `plano1_criar.sql` e `plano1_remover.sql` — Índices do Plano 1 (Chaves Estrangeiras)
  * `plano2_criar.sql` e `plano2_remover.sql` — Índices do Plano 2 (Índices Compostos)
  * `plano3_criar.sql` e `plano3_remover.sql` — Índices do Plano 3 (Índices de Cobertura)
  * `medicao_criar.sql` — Criação das tabelas de apoio ao benchmark em SQL
  * `medicao_executar.sql` — Execução automatizada (21 rodadas por consulta/plano)
  * `medicao_resumo.sql` — Cálculo de tempo médio, desvio padrão e speedup
  * `medicao_remover.sql` — Limpeza das tabelas auxiliares de medição
  * `explain_a13.sql` — Análise detalhada de plano de execução (`EXPLAIN ANALYZE`)

---

## 2. Pré-requisitos
* **PostgreSQL** (versão 14 ou superior; testado no PostgreSQL 18)
* **pgAdmin 4** (interface gráfica oficial)

---

## 3. Passo a Passo para Reprodução no pgAdmin

### Etapa 1: Criação do Banco e Estrutura Física
1. No pgAdmin, crie um banco de dados vazio (ex.: `sciencereview`).
2. Abra a **Query Tool** conectada a esse banco.
3. Abra e execute **`sql/DDL_schema.sql`** para criar as 15 tabelas normalizadas.
4. Abra e execute **`sql/DDL_gatilhos.sql`** para criar as funções e *triggers* de impedimento de conflito de interesses.

### Etapa 2: Carga Volumétrica e Validação
5. Execute os scripts de população **exatamente nesta ordem** para respeitar as chaves estrangeiras:
   1. `sql/populate_instituicao.sql`
   2. `sql/populate_pessoa.sql`
   3. `sql/populate_pessoa_instituicao.sql`
   4. `sql/populate_evento.sql`
   5. `sql/populate_edicao.sql`
   6. `sql/populate_trilha.sql`
   7. `sql/populate_topico.sql`
   8. `sql/populate_pessoa_topico.sql`
   9. `sql/populate_submissao.sql` *(inclui autoria e tópicos das submissões em transação)*
   10. `sql/populate_conflito_interesse.sql`
   11. `sql/populate_atribuicao_revisao.sql`
   12. `sql/populate_imp_revisao.sql`
   13. `sql/populate_imp_decisao.sql`
6. Execute **`sql/validacao_dados.sql`** para conferir a volumetria (tabelas com 5.000 ou mais registros) e verificar que não existem inconsistências de integridade.

### Etapa 3: Execução das 50 Consultas
7. Abra **`sql/consultas.sql`** e execute as consultas intermediárias (`I01` a `I30`) e avançadas (`A01` a `A20`), todas vinculadas aos requisitos funcionais documentados no relatório.

### Etapa 4: Benchmark dos 3 Planos de Indexação
8. Execute **`sql/otimizacao/medicao_criar.sql`** para criar as tabelas auxiliares de medição (`tbl_imp_consulta_otimizacao`, `tbl_imp_plano_indice` e `tbl_imp_medicao`).
9. Em uma execução isolada na Query Tool, execute apenas o comando: `VACUUM ANALYZE;`
10. Execute **`sql/otimizacao/medicao_executar.sql`**. Este script automatizado em PL/pgSQL cria e remove os índices de cada plano sequencialmente, executa cada uma das 20 consultas 21 vezes (descartando a primeira execução de aquecimento) e grava os tempos em milissegundos no banco.
11. Execute **`sql/otimizacao/medicao_resumo.sql`** para visualizar os tempos médios, desvios padrão e o *speedup* médio comparando os Planos 1, 2 e 3 ao Baseline.
12. *(Opcional)* Para inspecionar o plano de execução (`EXPLAIN ANALYZE`) da consulta A13 sob o Plano 1, execute **`sql/otimizacao/explain_a13.sql`**.
13. *(Opcional)* Para remover as tabelas auxiliares de benchmark, execute **`sql/otimizacao/medicao_remover.sql`**. Para remover todo o esquema do banco, execute **`sql/DROP_schema.sql`**.