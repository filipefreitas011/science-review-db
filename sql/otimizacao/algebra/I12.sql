SELECT s.cp_id_submissao, s.titulo_submissao, x.revisoes,
       ROUND(x.maxima - x.minima, 2) AS divergencia
FROM (
    SELECT a.ce_submissao, COUNT(r.cp_id_revisao) AS revisoes,
           MAX((r.nota_metodologia + r.nota_originalidade + r.nota_relevancia) / 3) AS maxima,
           MIN((r.nota_metodologia + r.nota_originalidade + r.nota_relevancia) / 3) AS minima
    FROM tbl_atribuicao_revisao a
    JOIN tbl_imp_revisao r ON r.ce_atribuicao = a.cp_id_atribuicao
    GROUP BY a.ce_submissao
    HAVING COUNT(r.cp_id_revisao) >= 2
) x
JOIN tbl_submissao s ON s.cp_id_submissao = x.ce_submissao
ORDER BY divergencia DESC, s.cp_id_submissao
FETCH FIRST 50 ROWS ONLY;
