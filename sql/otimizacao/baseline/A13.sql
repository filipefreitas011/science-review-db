SELECT s.cp_id_submissao, d.resultado_decisao,
       SUM(CASE WHEN r.recomendacao_final = 'rejeitar' THEN 1 ELSE 0 END) AS recomendacoes_rejeitar,
       SUM(CASE WHEN r.recomendacao_final = 'aceitar' THEN 1 ELSE 0 END) AS recomendacoes_aceitar
FROM tbl_submissao s
JOIN tbl_imp_decisao d ON d.ce_submissao = s.cp_id_submissao
JOIN tbl_atribuicao_revisao a ON a.ce_submissao = s.cp_id_submissao
JOIN tbl_imp_revisao r ON r.ce_atribuicao = a.cp_id_atribuicao
WHERE d.resultado_decisao = 'aceita'
  AND d.dt_decisao = (SELECT MAX(d2.dt_decisao) FROM tbl_imp_decisao d2 WHERE d2.ce_submissao = s.cp_id_submissao)
GROUP BY s.cp_id_submissao, d.resultado_decisao
HAVING SUM(CASE WHEN r.recomendacao_final = 'rejeitar' THEN 1 ELSE 0 END) >
       SUM(CASE WHEN r.recomendacao_final = 'aceitar' THEN 1 ELSE 0 END)
ORDER BY s.cp_id_submissao;
