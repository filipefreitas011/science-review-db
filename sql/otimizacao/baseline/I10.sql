SELECT c.tp_origem_conflito, c.tp_motivo_conflito, COUNT(*) AS total,
       SUM(CASE WHEN c.ind_impeditivo THEN 1 ELSE 0 END) AS impeditivos
FROM tbl_conflito_interesse c
JOIN tbl_submissao s ON s.cp_id_submissao = c.ce_submissao
JOIN tbl_trilha t ON t.cp_id_trilha = s.ce_trilha
GROUP BY c.tp_origem_conflito, c.tp_motivo_conflito
ORDER BY total DESC;
