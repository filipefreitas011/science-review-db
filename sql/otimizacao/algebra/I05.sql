SELECT t.nm_trilha, e.ano_edicao, p.nm_pessoa, x.carga
FROM (
    SELECT s.ce_trilha, a.ce_pessoa, COUNT(*) AS carga
    FROM tbl_atribuicao_revisao a
    JOIN tbl_submissao s ON s.cp_id_submissao = a.ce_submissao
    WHERE a.status_aceite = 'aceito'
    GROUP BY s.ce_trilha, a.ce_pessoa
    HAVING COUNT(*) > 8
) x
JOIN tbl_trilha t ON t.cp_id_trilha = x.ce_trilha
JOIN tbl_edicao e ON e.cp_id_edicao = t.ce_edicao
JOIN tbl_pessoa p ON p.cp_id_pessoa = x.ce_pessoa
ORDER BY x.carga DESC, p.nm_pessoa;
