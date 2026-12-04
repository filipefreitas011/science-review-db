SELECT 'autor revisor da propria submissao' AS verificacao, COUNT(*) AS total
FROM tbl_atribuicao_revisao a
JOIN tbl_pessoa_submissao ps ON ps.ce_pessoa = a.ce_pessoa AND ps.ce_submissao = a.ce_submissao
UNION ALL
SELECT 'responsavel que nao e autor da submissao', COUNT(*)
FROM tbl_submissao s
WHERE NOT EXISTS (SELECT 1 FROM tbl_pessoa_submissao ps
                  WHERE ps.ce_submissao = s.cp_id_submissao AND ps.ce_pessoa = s.ce_autor_responsavel)
UNION ALL
SELECT 'submissoes sem autor', COUNT(*)
FROM tbl_submissao s
WHERE NOT EXISTS (SELECT 1 FROM tbl_pessoa_submissao ps WHERE ps.ce_submissao = s.cp_id_submissao)
UNION ALL
SELECT 'submissoes sem topico', COUNT(*)
FROM tbl_submissao s
WHERE NOT EXISTS (SELECT 1 FROM tbl_submissao_topico st WHERE st.ce_submissao = s.cp_id_submissao)
UNION ALL
SELECT 'conflito impeditivo com atribuicao ativa', COUNT(*)
FROM tbl_conflito_interesse c
JOIN tbl_atribuicao_revisao a ON a.ce_pessoa = c.ce_pessoa AND a.ce_submissao = c.ce_submissao
WHERE c.ind_impeditivo AND a.status_aceite IN ('aceito', 'pendente')
UNION ALL
SELECT 'revisao de atribuicao nao aceita', COUNT(*)
FROM tbl_imp_revisao r
JOIN tbl_atribuicao_revisao a ON a.cp_id_atribuicao = r.ce_atribuicao
WHERE a.status_aceite <> 'aceito'
UNION ALL
SELECT 'coordenador autor na propria trilha', COUNT(*)
FROM tbl_trilha t
JOIN tbl_submissao s ON s.ce_trilha = t.cp_id_trilha
JOIN tbl_pessoa_submissao ps ON ps.ce_submissao = s.cp_id_submissao AND ps.ce_pessoa = t.ce_coordenador
UNION ALL
SELECT 'revisao antes da resposta', COUNT(*)
FROM tbl_imp_revisao r
JOIN tbl_atribuicao_revisao a ON a.cp_id_atribuicao = r.ce_atribuicao
WHERE r.dt_revisao < a.dt_resposta
UNION ALL
SELECT 'submissoes com 2 ou mais decisoes', COUNT(*)
FROM (SELECT ce_submissao FROM tbl_imp_decisao GROUP BY ce_submissao HAVING COUNT(*) > 1) x
UNION ALL
SELECT 'status submissao ' || status_submissao, COUNT(*) FROM tbl_submissao GROUP BY status_submissao
UNION ALL
SELECT 'status atribuicao ' || status_aceite, COUNT(*) FROM tbl_atribuicao_revisao GROUP BY status_aceite
UNION ALL
SELECT 'resultado decisao ' || resultado_decisao, COUNT(*) FROM tbl_imp_decisao GROUP BY resultado_decisao
UNION ALL
SELECT 'conflito ' || tp_origem_conflito, COUNT(*) FROM tbl_conflito_interesse GROUP BY tp_origem_conflito;
