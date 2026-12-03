SELECT t.nm_trilha, e.ano_edicao, COUNT(DISTINCT a.cp_id_atribuicao) AS atribuicoes_sem_conflito_registrado
FROM tbl_atribuicao_revisao a
JOIN tbl_submissao s ON s.cp_id_submissao = a.ce_submissao
JOIN tbl_trilha t ON t.cp_id_trilha = s.ce_trilha
JOIN tbl_edicao e ON e.cp_id_edicao = t.ce_edicao
JOIN tbl_pessoa_submissao ps ON ps.ce_submissao = s.cp_id_submissao
JOIN tbl_pessoa_instituicao va ON va.ce_pessoa = a.ce_pessoa
 AND CAST(s.dt_registro AS DATE) BETWEEN va.dt_inicio AND COALESCE(va.dt_fim, DATE '9999-12-31')
JOIN tbl_pessoa_instituicao vb ON vb.ce_pessoa = ps.ce_pessoa AND vb.ce_instituicao = va.ce_instituicao
 AND CAST(s.dt_registro AS DATE) BETWEEN vb.dt_inicio AND COALESCE(vb.dt_fim, DATE '9999-12-31')
WHERE NOT EXISTS (SELECT 1 FROM tbl_conflito_interesse c
                   WHERE c.ce_pessoa = a.ce_pessoa AND c.ce_submissao = a.ce_submissao
                     AND c.tp_motivo_conflito = 'vinculo_institucional')
GROUP BY t.cp_id_trilha, t.nm_trilha, e.ano_edicao
ORDER BY atribuicoes_sem_conflito_registrado DESC, t.nm_trilha;
