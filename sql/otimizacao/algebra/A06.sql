SELECT t.nm_trilha, p.nm_pessoa, s.cp_id_submissao, a.status_aceite,
       COUNT(*) OVER () AS total_ocorrencias
FROM tbl_atribuicao_revisao a
JOIN (SELECT DISTINCT c.ce_pessoa, c.ce_submissao
        FROM tbl_conflito_interesse c
       WHERE NOT c.ind_impeditivo) k ON k.ce_pessoa = a.ce_pessoa AND k.ce_submissao = a.ce_submissao
JOIN tbl_pessoa p ON p.cp_id_pessoa = a.ce_pessoa
JOIN tbl_submissao s ON s.cp_id_submissao = a.ce_submissao
JOIN tbl_trilha t ON t.cp_id_trilha = s.ce_trilha
WHERE a.status_aceite = 'aceito'
ORDER BY t.nm_trilha, s.cp_id_submissao
FETCH FIRST 100 ROWS ONLY;
