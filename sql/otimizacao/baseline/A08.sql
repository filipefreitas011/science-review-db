SELECT t.nm_trilha, e.ano_edicao,
       ROUND(100.0 * SUM(CASE WHEN s.status_submissao = 'aceita' THEN 1 ELSE 0 END) / COUNT(*), 2) AS taxa_trilha
FROM tbl_submissao s
JOIN tbl_trilha t ON t.cp_id_trilha = s.ce_trilha
JOIN tbl_edicao e ON e.cp_id_edicao = t.ce_edicao
WHERE s.status_submissao IN ('aceita', 'rejeitada')
GROUP BY t.cp_id_trilha, t.nm_trilha, e.ano_edicao
HAVING 100.0 * SUM(CASE WHEN s.status_submissao = 'aceita' THEN 1 ELSE 0 END) / COUNT(*) >
       (SELECT 100.0 * SUM(CASE WHEN g.status_submissao = 'aceita' THEN 1 ELSE 0 END) / COUNT(*)
          FROM tbl_submissao g WHERE g.status_submissao IN ('aceita', 'rejeitada'))
ORDER BY taxa_trilha DESC, t.nm_trilha;
