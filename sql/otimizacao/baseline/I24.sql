SELECT pt.nivel_expertise, COUNT(*) AS revisoes,
       ROUND(AVG((r.nota_metodologia + r.nota_originalidade + r.nota_relevancia) / 3), 2) AS nota_media
FROM tbl_imp_revisao r
JOIN tbl_atribuicao_revisao a ON a.cp_id_atribuicao = r.ce_atribuicao
JOIN tbl_submissao_topico st ON st.ce_submissao = a.ce_submissao
JOIN tbl_pessoa_topico pt ON pt.ce_pessoa = a.ce_pessoa AND pt.ce_topico = st.ce_topico
GROUP BY pt.nivel_expertise
ORDER BY pt.nivel_expertise;
