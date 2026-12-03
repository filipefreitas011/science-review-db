SELECT s.cp_id_submissao, t.nm_trilha, t.nr_revisores_desejado, COUNT(a.cp_id_atribuicao) AS revisores_aceitos
FROM tbl_submissao s
JOIN tbl_trilha t ON t.cp_id_trilha = s.ce_trilha
LEFT JOIN tbl_atribuicao_revisao a ON a.ce_submissao = s.cp_id_submissao AND a.status_aceite = 'aceito'
GROUP BY s.cp_id_submissao, t.nm_trilha, t.nr_revisores_desejado
HAVING COUNT(a.cp_id_atribuicao) < t.nr_revisores_desejado
ORDER BY t.nm_trilha, s.cp_id_submissao;
