SELECT s.cp_id_submissao, t.nm_trilha, t.nr_revisores_desejado,
       (SELECT COUNT(*) FROM tbl_atribuicao_revisao a
         WHERE a.ce_submissao = s.cp_id_submissao AND a.status_aceite = 'aceito') AS revisores_aceitos,
       (SELECT COUNT(*) FROM tbl_imp_revisao r
          JOIN tbl_atribuicao_revisao a2 ON a2.cp_id_atribuicao = r.ce_atribuicao
         WHERE a2.ce_submissao = s.cp_id_submissao) AS revisoes_entregues
FROM tbl_submissao s
JOIN tbl_trilha t ON t.cp_id_trilha = s.ce_trilha
JOIN tbl_edicao e ON e.cp_id_edicao = t.ce_edicao
WHERE s.status_submissao = 'em_revisao'
  AND (SELECT COUNT(*) FROM tbl_atribuicao_revisao a3
        WHERE a3.ce_submissao = s.cp_id_submissao AND a3.status_aceite = 'aceito') < t.nr_revisores_desejado
ORDER BY t.nm_trilha, s.cp_id_submissao;
