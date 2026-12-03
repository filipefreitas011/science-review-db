SELECT t.nm_trilha, e.ano_edicao, p.nm_pessoa, COUNT(*) AS carga
FROM tbl_atribuicao_revisao a
JOIN tbl_submissao s ON s.cp_id_submissao = a.ce_submissao
JOIN tbl_trilha t ON t.cp_id_trilha = s.ce_trilha
JOIN tbl_edicao e ON e.cp_id_edicao = t.ce_edicao
JOIN tbl_pessoa p ON p.cp_id_pessoa = a.ce_pessoa
WHERE a.status_aceite = 'aceito'
GROUP BY t.cp_id_trilha, t.nm_trilha, e.ano_edicao, p.cp_id_pessoa, p.nm_pessoa
HAVING COUNT(*) > 8
ORDER BY carga DESC, p.nm_pessoa;
