CREATE TABLE tbl_instituicao (
    cp_id_instituicao BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nm_instituicao VARCHAR(200) NOT NULL,
    sg_instituicao VARCHAR(30),
    pais_instituicao CHAR(2) NOT NULL,
    cidade_instituicao VARCHAR(100),
    uf_instituicao CHAR(2)
);

CREATE TABLE tbl_pessoa (
    cp_id_pessoa BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nm_pessoa VARCHAR(200) NOT NULL,
    email_principal VARCHAR(254) NOT NULL UNIQUE,
    cd_orcid VARCHAR(19) UNIQUE,
    pais_pessoa CHAR(2) NOT NULL
);

CREATE TABLE tbl_pessoa_instituicao (
    cp_id_vinculo BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    ce_pessoa BIGINT NOT NULL,
    ce_instituicao BIGINT NOT NULL,
    dt_inicio DATE NOT NULL,
    dt_fim DATE,
    UNIQUE (ce_pessoa, ce_instituicao, dt_inicio),
    CHECK (dt_fim IS NULL OR dt_fim >= dt_inicio),
    FOREIGN KEY (ce_pessoa) REFERENCES tbl_pessoa (cp_id_pessoa),
    FOREIGN KEY (ce_instituicao) REFERENCES tbl_instituicao (cp_id_instituicao)
);

CREATE TABLE tbl_evento (
    cp_id_evento BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    sg_evento VARCHAR(20) NOT NULL UNIQUE,
    nm_evento VARCHAR(200) NOT NULL,
    ds_evento VARCHAR(2000)
);

CREATE TABLE tbl_edicao (
    cp_id_edicao BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    ce_evento BIGINT NOT NULL,
    nr_edicao INTEGER,
    ano_edicao SMALLINT NOT NULL,
    dt_inicio DATE NOT NULL,
    dt_fim DATE NOT NULL,
    UNIQUE (ce_evento, ano_edicao),
    CHECK (dt_fim >= dt_inicio),
    FOREIGN KEY (ce_evento) REFERENCES tbl_evento (cp_id_evento)
);

CREATE TABLE tbl_trilha (
    cp_id_trilha BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    ce_edicao BIGINT NOT NULL,
    ce_coordenador BIGINT NOT NULL,
    nm_trilha VARCHAR(150) NOT NULL,
    ds_trilha VARCHAR(2000),
    tp_anonimato VARCHAR(20) NOT NULL
        CHECK (tp_anonimato IN ('nao_anonimo', 'simples_anonimo', 'duplo_anonimo')),
    nr_revisores_desejado SMALLINT NOT NULL CHECK (nr_revisores_desejado >= 1),
    dt_inicio_submissao DATE NOT NULL,
    dt_fim_submissao DATE NOT NULL,
    UNIQUE (ce_edicao, nm_trilha),
    CHECK (dt_fim_submissao >= dt_inicio_submissao),
    FOREIGN KEY (ce_edicao) REFERENCES tbl_edicao (cp_id_edicao),
    FOREIGN KEY (ce_coordenador) REFERENCES tbl_pessoa (cp_id_pessoa)
);

CREATE TABLE tbl_topico (
    cp_id_topico BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    ce_trilha BIGINT NOT NULL,
    nm_topico VARCHAR(150) NOT NULL,
    ds_topico VARCHAR(1000),
    UNIQUE (cp_id_topico, ce_trilha),
    UNIQUE (ce_trilha, nm_topico),
    FOREIGN KEY (ce_trilha) REFERENCES tbl_trilha (cp_id_trilha)
);

CREATE TABLE tbl_submissao (
    cp_id_submissao BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    ce_trilha BIGINT NOT NULL,
    ce_autor_responsavel BIGINT NOT NULL,
    ce_topico_principal BIGINT NOT NULL,
    titulo_submissao VARCHAR(500) NOT NULL,
    resumo_submissao VARCHAR(4000) NOT NULL,
    idioma_submissao CHAR(2) NOT NULL,
    dt_registro TIMESTAMP NOT NULL,
    status_submissao VARCHAR(20) NOT NULL
        CHECK (status_submissao IN ('submetida', 'em_revisao', 'aceita', 'rejeitada')),
    UNIQUE (cp_id_submissao, ce_trilha),
    FOREIGN KEY (ce_trilha) REFERENCES tbl_trilha (cp_id_trilha)
);

CREATE TABLE tbl_pessoa_submissao (
    ce_pessoa BIGINT NOT NULL,
    ce_submissao BIGINT NOT NULL,
    ordem_autoria INTEGER NOT NULL CHECK (ordem_autoria >= 1),
    PRIMARY KEY (ce_pessoa, ce_submissao),
    UNIQUE (ce_submissao, ordem_autoria),
    FOREIGN KEY (ce_pessoa) REFERENCES tbl_pessoa (cp_id_pessoa),
    FOREIGN KEY (ce_submissao) REFERENCES tbl_submissao (cp_id_submissao)
);

CREATE TABLE tbl_submissao_topico (
    ce_submissao BIGINT NOT NULL,
    ce_topico BIGINT NOT NULL,
    ce_trilha BIGINT NOT NULL,
    PRIMARY KEY (ce_submissao, ce_topico),
    FOREIGN KEY (ce_submissao, ce_trilha) REFERENCES tbl_submissao (cp_id_submissao, ce_trilha),
    FOREIGN KEY (ce_topico, ce_trilha) REFERENCES tbl_topico (cp_id_topico, ce_trilha)
);

