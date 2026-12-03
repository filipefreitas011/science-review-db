WITH media_revisor AS (
    SELECT s.ce_trilha, a.ce_pessoa, COUNT(*) AS revisoes,
           AVG((r.nota_metodologia + r.nota_originalidade + r.nota_relevancia) / 3) AS nota_media
    FROM tbl_imp_revisao r
    JOIN tbl_atribuicao_revisao a ON a.cp_id_atribuicao = r.ce_atribuicao
    JOIN tbl_submissao s ON s.cp_id_submissao = a.ce_submissao
    GROUP BY s.ce_trilha, a.ce_pessoa
    HAVING COUNT(*) >= 2
)
SELECT t.nm_trilha, p.nm_pessoa, x.revisoes, ROUND(x.nota_media, 2) AS nota_media, ROUND(x.media_trilha, 2) AS media_trilha
FROM (
    SELECT m.ce_trilha, m.ce_pessoa, m.revisoes, m.nota_media,
           AVG(m.nota_media) OVER (PARTITION BY m.ce_trilha) AS media_trilha
    FROM media_revisor m
) x
JOIN tbl_trilha t ON t.cp_id_trilha = x.ce_trilha
JOIN tbl_pessoa p ON p.cp_id_pessoa = x.ce_pessoa
WHERE x.nota_media < x.media_trilha - 1
ORDER BY x.media_trilha - x.nota_media DESC, x.ce_pessoa
FETCH FIRST 100 ROWS ONLY;
