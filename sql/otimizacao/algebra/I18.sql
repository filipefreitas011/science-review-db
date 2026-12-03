SELECT s.cp_id_submissao, s.titulo_submissao, x.autores, x.instituicoes
FROM (
    SELECT ps.ce_submissao,
           COUNT(DISTINCT ps.ce_pessoa) AS autores,
           COUNT(DISTINCT vi.ce_instituicao) AS instituicoes
    FROM tbl_pessoa_submissao ps
    JOIN (SELECT cp_id_submissao, CAST(dt_registro AS DATE) AS dt FROM tbl_submissao) d
      ON d.cp_id_submissao = ps.ce_submissao
    JOIN tbl_pessoa_instituicao vi ON vi.ce_pessoa = ps.ce_pessoa
     AND d.dt BETWEEN vi.dt_inicio AND COALESCE(vi.dt_fim, DATE '9999-12-31')
    GROUP BY ps.ce_submissao
) x
JOIN tbl_submissao s ON s.cp_id_submissao = x.ce_submissao
ORDER BY x.instituicoes DESC, s.cp_id_submissao
FETCH FIRST 50 ROWS ONLY;
