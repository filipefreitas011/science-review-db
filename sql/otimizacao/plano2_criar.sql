-- Plano 2: índices compostos guiados pelos filtros e junções das 20 consultas.
-- Colunas de igualdade (filtro) primeiro, depois as colunas de junção.
CREATE INDEX idx_p2_atrib_status_sub_pessoa ON tbl_atribuicao_revisao (status_aceite, ce_submissao, ce_pessoa);
CREATE INDEX idx_p2_atrib_sub_pessoa ON tbl_atribuicao_revisao (ce_submissao, ce_pessoa);
CREATE INDEX idx_p2_subtopico_topico_sub ON tbl_submissao_topico (ce_topico, ce_submissao);
CREATE INDEX idx_p2_pessoatopico_topico_pessoa ON tbl_pessoa_topico (ce_topico, ce_pessoa);
CREATE INDEX idx_p2_conflito_sub_pessoa ON tbl_conflito_interesse (ce_submissao, ce_pessoa);
CREATE INDEX idx_p2_submissao_status_trilha ON tbl_submissao (status_submissao, ce_trilha);
CREATE INDEX idx_p2_pessoainst_pessoa_datas ON tbl_pessoa_instituicao (ce_pessoa, dt_inicio, dt_fim);
CREATE INDEX idx_p2_decisao_resultado_sub ON tbl_imp_decisao (resultado_decisao, ce_submissao, dt_decisao);
