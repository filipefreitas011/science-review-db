WITH divergencia AS (
    SELECT s.cp_id_submissao, s.ce_trilha,
           MAX((r.nota_metodologia + r.nota_originalidade + r.nota_relevancia) / 3)
         - MIN((r.nota_metodologia + r.nota_originalidade + r.nota_relevancia) / 3) AS valor
    FROM tbl_submissao s
    JOIN tbl_atribuicao_revisao a ON a.ce_submissao = s.cp_id_submissao
    JOIN tbl_imp_revisao r ON r.ce_atribuicao = a.cp_id_atribuicao
    GROUP BY s.cp_id_submissao, s.ce_trilha
    HAVING COUNT(*) >= 2
)
SELECT t.nm_trilha, d.cp_id_submissao, ROUND(d.valor, 2) AS divergencia
FROM divergencia d
JOIN tbl_trilha t ON t.cp_id_trilha = d.ce_trilha
WHERE d.valor > (SELECT AVG(d2.valor) FROM divergencia d2 WHERE d2.ce_trilha = d.ce_trilha)
ORDER BY d.valor DESC, d.cp_id_submissao
FETCH FIRST 100 ROWS ONLY;
