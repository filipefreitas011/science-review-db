SELECT e.ano_edicao, s.idioma_submissao, COUNT(*) AS total
FROM tbl_submissao s
JOIN tbl_trilha t ON t.cp_id_trilha = s.ce_trilha
JOIN tbl_edicao e ON e.cp_id_edicao = t.ce_edicao
GROUP BY e.ano_edicao, s.idioma_submissao
ORDER BY e.ano_edicao, total DESC;
