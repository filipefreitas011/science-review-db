SELECT p.cp_id_pessoa, p.nm_pessoa, COUNT(*) AS submissoes,
       SUM(CASE WHEN s.status_submissao = 'aceita' THEN 1 ELSE 0 END) AS aceitas
FROM tbl_pessoa p
JOIN tbl_pessoa_submissao ps ON ps.ce_pessoa = p.cp_id_pessoa
JOIN tbl_submissao s ON s.cp_id_submissao = ps.ce_submissao
WHERE p.cp_id_pessoa IN (SELECT ps2.ce_pessoa FROM tbl_pessoa_submissao ps2
                          GROUP BY ps2.ce_pessoa HAVING COUNT(*) >= 3)
GROUP BY p.cp_id_pessoa, p.nm_pessoa
ORDER BY aceitas DESC, submissoes DESC, p.cp_id_pessoa
FETCH FIRST 50 ROWS ONLY;
