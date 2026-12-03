SELECT p.cp_id_pessoa, p.nm_pessoa, x.vinculos, x.instituicoes
FROM (
    SELECT vi.ce_pessoa, COUNT(*) AS vinculos, COUNT(DISTINCT vi.ce_instituicao) AS instituicoes
    FROM tbl_pessoa_instituicao vi
    GROUP BY vi.ce_pessoa
    HAVING COUNT(DISTINCT vi.ce_instituicao) >= 3
) x
JOIN tbl_pessoa p ON p.cp_id_pessoa = x.ce_pessoa
ORDER BY x.vinculos DESC, p.cp_id_pessoa
FETCH FIRST 50 ROWS ONLY;
