SELECT s.cp_id_submissao, s.titulo_submissao, COUNT(r.cp_id_revisao) AS revisoes,
       ROUND(MAX((r.nota_metodologia + r.nota_originalidade + r.nota_relevancia) / 3)
           - MIN((r.nota_metodologia + r.nota_originalidade + r.nota_relevancia) / 3), 2) AS divergencia
FROM tbl_submissao s
JOIN tbl_atribuicao_revisao a ON a.ce_submissao = s.cp_id_submissao
JOIN tbl_imp_revisao r ON r.ce_atribuicao = a.cp_id_atribuicao
GROUP BY s.cp_id_submissao, s.titulo_submissao
HAVING COUNT(r.cp_id_revisao) >= 2
ORDER BY divergencia DESC, s.cp_id_submissao
FETCH FIRST 50 ROWS ONLY;
