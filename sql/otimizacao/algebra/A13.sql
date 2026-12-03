SELECT d.ce_submissao AS cp_id_submissao, d.resultado_decisao,
       x.recomendacoes_rejeitar, x.recomendacoes_aceitar
FROM tbl_imp_decisao d
JOIN (
    SELECT ce_submissao, MAX(dt_decisao) AS ultima
    FROM tbl_imp_decisao
    GROUP BY ce_submissao
) ud ON ud.ce_submissao = d.ce_submissao AND ud.ultima = d.dt_decisao
JOIN (
    SELECT a.ce_submissao,
           SUM(CASE WHEN r.recomendacao_final = 'rejeitar' THEN 1 ELSE 0 END) AS recomendacoes_rejeitar,
           SUM(CASE WHEN r.recomendacao_final = 'aceitar' THEN 1 ELSE 0 END) AS recomendacoes_aceitar
    FROM tbl_atribuicao_revisao a
    JOIN tbl_imp_revisao r ON r.ce_atribuicao = a.cp_id_atribuicao
    GROUP BY a.ce_submissao
    HAVING SUM(CASE WHEN r.recomendacao_final = 'rejeitar' THEN 1 ELSE 0 END) >
           SUM(CASE WHEN r.recomendacao_final = 'aceitar' THEN 1 ELSE 0 END)
) x ON x.ce_submissao = d.ce_submissao
WHERE d.resultado_decisao = 'aceita'
ORDER BY d.ce_submissao;
