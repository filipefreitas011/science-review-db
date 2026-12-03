SELECT a.tp_origem_atribuicao, COUNT(DISTINCT a.cp_id_atribuicao) AS atribuicoes,
       COUNT(pt.ce_topico) AS topicos_em_comum,
       ROUND(1.0 * COUNT(pt.ce_topico) / COUNT(DISTINCT a.cp_id_atribuicao), 3) AS media_topicos_em_comum
FROM tbl_atribuicao_revisao a
JOIN tbl_submissao_topico st ON st.ce_submissao = a.ce_submissao
LEFT JOIN tbl_pessoa_topico pt ON pt.ce_pessoa = a.ce_pessoa AND pt.ce_topico = st.ce_topico
GROUP BY a.tp_origem_atribuicao
ORDER BY a.tp_origem_atribuicao;
