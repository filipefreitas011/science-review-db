SELECT d.ce_submissao, d.dt_decisao, d.resultado_decisao,
       LAG(d.resultado_decisao) OVER (PARTITION BY d.ce_submissao ORDER BY d.dt_decisao) AS decisao_anterior,
       p.nm_pessoa AS responsavel
FROM tbl_imp_decisao d
JOIN tbl_pessoa p ON p.cp_id_pessoa = d.ce_responsavel
JOIN tbl_submissao s ON s.cp_id_submissao = d.ce_submissao
WHERE d.ce_submissao IN (SELECT d2.ce_submissao FROM tbl_imp_decisao d2
                          GROUP BY d2.ce_submissao HAVING COUNT(*) > 1)
ORDER BY d.ce_submissao, d.dt_decisao
FETCH FIRST 100 ROWS ONLY;
