SELECT tp.nm_topico, COUNT(*) AS decididas,
       ROUND(100.0 * SUM(CASE WHEN s.status_submissao = 'aceita' THEN 1 ELSE 0 END) / COUNT(*), 2) AS taxa_aceitacao
FROM tbl_topico tp
JOIN tbl_submissao_topico st ON st.ce_topico = tp.cp_id_topico
JOIN tbl_submissao s ON s.cp_id_submissao = st.ce_submissao
WHERE s.status_submissao IN ('aceita', 'rejeitada')
GROUP BY tp.nm_topico
ORDER BY taxa_aceitacao DESC, tp.nm_topico;
