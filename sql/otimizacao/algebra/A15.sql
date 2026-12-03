SELECT t.nm_trilha, e.ano_edicao, COUNT(*) AS submissoes,
       ROUND(AVG(EXTRACT(DAY FROM (d.ultima_decisao - u.ultima_revisao))), 1) AS dias_medios
FROM (
    SELECT a.ce_submissao, MAX(r.dt_revisao) AS ultima_revisao
    FROM tbl_atribuicao_revisao a
    JOIN tbl_imp_revisao r ON r.ce_atribuicao = a.cp_id_atribuicao
    GROUP BY a.ce_submissao
) u
JOIN (
    SELECT ce_submissao, MAX(dt_decisao) AS ultima_decisao
    FROM tbl_imp_decisao
    GROUP BY ce_submissao
) d ON d.ce_submissao = u.ce_submissao
JOIN tbl_submissao s ON s.cp_id_submissao = u.ce_submissao
JOIN tbl_trilha t ON t.cp_id_trilha = s.ce_trilha
JOIN tbl_edicao e ON e.cp_id_edicao = t.ce_edicao
GROUP BY t.cp_id_trilha, t.nm_trilha, e.ano_edicao
ORDER BY dias_medios DESC, t.nm_trilha;
