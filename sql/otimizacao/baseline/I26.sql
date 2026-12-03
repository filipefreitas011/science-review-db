SELECT p.cp_id_pessoa, p.nm_pessoa, COUNT(DISTINCT t.cp_id_trilha) AS trilhas, COUNT(s.cp_id_submissao) AS submissoes
FROM tbl_pessoa p
JOIN tbl_trilha t ON t.ce_coordenador = p.cp_id_pessoa
JOIN tbl_edicao e ON e.cp_id_edicao = t.ce_edicao
LEFT JOIN tbl_submissao s ON s.ce_trilha = t.cp_id_trilha
GROUP BY p.cp_id_pessoa, p.nm_pessoa
ORDER BY submissoes DESC, p.cp_id_pessoa
FETCH FIRST 30 ROWS ONLY;
