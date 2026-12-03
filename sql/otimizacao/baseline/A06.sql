SELECT t.nm_trilha, p.nm_pessoa, s.cp_id_submissao, a.status_aceite,
       COUNT(*) OVER () AS total_ocorrencias
FROM tbl_atribuicao_revisao a
JOIN tbl_pessoa p ON p.cp_id_pessoa = a.ce_pessoa
JOIN tbl_submissao s ON s.cp_id_submissao = a.ce_submissao
JOIN tbl_trilha t ON t.cp_id_trilha = s.ce_trilha
WHERE a.status_aceite = 'aceito'
  AND EXISTS (SELECT 1 FROM tbl_conflito_interesse c
               WHERE c.ce_pessoa = a.ce_pessoa AND c.ce_submissao = a.ce_submissao AND NOT c.ind_impeditivo)
ORDER BY t.nm_trilha, s.cp_id_submissao
FETCH FIRST 100 ROWS ONLY;
