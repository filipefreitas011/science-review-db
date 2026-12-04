-- Plano 3: índices de cobertura.
-- Cada índice começa pela coluna de junção e inclui, como colunas-chave,
-- as demais colunas lidas pelas consultas, para permitir leitura só do
-- índice (index-only scan) sem acessar a tabela. Não se usa INCLUDE,
-- que não faz parte do SQL padrão.
CREATE INDEX idx_p3_atrib_cob ON tbl_atribuicao_revisao (ce_submissao, cp_id_atribuicao, ce_pessoa, status_aceite, tp_origem_atribuicao, dt_atribuicao, dt_resposta);
CREATE INDEX idx_p3_revisao_cob ON tbl_imp_revisao (ce_atribuicao, nota_metodologia, nota_originalidade, nota_relevancia, recomendacao_final, dt_revisao);
CREATE INDEX idx_p3_submissao_cob ON tbl_submissao (cp_id_submissao, ce_trilha, status_submissao, dt_registro);
CREATE INDEX idx_p3_pessoainst_cob ON tbl_pessoa_instituicao (ce_pessoa, dt_inicio, dt_fim, ce_instituicao);
CREATE INDEX idx_p3_pessoatopico_cob ON tbl_pessoa_topico (ce_pessoa, ce_topico, nivel_expertise);
CREATE INDEX idx_p3_decisao_cob ON tbl_imp_decisao (ce_submissao, dt_decisao, resultado_decisao);
