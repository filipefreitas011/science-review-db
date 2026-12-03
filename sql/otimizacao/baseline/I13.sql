SELECT ev.sg_evento, t.nm_trilha, e.ano_edicao, COUNT(*) AS decididas,
       SUM(CASE WHEN s.status_submissao = 'aceita' THEN 1 ELSE 0 END) AS aceitas,
       ROUND(100.0 * SUM(CASE WHEN s.status_submissao = 'aceita' THEN 1 ELSE 0 END) / COUNT(*), 2) AS taxa_aceitacao
FROM tbl_submissao s
JOIN tbl_trilha t ON t.cp_id_trilha = s.ce_trilha
JOIN tbl_edicao e ON e.cp_id_edicao = t.ce_edicao
JOIN tbl_evento ev ON ev.cp_id_evento = e.ce_evento
WHERE s.status_submissao IN ('aceita', 'rejeitada')
GROUP BY ev.sg_evento, t.cp_id_trilha, t.nm_trilha, e.ano_edicao
ORDER BY taxa_aceitacao DESC, ev.sg_evento, t.nm_trilha;
