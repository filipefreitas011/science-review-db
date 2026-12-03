SELECT p.cp_id_pessoa, p.nm_pessoa, COUNT(vi.cp_id_vinculo) AS vinculos, COUNT(DISTINCT i.cp_id_instituicao) AS instituicoes
FROM tbl_pessoa p
JOIN tbl_pessoa_instituicao vi ON vi.ce_pessoa = p.cp_id_pessoa
JOIN tbl_instituicao i ON i.cp_id_instituicao = vi.ce_instituicao
GROUP BY p.cp_id_pessoa, p.nm_pessoa
HAVING COUNT(DISTINCT i.cp_id_instituicao) >= 3
ORDER BY vinculos DESC, p.cp_id_pessoa
FETCH FIRST 50 ROWS ONLY;
