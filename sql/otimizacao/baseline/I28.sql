SELECT c.tp_motivo_conflito,
       CASE WHEN c.dt_fim IS NULL THEN 'sem_prazo'
            WHEN c.dt_fim >= CURRENT_DATE THEN 'temporario_vigente'
            ELSE 'temporario_expirado' END AS situacao,
       COUNT(*) AS total
FROM tbl_conflito_interesse c
JOIN tbl_submissao s ON s.cp_id_submissao = c.ce_submissao
JOIN tbl_trilha t ON t.cp_id_trilha = s.ce_trilha
GROUP BY c.tp_motivo_conflito,
         CASE WHEN c.dt_fim IS NULL THEN 'sem_prazo'
              WHEN c.dt_fim >= CURRENT_DATE THEN 'temporario_vigente'
              ELSE 'temporario_expirado' END
ORDER BY c.tp_motivo_conflito, situacao;
