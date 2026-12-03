SELECT i.nm_instituicao, i.pais_instituicao, COUNT(DISTINCT s.cp_id_submissao) AS total_submissoes
FROM tbl_instituicao i
JOIN tbl_pessoa_instituicao vi ON vi.ce_instituicao = i.cp_id_instituicao
JOIN tbl_pessoa_submissao ps ON ps.ce_pessoa = vi.ce_pessoa
JOIN tbl_submissao s ON s.cp_id_submissao = ps.ce_submissao
 AND CAST(s.dt_registro AS DATE) BETWEEN vi.dt_inicio AND COALESCE(vi.dt_fim, DATE '9999-12-31')
GROUP BY i.cp_id_instituicao, i.nm_instituicao, i.pais_instituicao
ORDER BY total_submissoes DESC, i.cp_id_instituicao
FETCH FIRST 30 ROWS ONLY;
