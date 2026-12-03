SELECT ev.sg_evento, e.ano_edicao, COUNT(DISTINCT ps.ce_pessoa) AS autores_que_tambem_revisam
FROM tbl_pessoa_submissao ps
JOIN tbl_submissao s ON s.cp_id_submissao = ps.ce_submissao
JOIN tbl_trilha t ON t.cp_id_trilha = s.ce_trilha
JOIN tbl_edicao e ON e.cp_id_edicao = t.ce_edicao
JOIN tbl_evento ev ON ev.cp_id_evento = e.ce_evento
JOIN (
    SELECT DISTINCT a.ce_pessoa, t2.ce_edicao
    FROM tbl_atribuicao_revisao a
    JOIN tbl_submissao s2 ON s2.cp_id_submissao = a.ce_submissao
    JOIN tbl_trilha t2 ON t2.cp_id_trilha = s2.ce_trilha
    WHERE a.status_aceite = 'aceito'
) rv ON rv.ce_pessoa = ps.ce_pessoa AND rv.ce_edicao = t.ce_edicao
GROUP BY ev.sg_evento, e.cp_id_edicao, e.ano_edicao
ORDER BY ev.sg_evento, e.ano_edicao;
