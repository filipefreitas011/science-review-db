SELECT t.nm_trilha, e.ano_edicao, r.recomendacao_final, COUNT(*) AS total
FROM tbl_imp_revisao r
JOIN tbl_atribuicao_revisao a ON a.cp_id_atribuicao = r.ce_atribuicao
JOIN tbl_submissao s ON s.cp_id_submissao = a.ce_submissao
JOIN tbl_trilha t ON t.cp_id_trilha = s.ce_trilha
JOIN tbl_edicao e ON e.cp_id_edicao = t.ce_edicao
GROUP BY t.cp_id_trilha, t.nm_trilha, e.ano_edicao, r.recomendacao_final
ORDER BY t.nm_trilha, e.ano_edicao, r.recomendacao_final;
