SELECT p.cp_id_pessoa, p.nm_pessoa, p.pais_pessoa, COUNT(ps.ce_submissao) AS total_submissoes
FROM tbl_pessoa p
JOIN tbl_pessoa_submissao ps ON ps.ce_pessoa = p.cp_id_pessoa
JOIN tbl_submissao s ON s.cp_id_submissao = ps.ce_submissao
GROUP BY p.cp_id_pessoa, p.nm_pessoa, p.pais_pessoa
HAVING COUNT(ps.ce_submissao) >= 3
ORDER BY total_submissoes DESC, p.cp_id_pessoa
FETCH FIRST 50 ROWS ONLY;
