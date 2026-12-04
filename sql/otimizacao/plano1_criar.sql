-- Plano 1: índices simples nas chaves estrangeiras.
-- Uma coluna por índice, só nas chaves estrangeiras que ainda não são
-- prefixo de uma chave primária ou de uma restrição UNIQUE.
CREATE INDEX idx_pessoa_instituicao_instituicao ON tbl_pessoa_instituicao (ce_instituicao);
CREATE INDEX idx_edicao_evento ON tbl_edicao (ce_evento);
CREATE INDEX idx_trilha_edicao ON tbl_trilha (ce_edicao);
CREATE INDEX idx_trilha_coordenador ON tbl_trilha (ce_coordenador);
CREATE INDEX idx_submissao_trilha ON tbl_submissao (ce_trilha);
CREATE INDEX idx_submissao_topico_topico ON tbl_submissao_topico (ce_topico);
CREATE INDEX idx_pessoa_topico_topico ON tbl_pessoa_topico (ce_topico);
CREATE INDEX idx_atribuicao_submissao ON tbl_atribuicao_revisao (ce_submissao);
CREATE INDEX idx_conflito_submissao ON tbl_conflito_interesse (ce_submissao);
CREATE INDEX idx_decisao_responsavel ON tbl_imp_decisao (ce_responsavel);
