SELECT t.nm_trilha, tp.nm_topico, COUNT(pt.ce_pessoa) AS especialistas
FROM tbl_topico tp
JOIN tbl_trilha t ON t.cp_id_trilha = tp.ce_trilha
LEFT JOIN tbl_pessoa_topico pt ON pt.ce_topico = tp.cp_id_topico AND pt.nivel_expertise >= 4
GROUP BY t.cp_id_trilha, t.nm_trilha, tp.cp_id_topico, tp.nm_topico
ORDER BY especialistas, t.nm_trilha, tp.nm_topico
FETCH FIRST 50 ROWS ONLY;
