WITH media_revisor AS (
    SELECT t.cp_id_trilha, t.nm_trilha, p.cp_id_pessoa, p.nm_pessoa, COUNT(*) AS revisoes,
           AVG((r.nota_metodologia + r.nota_originalidade + r.nota_relevancia) / 3) AS nota_media
    FROM tbl_imp_revisao r
    JOIN tbl_atribuicao_revisao a ON a.cp_id_atribuicao = r.ce_atribuicao
    JOIN tbl_submissao s ON s.cp_id_submissao = a.ce_submissao
    JOIN tbl_trilha t ON t.cp_id_trilha = s.ce_trilha
    JOIN tbl_pessoa p ON p.cp_id_pessoa = a.ce_pessoa
    GROUP BY t.cp_id_trilha, t.nm_trilha, p.cp_id_pessoa, p.nm_pessoa
    HAVING COUNT(*) >= 2
)
SELECT x.nm_trilha, x.nm_pessoa, x.revisoes, ROUND(x.nota_media, 2) AS nota_media, ROUND(x.media_trilha, 2) AS media_trilha
FROM (
    SELECT m.*, AVG(m.nota_media) OVER (PARTITION BY m.cp_id_trilha) AS media_trilha
    FROM media_revisor m
) x
WHERE x.nota_media < x.media_trilha - 1
ORDER BY x.media_trilha - x.nota_media DESC, x.cp_id_pessoa
FETCH FIRST 100 ROWS ONLY;
