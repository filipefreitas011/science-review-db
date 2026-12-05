# ScienceReview: banco de dados (MATA60)

Banco de dados para gestão de submissões e revisões de eventos científicos, em PostgreSQL e SQL padrão (ISO/IEC 9075). Os arquivos do Marco 2 estão na branch `marco-2`, e a tag `marco-1` marca a entrega anterior.

## Onde está cada coisa

| Pasta ou arquivo | Conteúdo |
|---|---|
| `relatorio/marco-2/main.pdf` | Relatório do Marco 2 (modelo SBC), com `main.tex`, `referencias_marco2.bib` e `figuras/` |
| `relatorio/` (raiz) | Relatório do Marco 1 |
| `modelagem/modelo_conceitual_marco2.json`, `modelo_logico_marco2.json` | Modelos conceitual (Peter Chen) e lógico, no formato do brModelo Web |
| `docs/modelos/` | Imagens dos dois modelos em alta resolução |
| `sql/DDL_schema.sql` | Criação das 15 tabelas, sem índices secundários |
| `sql/DDL_gatilhos.sql` | Gatilhos de conflito de interesse (executar depois do DDL) |
| `sql/populate_*.sql` | População das tabelas (a ordem está no Anexo E do relatório) |
| `sql/validacao_dados.sql` | Conferência de integridade depois da carga (todas as contagens devem dar zero) |
| `sql/consultas.sql` | 30 consultas intermediárias (I01 a I30) e 20 avançadas (A01 a A20) |
| `sql/DROP_schema.sql` | Remoção do esquema |
| `sql/otimizacao/planoN_criar.sql`, `planoN_remover.sql` | Os três planos de indexação |
| `sql/otimizacao/baseline/`, `algebra/` | Consultas originais e reescritas por álgebra relacional, uma por arquivo |
| `sql/otimizacao/medicao_*.sql` | Medição (20 execuções por consulta) e resumo com speedup e desvio padrão |
| `sql/otimizacao/explain_a13.sql` | Plano de execução (`EXPLAIN ANALYZE`) da A13 |
| `docs/resultados/` | Tempos medidos (CSV) e `resumo.csv` |
| `docs/catalogo_consultas.md` | Catálogo das consultas, com o requisito atendido por cada uma |
| `docs/plano_marco2.md` | Situação do Marco 2 e pendências |

## Como reproduzir

No pgAdmin, crie um banco e execute, nesta ordem: `sql/DDL_schema.sql`, `sql/DDL_gatilhos.sql`, os `sql/populate_*.sql` (ordem no Anexo E do relatório) e `sql/validacao_dados.sql`. O roteiro completo, com a medição, está no Anexo E de `relatorio/marco-2/main.pdf`.
