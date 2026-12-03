SELECT t.nm_trilha, e.ano_edicao, x.recomendacao_final, x.total
FROM (
    SELECT s.ce_trilha, r.recomendacao_final, COUNT(*) AS total
    FROM tbl_imp_revisao r
    JOIN tbl_atribuicao_revisao a ON a.cp_id_atribuicao = r.ce_atribuicao
    JOIN tbl_submissao s ON s.cp_id_submissao = a.ce_submissao
    GROUP BY s.ce_trilha, r.recomendacao_final
) x
JOIN tbl_trilha t ON t.cp_id_trilha = x.ce_trilha
JOIN tbl_edicao e ON e.cp_id_edicao = t.ce_edicao
ORDER BY t.nm_trilha, e.ano_edicao, x.recomendacao_final;
