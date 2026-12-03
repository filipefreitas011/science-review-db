SELECT t.nm_trilha, e.ano_edicao, COUNT(*) AS submissoes,
       ROUND(AVG(EXTRACT(DAY FROM (u.dt_decisao - u.ultima_revisao))), 1) AS dias_medios
FROM (
    SELECT s.cp_id_submissao, s.ce_trilha, MAX(r.dt_revisao) AS ultima_revisao,
           (SELECT MAX(d.dt_decisao) FROM tbl_imp_decisao d WHERE d.ce_submissao = s.cp_id_submissao) AS dt_decisao
    FROM tbl_submissao s
    JOIN tbl_atribuicao_revisao a ON a.ce_submissao = s.cp_id_submissao
    JOIN tbl_imp_revisao r ON r.ce_atribuicao = a.cp_id_atribuicao
    GROUP BY s.cp_id_submissao, s.ce_trilha
) u
JOIN tbl_trilha t ON t.cp_id_trilha = u.ce_trilha
JOIN tbl_edicao e ON e.cp_id_edicao = t.ce_edicao
WHERE u.dt_decisao IS NOT NULL
GROUP BY t.cp_id_trilha, t.nm_trilha, e.ano_edicao
ORDER BY dias_medios DESC, t.nm_trilha;
