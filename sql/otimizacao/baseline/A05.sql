SELECT p.cp_id_pessoa, p.nm_pessoa, COUNT(*) AS aceitas_sem_revisao
FROM tbl_pessoa p
JOIN tbl_atribuicao_revisao a ON a.ce_pessoa = p.cp_id_pessoa
JOIN tbl_submissao s ON s.cp_id_submissao = a.ce_submissao
WHERE a.status_aceite = 'aceito'
  AND NOT EXISTS (SELECT 1 FROM tbl_imp_revisao r WHERE r.ce_atribuicao = a.cp_id_atribuicao)
GROUP BY p.cp_id_pessoa, p.nm_pessoa
ORDER BY aceitas_sem_revisao DESC, p.cp_id_pessoa
FETCH FIRST 50 ROWS ONLY;