CREATE TABLE tbl_pessoa_topico (
    ce_pessoa BIGINT NOT NULL,
    ce_topico BIGINT NOT NULL,
    nivel_expertise SMALLINT NOT NULL CHECK (nivel_expertise BETWEEN 1 AND 5),
    PRIMARY KEY (ce_pessoa, ce_topico),
    FOREIGN KEY (ce_pessoa) REFERENCES tbl_pessoa (cp_id_pessoa),
    FOREIGN KEY (ce_topico) REFERENCES tbl_topico (cp_id_topico)
);

CREATE TABLE tbl_atribuicao_revisao (
    cp_id_atribuicao BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    ce_pessoa BIGINT NOT NULL,
    ce_submissao BIGINT NOT NULL,
    dt_atribuicao TIMESTAMP NOT NULL,
    tp_origem_atribuicao VARCHAR(20) NOT NULL
        CHECK (tp_origem_atribuicao IN ('manual', 'automatica', 'importada')),
    status_aceite VARCHAR(20) NOT NULL
        CHECK (status_aceite IN ('pendente', 'aceito', 'recusado', 'removido')),
    dt_resposta TIMESTAMP,
    UNIQUE (ce_pessoa, ce_submissao),
    CHECK (dt_resposta IS NULL OR dt_resposta >= dt_atribuicao),
    CHECK ((status_aceite = 'pendente' AND dt_resposta IS NULL) OR (status_aceite <> 'pendente' AND dt_resposta IS NOT NULL)),
    FOREIGN KEY (ce_pessoa) REFERENCES tbl_pessoa (cp_id_pessoa),
    FOREIGN KEY (ce_submissao) REFERENCES tbl_submissao (cp_id_submissao)
);

CREATE TABLE tbl_conflito_interesse (
    cp_id_conflito BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    ce_pessoa BIGINT NOT NULL,
    ce_submissao BIGINT NOT NULL,
    tp_origem_conflito VARCHAR(20) NOT NULL
        CHECK (tp_origem_conflito IN ('declarado_autor', 'declarado_revisor', 'automatico', 'coordenacao')),
    tp_motivo_conflito VARCHAR(30) NOT NULL
        CHECK (tp_motivo_conflito IN ('autoria', 'vinculo_institucional', 'orientacao', 'coautoria_recente', 'outro')),
    ds_justificativa VARCHAR(1000),
    ind_impeditivo BOOLEAN NOT NULL,
    dt_inicio DATE NOT NULL,
    dt_fim DATE,
    UNIQUE (ce_pessoa, ce_submissao, tp_motivo_conflito, dt_inicio),
    CHECK (dt_fim IS NULL OR dt_fim >= dt_inicio),
    FOREIGN KEY (ce_pessoa) REFERENCES tbl_pessoa (cp_id_pessoa),
    FOREIGN KEY (ce_submissao) REFERENCES tbl_submissao (cp_id_submissao)
);

CREATE TABLE tbl_imp_revisao (
    cp_id_revisao BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    ce_atribuicao BIGINT NOT NULL UNIQUE,
    nota_metodologia NUMERIC(4,2) NOT NULL CHECK (nota_metodologia BETWEEN 0 AND 10),
    nota_originalidade NUMERIC(4,2) NOT NULL CHECK (nota_originalidade BETWEEN 0 AND 10),
    nota_relevancia NUMERIC(4,2) NOT NULL CHECK (nota_relevancia BETWEEN 0 AND 10),
    parecer_texto VARCHAR(4000) NOT NULL,
    dt_revisao TIMESTAMP NOT NULL,
    recomendacao_final VARCHAR(30) NOT NULL
        CHECK (recomendacao_final IN ('aceitar', 'aceitar_com_ressalvas', 'rejeitar')),
    FOREIGN KEY (ce_atribuicao) REFERENCES tbl_atribuicao_revisao (cp_id_atribuicao)
);

CREATE TABLE tbl_imp_decisao (
    cp_id_decisao BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    ce_submissao BIGINT NOT NULL,
    ce_responsavel BIGINT NOT NULL,
    resultado_decisao VARCHAR(20) NOT NULL
        CHECK (resultado_decisao IN ('aceita', 'rejeitada', 'revisao_solicitada')),
    ds_justificativa VARCHAR(2000),
    dt_decisao TIMESTAMP NOT NULL,
    UNIQUE (ce_submissao, dt_decisao),
    FOREIGN KEY (ce_submissao) REFERENCES tbl_submissao (cp_id_submissao),
    FOREIGN KEY (ce_responsavel) REFERENCES tbl_pessoa (cp_id_pessoa)
);

-- Participações mínimas da submissão (RF7 e RF9).
-- As chaves estrangeiras abaixo fecham um ciclo com tbl_pessoa_submissao e
-- tbl_submissao_topico e por isso são criadas depois das tabelas. São
-- deferíveis: a verificação ocorre no COMMIT, o que permite inserir a
-- submissão, sua autoria e seus tópicos na mesma transação.
-- O responsável tem de ser um dos autores da submissão; como a coluna é
-- NOT NULL, toda submissão tem ao menos um autor e exatamente um responsável.
ALTER TABLE tbl_submissao ADD CONSTRAINT fk_submissao_autor_responsavel
    FOREIGN KEY (ce_autor_responsavel, cp_id_submissao)
    REFERENCES tbl_pessoa_submissao (ce_pessoa, ce_submissao)
    DEFERRABLE INITIALLY DEFERRED;
-- O tópico principal tem de estar entre os tópicos da submissão; toda
-- submissão tem, portanto, ao menos um tópico.
ALTER TABLE tbl_submissao ADD CONSTRAINT fk_submissao_topico_principal
    FOREIGN KEY (cp_id_submissao, ce_topico_principal)
    REFERENCES tbl_submissao_topico (ce_submissao, ce_topico)
    DEFERRABLE INITIALLY DEFERRED;
