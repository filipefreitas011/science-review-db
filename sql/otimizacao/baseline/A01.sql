SELECT x.nm_trilha, x.cp_id_submissao, x.nota_media, x.posicao
FROM (
    SELECT t.nm_trilha, t.cp_id_trilha, s.cp_id_submissao,
           ROUND(AVG((r.nota_metodologia + r.nota_originalidade + r.nota_relevancia) / 3), 2) AS nota_media,
           RANK() OVER (PARTITION BY t.cp_id_trilha ORDER BY AVG((r.nota_metodologia + r.nota_originalidade + r.nota_relevancia) / 3) DESC) AS posicao
    FROM tbl_imp_revisao r
    JOIN tbl_atribuicao_revisao a ON a.cp_id_atribuicao = r.ce_atribuicao
    JOIN tbl_submissao s ON s.cp_id_submissao = a.ce_submissao
    JOIN tbl_trilha t ON t.cp_id_trilha = s.ce_trilha
    GROUP BY t.cp_id_trilha, t.nm_trilha, s.cp_id_submissao
) x
WHERE x.posicao <= 3
ORDER BY x.cp_id_trilha, x.posicao, x.cp_id_submissao;
