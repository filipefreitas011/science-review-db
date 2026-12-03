SELECT t.nm_trilha, y.cp_id_submissao, ROUND(y.nota, 2) AS nota_media, y.posicao
FROM (
    SELECT s.ce_trilha, s.cp_id_submissao, x.nota,
           RANK() OVER (PARTITION BY s.ce_trilha ORDER BY x.nota DESC) AS posicao
    FROM (
        SELECT a.ce_submissao,
               AVG((r.nota_metodologia + r.nota_originalidade + r.nota_relevancia) / 3) AS nota
        FROM tbl_imp_revisao r
        JOIN tbl_atribuicao_revisao a ON a.cp_id_atribuicao = r.ce_atribuicao
        GROUP BY a.ce_submissao
    ) x
    JOIN tbl_submissao s ON s.cp_id_submissao = x.ce_submissao
) y
JOIN tbl_trilha t ON t.cp_id_trilha = y.ce_trilha
WHERE y.posicao <= 3
ORDER BY y.ce_trilha, y.posicao, y.cp_id_submissao;
