SELECT pt.nivel_expertise, COUNT(*) AS revisoes,
       ROUND(AVG(x.nota), 2) AS nota_media
FROM (
    SELECT a.ce_pessoa, a.ce_submissao,
           (r.nota_metodologia + r.nota_originalidade + r.nota_relevancia) / 3 AS nota
    FROM tbl_imp_revisao r
    JOIN tbl_atribuicao_revisao a ON a.cp_id_atribuicao = r.ce_atribuicao
) x
JOIN tbl_submissao_topico st ON st.ce_submissao = x.ce_submissao
JOIN tbl_pessoa_topico pt ON pt.ce_pessoa = x.ce_pessoa AND pt.ce_topico = st.ce_topico
GROUP BY pt.nivel_expertise
ORDER BY pt.nivel_expertise;
