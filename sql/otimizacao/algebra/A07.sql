SELECT t.nm_trilha, e.ano_edicao, x.atribuicoes_sem_aderencia
FROM (
    SELECT s.ce_trilha, COUNT(*) AS atribuicoes_sem_aderencia
    FROM tbl_atribuicao_revisao a
    JOIN tbl_submissao s ON s.cp_id_submissao = a.ce_submissao
    WHERE NOT EXISTS (SELECT 1
                        FROM tbl_submissao_topico st
                       WHERE st.ce_submissao = a.ce_submissao
                         AND EXISTS (SELECT 1 FROM tbl_pessoa_topico pt
                                      WHERE pt.ce_pessoa = a.ce_pessoa AND pt.ce_topico = st.ce_topico))
    GROUP BY s.ce_trilha
) x
JOIN tbl_trilha t ON t.cp_id_trilha = x.ce_trilha
JOIN tbl_edicao e ON e.cp_id_edicao = t.ce_edicao
ORDER BY x.atribuicoes_sem_aderencia DESC, t.nm_trilha;
