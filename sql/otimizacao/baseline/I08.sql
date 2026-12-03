SELECT p.cp_id_pessoa, p.nm_pessoa, COUNT(*) AS revisoes_atrasadas
FROM tbl_imp_revisao r
JOIN tbl_atribuicao_revisao a ON a.cp_id_atribuicao = r.ce_atribuicao
JOIN tbl_pessoa p ON p.cp_id_pessoa = a.ce_pessoa
WHERE EXTRACT(DAY FROM (r.dt_revisao - a.dt_resposta)) > 21
GROUP BY p.cp_id_pessoa, p.nm_pessoa
ORDER BY revisoes_atrasadas DESC, p.cp_id_pessoa
FETCH FIRST 50 ROWS ONLY;
