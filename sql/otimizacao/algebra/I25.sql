SELECT g.tp_origem_atribuicao, COUNT(*) AS atribuicoes,
       SUM(g.comuns) AS topicos_em_comum,
       ROUND(1.0 * SUM(g.comuns) / COUNT(*), 3) AS media_topicos_em_comum
FROM (
    SELECT a.cp_id_atribuicao, a.tp_origem_atribuicao, COUNT(pt.ce_topico) AS comuns
    FROM tbl_atribuicao_revisao a
    JOIN tbl_submissao_topico st ON st.ce_submissao = a.ce_submissao
    LEFT JOIN tbl_pessoa_topico pt ON pt.ce_pessoa = a.ce_pessoa AND pt.ce_topico = st.ce_topico
    GROUP BY a.cp_id_atribuicao, a.tp_origem_atribuicao
) g
GROUP BY g.tp_origem_atribuicao
ORDER BY g.tp_origem_atribuicao;
