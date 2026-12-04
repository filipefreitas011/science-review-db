-- Estudo de otimização (P3): speedup médio e desvio padrão, em SQL padrão.
-- Lê tbl_imp_medicao, preenchida por medicao_executar.sql.
-- O speedup da execução i é S_i = t_base_i / t_plano_i, pareando a i-ésima
-- execução de cada consulta no baseline e no plano.

-- 1) Tempo médio (ms) por consulta e configuração.
SELECT c.cd_consulta,
       CAST(AVG(CASE WHEN m.cd_plano = 'p0_baseline' THEN m.tempo_ms END) AS NUMERIC(10,3)) AS baseline,
       CAST(AVG(CASE WHEN m.cd_plano = 'p1_indices_fk' THEN m.tempo_ms END) AS NUMERIC(10,3)) AS plano1,
       CAST(AVG(CASE WHEN m.cd_plano = 'p2_indices_compostos' THEN m.tempo_ms END) AS NUMERIC(10,3)) AS plano2,
       CAST(AVG(CASE WHEN m.cd_plano = 'p3_indices_cobertura' THEN m.tempo_ms END) AS NUMERIC(10,3)) AS plano3,
       CAST(AVG(CASE WHEN m.cd_plano = 'pa_algebra' THEN m.tempo_ms END) AS NUMERIC(10,3)) AS algebra
FROM tbl_imp_medicao m
JOIN tbl_imp_consulta_otimizacao c ON c.cd_consulta = m.cd_consulta AND c.tp_versao = 'baseline'
GROUP BY c.cd_consulta, c.nr_ordem
ORDER BY c.nr_ordem;

-- 2) Speedup médio e desvio padrão amostral por consulta e plano.
WITH base AS (
    SELECT cd_consulta, nr_execucao, tempo_ms
    FROM tbl_imp_medicao
    WHERE cd_plano = 'p0_baseline'
), speedup AS (
    SELECT m.cd_plano, m.cd_consulta, b.tempo_ms / m.tempo_ms AS valor
    FROM tbl_imp_medicao m
    JOIN base b ON b.cd_consulta = m.cd_consulta AND b.nr_execucao = m.nr_execucao
    WHERE m.cd_plano <> 'p0_baseline'
)
SELECT s.cd_consulta, s.cd_plano,
       CAST(AVG(s.valor) AS NUMERIC(8,2)) AS speedup_medio,
       CAST(STDDEV_SAMP(s.valor) AS NUMERIC(8,2)) AS desvio_padrao
FROM speedup s
JOIN tbl_imp_consulta_otimizacao c ON c.cd_consulta = s.cd_consulta AND c.tp_versao = 'baseline'
GROUP BY s.cd_consulta, c.nr_ordem, s.cd_plano
ORDER BY c.nr_ordem, s.cd_plano;

-- 3) Média dos speedups das 20 consultas por plano, com e sem a A13.
WITH base AS (
    SELECT cd_consulta, nr_execucao, tempo_ms
    FROM tbl_imp_medicao
    WHERE cd_plano = 'p0_baseline'
), por_consulta AS (
    SELECT m.cd_plano, m.cd_consulta, AVG(b.tempo_ms / m.tempo_ms) AS speedup_medio
    FROM tbl_imp_medicao m
    JOIN base b ON b.cd_consulta = m.cd_consulta AND b.nr_execucao = m.nr_execucao
    WHERE m.cd_plano <> 'p0_baseline'
    GROUP BY m.cd_plano, m.cd_consulta
)
SELECT cd_plano,
       CAST(AVG(speedup_medio) AS NUMERIC(8,2)) AS media_20_consultas,
       CAST(AVG(CASE WHEN cd_consulta <> 'A13' THEN speedup_medio END) AS NUMERIC(8,2)) AS media_sem_a13
FROM por_consulta
GROUP BY cd_plano
ORDER BY cd_plano;
