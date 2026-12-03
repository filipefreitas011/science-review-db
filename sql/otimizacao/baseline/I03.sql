SELECT tp.cp_id_topico, tp.nm_topico, t.nm_trilha, COUNT(st.ce_submissao) AS total_submissoes
FROM tbl_topico tp
JOIN tbl_trilha t ON t.cp_id_trilha = tp.ce_trilha
LEFT JOIN tbl_submissao_topico st ON st.ce_topico = tp.cp_id_topico
GROUP BY tp.cp_id_topico, tp.nm_topico, t.nm_trilha
ORDER BY total_submissoes DESC, tp.cp_id_topico
FETCH FIRST 50 ROWS ONLY;
