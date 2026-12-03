SELECT p.nm_pessoa AS coordenador, d.resultado_decisao, COUNT(*) AS total
FROM tbl_imp_decisao d
JOIN tbl_pessoa p ON p.cp_id_pessoa = d.ce_responsavel
JOIN tbl_submissao s ON s.cp_id_submissao = d.ce_submissao
JOIN tbl_trilha t ON t.cp_id_trilha = s.ce_trilha
GROUP BY p.cp_id_pessoa, p.nm_pessoa, d.resultado_decisao
ORDER BY total DESC, p.cp_id_pessoa, d.resultado_decisao
FETCH FIRST 50 ROWS ONLY;
