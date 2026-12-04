-- Estudo de otimização (P3): medição feita inteiramente no PostgreSQL.
-- Pré-requisitos: medicao_criar.sql já executado e, numa execução separada,
--   VACUUM ANALYZE;
-- (o VACUUM não pode rodar dentro de um bloco; ele atualiza o mapa de
-- visibilidade usado pela leitura só do índice do Plano 3).
--
-- Para cada configuração, o bloco cria os índices do plano, atualiza as
-- estatísticas, executa cada consulta 21 vezes seguidas e registra o tempo de
-- cada execução em tbl_imp_medicao; a primeira execução é aquecimento e não é
-- registrada. O tempo é medido no servidor com clock_timestamp() e inclui
-- planejamento e execução (EXECUTE replaneja a consulta a cada chamada), mas
-- não a transferência do resultado ao cliente. Ao final, os índices do plano
-- são removidos.
--
-- O bloco usa PL/pgSQL (DO), linguagem procedural do próprio PostgreSQL, só
-- para repetir as consultas e cronometrá-las. As consultas medidas e o resumo
-- (medicao_resumo.sql) são SQL padrão.
DO $$
DECLARE
    v_plano RECORD;
    v_consulta RECORD;
    v_indice RECORD;
    v_inicio TIMESTAMP WITH TIME ZONE;
    v_execucoes CONSTANT INTEGER := 20;
BEGIN
    DELETE FROM tbl_imp_medicao;
    FOR v_plano IN
        SELECT * FROM (VALUES (1, 'p0_baseline', 'baseline'),
                              (2, 'p1_indices_fk', 'baseline'),
                              (3, 'p2_indices_compostos', 'baseline'),
                              (4, 'p3_indices_cobertura', 'baseline'),
                              (5, 'pa_algebra', 'algebra')) AS p (nr_ordem, cd_plano, tp_versao)
        ORDER BY nr_ordem
    LOOP
        FOR v_indice IN SELECT ds_criar FROM tbl_imp_plano_indice
                        WHERE cd_plano = v_plano.cd_plano ORDER BY nr_ordem LOOP
            EXECUTE v_indice.ds_criar;
        END LOOP;
        ANALYZE;
        FOR v_consulta IN SELECT cd_consulta, ds_sql FROM tbl_imp_consulta_otimizacao
                          WHERE tp_versao = v_plano.tp_versao ORDER BY nr_ordem LOOP
            FOR k IN 0 .. v_execucoes LOOP
                v_inicio := clock_timestamp();
                EXECUTE v_consulta.ds_sql;
                IF k > 0 THEN
                    INSERT INTO tbl_imp_medicao (cd_plano, cd_consulta, nr_execucao, tempo_ms)
                    VALUES (v_plano.cd_plano, v_consulta.cd_consulta, k,
                            EXTRACT(EPOCH FROM clock_timestamp() - v_inicio) * 1000);
                END IF;
            END LOOP;
        END LOOP;
        FOR v_indice IN SELECT ds_remover FROM tbl_imp_plano_indice
                        WHERE cd_plano = v_plano.cd_plano ORDER BY nr_ordem LOOP
            EXECUTE v_indice.ds_remover;
        END LOOP;
    END LOOP;
END $$;
