SELECT t.nm_trilha, tp.nm_topico, COUNT(st.ce_submissao) AS submissoes
FROM tbl_topico tp
JOIN tbl_trilha t ON t.cp_id_trilha = tp.ce_trilha
LEFT JOIN tbl_submissao_topico st ON st.ce_topico = tp.cp_id_topico
WHERE NOT EXISTS (SELECT 1 FROM tbl_pessoa_topico pt
                   WHERE pt.ce_topico = tp.cp_id_topico AND pt.nivel_expertise = 5)
GROUP BY t.cp_id_trilha, t.nm_trilha, tp.cp_id_topico, tp.nm_topico
ORDER BY submissoes DESC, t.nm_trilha, tp.nm_topico;
