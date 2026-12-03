SELECT s.cp_id_submissao, s.titulo_submissao,
       COUNT(DISTINCT ps.ce_pessoa) AS autores,
       COUNT(DISTINCT vi.ce_instituicao) AS instituicoes
FROM tbl_submissao s
JOIN tbl_pessoa_submissao ps ON ps.ce_submissao = s.cp_id_submissao
JOIN tbl_pessoa_instituicao vi ON vi.ce_pessoa = ps.ce_pessoa
 AND CAST(s.dt_registro AS DATE) BETWEEN vi.dt_inicio AND COALESCE(vi.dt_fim, DATE '9999-12-31')
GROUP BY s.cp_id_submissao, s.titulo_submissao
ORDER BY instituicoes DESC, s.cp_id_submissao
FETCH FIRST 50 ROWS ONLY;
