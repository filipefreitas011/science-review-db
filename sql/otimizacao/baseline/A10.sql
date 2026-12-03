SELECT e.ano_edicao, EXTRACT(MONTH FROM s.dt_registro) AS mes, COUNT(*) AS no_mes,
       SUM(COUNT(*)) OVER (PARTITION BY e.ano_edicao ORDER BY EXTRACT(MONTH FROM s.dt_registro)) AS acumulado
FROM tbl_submissao s
JOIN tbl_trilha t ON t.cp_id_trilha = s.ce_trilha
JOIN tbl_edicao e ON e.cp_id_edicao = t.ce_edicao
GROUP BY e.ano_edicao, EXTRACT(MONTH FROM s.dt_registro)
ORDER BY e.ano_edicao, mes;
