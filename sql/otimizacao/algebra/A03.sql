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
SELECT t.nm_trilha, x.cp_id_submissao, ROUND(x.valor, 2) AS divergencia
FROM (
    SELECT d.cp_id_submissao, d.ce_trilha, d.valor,
           AVG(d.valor) OVER (PARTITION BY d.ce_trilha) AS media_trilha
    FROM divergencia d
) x
JOIN tbl_trilha t ON t.cp_id_trilha = x.ce_trilha
WHERE x.valor > x.media_trilha
ORDER BY x.valor DESC, x.cp_id_submissao
FETCH FIRST 100 ROWS ONLY;
