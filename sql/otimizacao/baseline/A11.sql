SELECT r.pais_instituicao, r.nm_instituicao, r.aceitas, r.posicao
FROM (
    SELECT i.pais_instituicao, i.nm_instituicao, COUNT(DISTINCT s.cp_id_submissao) AS aceitas,
           RANK() OVER (PARTITION BY i.pais_instituicao ORDER BY COUNT(DISTINCT s.cp_id_submissao) DESC) AS posicao
    FROM tbl_instituicao i
    JOIN tbl_pessoa_instituicao vi ON vi.ce_instituicao = i.cp_id_instituicao
    JOIN tbl_pessoa_submissao ps ON ps.ce_pessoa = vi.ce_pessoa
    JOIN tbl_submissao s ON s.cp_id_submissao = ps.ce_submissao
     AND s.status_submissao = 'aceita'
     AND CAST(s.dt_registro AS DATE) BETWEEN vi.dt_inicio AND COALESCE(vi.dt_fim, DATE '9999-12-31')
    GROUP BY i.cp_id_instituicao, i.pais_instituicao, i.nm_instituicao
) r
WHERE r.posicao = 1
ORDER BY r.aceitas DESC, r.pais_instituicao
FETCH FIRST 30 ROWS ONLY;
