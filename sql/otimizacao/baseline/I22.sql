SELECT a.tp_origem_atribuicao, a.status_aceite, COUNT(*) AS total,
       ROUND(AVG(EXTRACT(DAY FROM (a.dt_resposta - a.dt_atribuicao)) * 24
               + EXTRACT(HOUR FROM (a.dt_resposta - a.dt_atribuicao))), 1) AS horas_medias_resposta
FROM tbl_atribuicao_revisao a
JOIN tbl_submissao s ON s.cp_id_submissao = a.ce_submissao
JOIN tbl_trilha t ON t.cp_id_trilha = s.ce_trilha
WHERE a.dt_resposta IS NOT NULL
GROUP BY a.tp_origem_atribuicao, a.status_aceite
ORDER BY a.tp_origem_atribuicao, a.status_aceite;
