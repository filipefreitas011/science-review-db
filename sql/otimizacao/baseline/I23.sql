SELECT t.nm_trilha, e.ano_edicao, a.tp_origem_atribuicao, COUNT(*) AS total
FROM tbl_atribuicao_revisao a
JOIN tbl_submissao s ON s.cp_id_submissao = a.ce_submissao
JOIN tbl_trilha t ON t.cp_id_trilha = s.ce_trilha
JOIN tbl_edicao e ON e.cp_id_edicao = t.ce_edicao
GROUP BY t.cp_id_trilha, t.nm_trilha, e.ano_edicao, a.tp_origem_atribuicao
ORDER BY t.nm_trilha, e.ano_edicao, a.tp_origem_atribuicao;
