WITH carga AS (
    SELECT s.ce_trilha, a.ce_pessoa, COUNT(*) AS total
    FROM tbl_atribuicao_revisao a
    JOIN tbl_submissao s ON s.cp_id_submissao = a.ce_submissao
    WHERE a.status_aceite = 'aceito'
    GROUP BY s.ce_trilha, a.ce_pessoa
)
SELECT t.nm_trilha, p.nm_pessoa, x.total, ROUND(x.media_trilha, 2) AS media_trilha
FROM (
    SELECT c.ce_trilha, c.ce_pessoa, c.total,
           AVG(c.total) OVER (PARTITION BY c.ce_trilha) AS media_trilha
    FROM carga c
) x
JOIN tbl_trilha t ON t.cp_id_trilha = x.ce_trilha
JOIN tbl_pessoa p ON p.cp_id_pessoa = x.ce_pessoa
WHERE x.total > x.media_trilha
ORDER BY x.total DESC, x.ce_pessoa
FETCH FIRST 100 ROWS ONLY;
