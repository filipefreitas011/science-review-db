SELECT t.cp_id_trilha, t.nm_trilha, e.ano_edicao,
       COUNT(s.cp_id_submissao) AS registradas,
       SUM(CASE WHEN CAST(s.dt_registro AS DATE) BETWEEN t.dt_inicio_submissao AND t.dt_fim_submissao THEN 1 ELSE 0 END) AS dentro_do_prazo
FROM tbl_trilha t
JOIN tbl_edicao e ON e.cp_id_edicao = t.ce_edicao
JOIN tbl_submissao s ON s.ce_trilha = t.cp_id_trilha
GROUP BY t.cp_id_trilha, t.nm_trilha, e.ano_edicao
ORDER BY e.ano_edicao, t.nm_trilha;
