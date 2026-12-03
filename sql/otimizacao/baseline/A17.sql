SELECT t.nm_trilha, e.ano_edicao, COUNT(*) AS autores_revisando_propria_submissao
FROM tbl_atribuicao_revisao a
JOIN tbl_submissao s ON s.cp_id_submissao = a.ce_submissao
JOIN tbl_trilha t ON t.cp_id_trilha = s.ce_trilha
JOIN tbl_edicao e ON e.cp_id_edicao = t.ce_edicao
WHERE EXISTS (SELECT 1 FROM tbl_pessoa_submissao ps
               WHERE ps.ce_submissao = a.ce_submissao AND ps.ce_pessoa = a.ce_pessoa)
GROUP BY t.cp_id_trilha, t.nm_trilha, e.ano_edicao
ORDER BY autores_revisando_propria_submissao DESC, t.nm_trilha;
