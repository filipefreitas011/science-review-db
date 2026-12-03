WITH carga AS (
    SELECT t.cp_id_trilha, t.nm_trilha, p.cp_id_pessoa, p.nm_pessoa, COUNT(*) AS total
    FROM tbl_atribuicao_revisao a
    JOIN tbl_submissao s ON s.cp_id_submissao = a.ce_submissao
    JOIN tbl_trilha t ON t.cp_id_trilha = s.ce_trilha
    JOIN tbl_pessoa p ON p.cp_id_pessoa = a.ce_pessoa
    WHERE a.status_aceite = 'aceito'
    GROUP BY t.cp_id_trilha, t.nm_trilha, p.cp_id_pessoa, p.nm_pessoa
)
SELECT c.nm_trilha, c.nm_pessoa, c.total, ROUND(m.media_trilha, 2) AS media_trilha
FROM carga c
JOIN (SELECT k.cp_id_trilha, AVG(k.total) AS media_trilha FROM carga k GROUP BY k.cp_id_trilha) m
  ON m.cp_id_trilha = c.cp_id_trilha
WHERE c.total > m.media_trilha
ORDER BY c.total DESC, c.cp_id_pessoa
FETCH FIRST 100 ROWS ONLY;
