SELECT i.nm_instituicao, i.pais_instituicao, x.total_submissoes
FROM (
    SELECT vi.ce_instituicao, COUNT(DISTINCT s.cp_id_submissao) AS total_submissoes
    FROM tbl_pessoa_instituicao vi
    JOIN tbl_pessoa_submissao ps ON ps.ce_pessoa = vi.ce_pessoa
    JOIN tbl_submissao s ON s.cp_id_submissao = ps.ce_submissao
     AND CAST(s.dt_registro AS DATE) BETWEEN vi.dt_inicio AND COALESCE(vi.dt_fim, DATE '9999-12-31')
    GROUP BY vi.ce_instituicao
) x
JOIN tbl_instituicao i ON i.cp_id_instituicao = x.ce_instituicao
ORDER BY x.total_submissoes DESC, i.cp_id_instituicao
FETCH FIRST 30 ROWS ONLY;
