SELECT t.nm_trilha, e.ano_edicao, COUNT(*) AS revisoes_pendentes
FROM tbl_atribuicao_revisao a
JOIN tbl_submissao s ON s.cp_id_submissao = a.ce_submissao
JOIN tbl_trilha t ON t.cp_id_trilha = s.ce_trilha
JOIN tbl_edicao e ON e.cp_id_edicao = t.ce_edicao
LEFT JOIN tbl_imp_revisao r ON r.ce_atribuicao = a.cp_id_atribuicao
WHERE a.status_aceite = 'aceito' AND r.cp_id_revisao IS NULL
GROUP BY t.cp_id_trilha, t.nm_trilha, e.ano_edicao
ORDER BY revisoes_pendentes DESC, t.nm_trilha;
