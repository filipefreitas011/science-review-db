SELECT t.nm_trilha, e.ano_edicao, COUNT(*) AS conflitos_vigentes
FROM tbl_conflito_interesse c
JOIN tbl_submissao s ON s.cp_id_submissao = c.ce_submissao
JOIN tbl_trilha t ON t.cp_id_trilha = s.ce_trilha
JOIN tbl_edicao e ON e.cp_id_edicao = t.ce_edicao
WHERE c.ind_impeditivo AND (c.dt_fim IS NULL OR c.dt_fim >= CURRENT_DATE)
GROUP BY t.cp_id_trilha, t.nm_trilha, e.ano_edicao
ORDER BY conflitos_vigentes DESC, t.nm_trilha;
