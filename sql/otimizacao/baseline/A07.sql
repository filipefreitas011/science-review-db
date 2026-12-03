SELECT t.nm_trilha, e.ano_edicao, COUNT(*) AS atribuicoes_sem_aderencia
FROM tbl_atribuicao_revisao a
JOIN tbl_submissao s ON s.cp_id_submissao = a.ce_submissao
JOIN tbl_trilha t ON t.cp_id_trilha = s.ce_trilha
JOIN tbl_edicao e ON e.cp_id_edicao = t.ce_edicao
WHERE NOT EXISTS (SELECT 1
                    FROM tbl_submissao_topico st
                    JOIN tbl_pessoa_topico pt ON pt.ce_topico = st.ce_topico
                   WHERE st.ce_submissao = a.ce_submissao AND pt.ce_pessoa = a.ce_pessoa)
GROUP BY t.cp_id_trilha, t.nm_trilha, e.ano_edicao
ORDER BY atribuicoes_sem_aderencia DESC, t.nm_trilha;
