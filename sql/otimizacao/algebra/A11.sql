SELECT r.pais_instituicao, r.nm_instituicao, r.aceitas, r.posicao
FROM (
    SELECT i.pais_instituicao, i.nm_instituicao, x.aceitas,
           RANK() OVER (PARTITION BY i.pais_instituicao ORDER BY x.aceitas DESC) AS posicao
    FROM (
        SELECT vi.ce_instituicao, COUNT(DISTINCT sa.cp_id_submissao) AS aceitas
        FROM tbl_pessoa_instituicao vi
        JOIN tbl_pessoa_submissao ps ON ps.ce_pessoa = vi.ce_pessoa
        JOIN (SELECT cp_id_submissao, CAST(dt_registro AS DATE) AS dt
                FROM tbl_submissao
               WHERE status_submissao = 'aceita') sa ON sa.cp_id_submissao = ps.ce_submissao
         AND sa.dt BETWEEN vi.dt_inicio AND COALESCE(vi.dt_fim, DATE '9999-12-31')
        GROUP BY vi.ce_instituicao
    ) x
    JOIN tbl_instituicao i ON i.cp_id_instituicao = x.ce_instituicao
) r
WHERE r.posicao = 1
ORDER BY r.aceitas DESC, r.pais_instituicao
FETCH FIRST 30 ROWS ONLY;
