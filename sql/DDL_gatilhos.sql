-- Gatilhos de conflito de interesse (executar depois de DDL_schema.sql).
--
-- Regra: uma atribuição ativa (status 'pendente' ou 'aceito') não pode ligar um
-- revisor a uma submissão da qual ele é autor, nem a uma submissão com a qual ele
-- tem conflito impeditivo vigente na data da atribuição (dt_fim nula ou posterior
-- a dt_atribuicao). Atribuições 'recusado' e 'removido' ficam como histórico.
--
-- A regra envolve três tabelas sem chave em comum. O padrão ISO/IEC 9075 a
-- expressaria com CREATE ASSERTION, que o PostgreSQL não implementa. CREATE
-- TRIGGER é do padrão, mas o PostgreSQL só aceita o corpo do gatilho como
-- função; por isso as funções abaixo usam PL/pgSQL. É a única exceção ao SQL
-- padrão no esquema, isolada neste arquivo.
--
-- A regra é verificada pelos três lados que podem violá-la:
--   1. ao criar ou alterar uma atribuição;
--   2. ao registrar ou alterar um conflito impeditivo;
--   3. ao incluir um autor numa submissão.

CREATE FUNCTION fn_atribuicao_sem_conflito() RETURNS TRIGGER
LANGUAGE plpgsql AS $$
BEGIN
    IF NEW.status_aceite IN ('pendente', 'aceito') THEN
        IF EXISTS (SELECT 1
                     FROM tbl_pessoa_submissao ps
                    WHERE ps.ce_pessoa = NEW.ce_pessoa
                      AND ps.ce_submissao = NEW.ce_submissao) THEN
            RAISE EXCEPTION 'Revisor % é autor da submissão %', NEW.ce_pessoa, NEW.ce_submissao
                USING ERRCODE = 'integrity_constraint_violation';
        END IF;
        IF EXISTS (SELECT 1
                     FROM tbl_conflito_interesse c
                    WHERE c.ce_pessoa = NEW.ce_pessoa
                      AND c.ce_submissao = NEW.ce_submissao
                      AND c.ind_impeditivo
                      AND (c.dt_fim IS NULL OR c.dt_fim >= CAST(NEW.dt_atribuicao AS DATE))) THEN
            RAISE EXCEPTION 'Revisor % tem conflito impeditivo com a submissão %', NEW.ce_pessoa, NEW.ce_submissao
                USING ERRCODE = 'integrity_constraint_violation';
        END IF;
    END IF;
    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_atribuicao_sem_conflito
    BEFORE INSERT OR UPDATE ON tbl_atribuicao_revisao
    FOR EACH ROW EXECUTE FUNCTION fn_atribuicao_sem_conflito();

CREATE FUNCTION fn_conflito_sem_atribuicao_ativa() RETURNS TRIGGER
LANGUAGE plpgsql AS $$
BEGIN
    IF NEW.ind_impeditivo AND EXISTS (
           SELECT 1
             FROM tbl_atribuicao_revisao a
            WHERE a.ce_pessoa = NEW.ce_pessoa
              AND a.ce_submissao = NEW.ce_submissao
              AND a.status_aceite IN ('pendente', 'aceito')
              AND (NEW.dt_fim IS NULL OR NEW.dt_fim >= CAST(a.dt_atribuicao AS DATE))) THEN
        RAISE EXCEPTION 'Conflito impeditivo com atribuição ativa (revisor %, submissão %): remova a atribuição antes',
            NEW.ce_pessoa, NEW.ce_submissao
            USING ERRCODE = 'integrity_constraint_violation';
    END IF;
    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_conflito_sem_atribuicao_ativa
    BEFORE INSERT OR UPDATE ON tbl_conflito_interesse
    FOR EACH ROW EXECUTE FUNCTION fn_conflito_sem_atribuicao_ativa();

CREATE FUNCTION fn_autor_sem_atribuicao_ativa() RETURNS TRIGGER
LANGUAGE plpgsql AS $$
BEGIN
    IF EXISTS (SELECT 1
                 FROM tbl_atribuicao_revisao a
                WHERE a.ce_pessoa = NEW.ce_pessoa
                  AND a.ce_submissao = NEW.ce_submissao
                  AND a.status_aceite IN ('pendente', 'aceito')) THEN
        RAISE EXCEPTION 'Pessoa % tem atribuição ativa para revisar a submissão %', NEW.ce_pessoa, NEW.ce_submissao
            USING ERRCODE = 'integrity_constraint_violation';
    END IF;
    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_autor_sem_atribuicao_ativa
    BEFORE INSERT OR UPDATE ON tbl_pessoa_submissao
    FOR EACH ROW EXECUTE FUNCTION fn_autor_sem_atribuicao_ativa();
