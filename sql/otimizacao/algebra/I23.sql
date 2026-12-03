SELECT t.nm_trilha, e.ano_edicao, x.tp_origem_atribuicao, x.total
FROM (
    SELECT s.ce_trilha, a.tp_origem_atribuicao, COUNT(*) AS total
    FROM tbl_atribuicao_revisao a
    JOIN tbl_submissao s ON s.cp_id_submissao = a.ce_submissao
    GROUP BY s.ce_trilha, a.tp_origem_atribuicao
) x
JOIN tbl_trilha t ON t.cp_id_trilha = x.ce_trilha
JOIN tbl_edicao e ON e.cp_id_edicao = t.ce_edicao
ORDER BY t.nm_trilha, e.ano_edicao, x.tp_origem_atribuicao;
