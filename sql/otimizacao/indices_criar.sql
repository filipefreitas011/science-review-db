CREATE INDEX idx_atrib_status_sub_pessoa ON tbl_atribuicao_revisao (status_aceite, ce_submissao, ce_pessoa);
CREATE INDEX idx_atrib_pessoa_sub ON tbl_atribuicao_revisao (ce_pessoa, ce_submissao);
CREATE INDEX idx_subtopico_topico_sub ON tbl_submissao_topico (ce_topico, ce_submissao);
CREATE INDEX idx_pessoatopico_topico_pessoa ON tbl_pessoa_topico (ce_topico, ce_pessoa);
CREATE INDEX idx_conflito_pessoa_sub ON tbl_conflito_interesse (ce_pessoa, ce_submissao);
CREATE INDEX idx_submissao_status_trilha ON tbl_submissao (status_submissao, ce_trilha);
CREATE INDEX idx_pessoainst_pessoa_inst ON tbl_pessoa_instituicao (ce_pessoa, ce_instituicao, dt_inicio, dt_fim);
CREATE INDEX idx_decisao_sub_data ON tbl_imp_decisao (ce_submissao, dt_decisao);
