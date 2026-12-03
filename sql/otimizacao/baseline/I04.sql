SELECT p.cp_id_pessoa, p.nm_pessoa, COUNT(a.cp_id_atribuicao) AS total_aceitas
FROM tbl_pessoa p
JOIN tbl_atribuicao_revisao a ON a.ce_pessoa = p.cp_id_pessoa
JOIN tbl_submissao s ON s.cp_id_submissao = a.ce_submissao
WHERE a.status_aceite = 'aceito'
GROUP BY p.cp_id_pessoa, p.nm_pessoa
ORDER BY total_aceitas DESC, p.cp_id_pessoa
FETCH FIRST 50 ROWS ONLY;
