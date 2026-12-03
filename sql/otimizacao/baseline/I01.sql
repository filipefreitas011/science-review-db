SELECT ev.sg_evento, e.ano_edicao, t.nm_trilha, COUNT(s.cp_id_submissao) AS total_submissoes
FROM tbl_trilha t
JOIN tbl_edicao e ON e.cp_id_edicao = t.ce_edicao
JOIN tbl_evento ev ON ev.cp_id_evento = e.ce_evento
LEFT JOIN tbl_submissao s ON s.ce_trilha = t.cp_id_trilha
GROUP BY ev.sg_evento, e.ano_edicao, t.cp_id_trilha, t.nm_trilha
ORDER BY ev.sg_evento, e.ano_edicao, t.nm_trilha;
