-- Plano de execução da A13 no baseline e no Plano 1 (seção de índices do relatório).
-- Executar no banco populado, depois de VACUUM ANALYZE.
-- O bloco cria os índices do Plano 1 só para o segundo EXPLAIN e os remove
-- ao final com ROLLBACK, deixando o banco como estava.

-- 1. Baseline: sem índices secundários.
EXPLAIN (ANALYZE, BUFFERS)
SELECT s.cp_id_submissao, d.resultado_decisao,
       SUM(CASE WHEN r.recomendacao_final = 'rejeitar' THEN 1 ELSE 0 END) AS recomendacoes_rejeitar,
       SUM(CASE WHEN r.recomendacao_final = 'aceitar' THEN 1 ELSE 0 END) AS recomendacoes_aceitar
FROM tbl_submissao s
JOIN tbl_imp_decisao d ON d.ce_submissao = s.cp_id_submissao
JOIN tbl_atribuicao_revisao a ON a.ce_submissao = s.cp_id_submissao
JOIN tbl_imp_revisao r ON r.ce_atribuicao = a.cp_id_atribuicao
WHERE d.resultado_decisao = 'aceita'
  AND d.dt_decisao = (SELECT MAX(d2.dt_decisao) FROM tbl_imp_decisao d2 WHERE d2.ce_submissao = s.cp_id_submissao)
GROUP BY s.cp_id_submissao, d.resultado_decisao
HAVING SUM(CASE WHEN r.recomendacao_final = 'rejeitar' THEN 1 ELSE 0 END) >
       SUM(CASE WHEN r.recomendacao_final = 'aceitar' THEN 1 ELSE 0 END)
ORDER BY s.cp_id_submissao;

-- 2. Plano 1: índice simples em tbl_atribuicao_revisao.ce_submissao.
START TRANSACTION;
CREATE INDEX idx_atribuicao_submissao ON tbl_atribuicao_revisao (ce_submissao);
ANALYZE tbl_atribuicao_revisao;
EXPLAIN (ANALYZE, BUFFERS)
SELECT s.cp_id_submissao, d.resultado_decisao,
       SUM(CASE WHEN r.recomendacao_final = 'rejeitar' THEN 1 ELSE 0 END) AS recomendacoes_rejeitar,
       SUM(CASE WHEN r.recomendacao_final = 'aceitar' THEN 1 ELSE 0 END) AS recomendacoes_aceitar
FROM tbl_submissao s
JOIN tbl_imp_decisao d ON d.ce_submissao = s.cp_id_submissao
JOIN tbl_atribuicao_revisao a ON a.ce_submissao = s.cp_id_submissao
JOIN tbl_imp_revisao r ON r.ce_atribuicao = a.cp_id_atribuicao
WHERE d.resultado_decisao = 'aceita'
  AND d.dt_decisao = (SELECT MAX(d2.dt_decisao) FROM tbl_imp_decisao d2 WHERE d2.ce_submissao = s.cp_id_submissao)
GROUP BY s.cp_id_submissao, d.resultado_decisao
HAVING SUM(CASE WHEN r.recomendacao_final = 'rejeitar' THEN 1 ELSE 0 END) >
       SUM(CASE WHEN r.recomendacao_final = 'aceitar' THEN 1 ELSE 0 END)
ORDER BY s.cp_id_submissao;
ROLLBACK;
