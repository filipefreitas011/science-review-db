SELECT p.cp_id_pessoa, p.nm_pessoa, COUNT(*) AS recusas, COUNT(DISTINCT t.cp_id_trilha) AS trilhas
FROM tbl_atribuicao_revisao a
JOIN tbl_pessoa p ON p.cp_id_pessoa = a.ce_pessoa
JOIN tbl_submissao s ON s.cp_id_submissao = a.ce_submissao
JOIN tbl_trilha t ON t.cp_id_trilha = s.ce_trilha
WHERE a.status_aceite = 'recusado'
GROUP BY p.cp_id_pessoa, p.nm_pessoa
HAVING COUNT(*) >= 2
ORDER BY recusas DESC, p.cp_id_pessoa
FETCH FIRST 50 ROWS ONLY;
