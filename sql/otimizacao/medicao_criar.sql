-- Estudo de otimização (P3): tabelas de apoio à medição feita só no PostgreSQL.
-- Executar depois de DDL_schema.sql e da população. Remover com medicao_remover.sql.
--   tbl_imp_consulta_otimizacao: texto das 20 consultas (originais e reescritas),
--     igual aos arquivos de baseline/ e algebra/.
--   tbl_imp_plano_indice: comandos de criação e remoção dos índices de cada plano,
--     iguais aos arquivos planoN_criar.sql e planoN_remover.sql.
--   tbl_imp_medicao: tempos registrados por medicao_executar.sql.
CREATE TABLE tbl_imp_consulta_otimizacao (
    cd_consulta CHAR(3) NOT NULL,
    tp_versao VARCHAR(10) NOT NULL CHECK (tp_versao IN ('baseline', 'algebra')),
    nr_ordem SMALLINT NOT NULL,
    ds_sql VARCHAR(4000) NOT NULL,
    PRIMARY KEY (cd_consulta, tp_versao)
);

CREATE TABLE tbl_imp_plano_indice (
    cd_plano VARCHAR(30) NOT NULL,
    nr_ordem SMALLINT NOT NULL,
    ds_criar VARCHAR(500) NOT NULL,
    ds_remover VARCHAR(200) NOT NULL,
    PRIMARY KEY (cd_plano, nr_ordem)
);

CREATE TABLE tbl_imp_medicao (
    cd_plano VARCHAR(30) NOT NULL,
    cd_consulta CHAR(3) NOT NULL,
    nr_execucao SMALLINT NOT NULL CHECK (nr_execucao >= 1),
    tempo_ms NUMERIC(12,3) NOT NULL,
    PRIMARY KEY (cd_plano, cd_consulta, nr_execucao)
);

INSERT INTO tbl_imp_consulta_otimizacao (cd_consulta, tp_versao, nr_ordem, ds_sql)
VALUES
('I05', 'baseline', 1, 'SELECT t.nm_trilha, e.ano_edicao, p.nm_pessoa, COUNT(*) AS carga
FROM tbl_atribuicao_revisao a
JOIN tbl_submissao s ON s.cp_id_submissao = a.ce_submissao
JOIN tbl_trilha t ON t.cp_id_trilha = s.ce_trilha
JOIN tbl_edicao e ON e.cp_id_edicao = t.ce_edicao
JOIN tbl_pessoa p ON p.cp_id_pessoa = a.ce_pessoa
WHERE a.status_aceite = ''aceito''
GROUP BY t.cp_id_trilha, t.nm_trilha, e.ano_edicao, p.cp_id_pessoa, p.nm_pessoa
HAVING COUNT(*) > 8
ORDER BY carga DESC, p.nm_pessoa'),
('I11', 'baseline', 2, 'SELECT t.nm_trilha, e.ano_edicao, r.recomendacao_final, COUNT(*) AS total
FROM tbl_imp_revisao r
JOIN tbl_atribuicao_revisao a ON a.cp_id_atribuicao = r.ce_atribuicao
JOIN tbl_submissao s ON s.cp_id_submissao = a.ce_submissao
JOIN tbl_trilha t ON t.cp_id_trilha = s.ce_trilha
JOIN tbl_edicao e ON e.cp_id_edicao = t.ce_edicao
GROUP BY t.cp_id_trilha, t.nm_trilha, e.ano_edicao, r.recomendacao_final
ORDER BY t.nm_trilha, e.ano_edicao, r.recomendacao_final'),
('I12', 'baseline', 3, 'SELECT s.cp_id_submissao, s.titulo_submissao, COUNT(r.cp_id_revisao) AS revisoes,
       ROUND(MAX((r.nota_metodologia + r.nota_originalidade + r.nota_relevancia) / 3)
           - MIN((r.nota_metodologia + r.nota_originalidade + r.nota_relevancia) / 3), 2) AS divergencia
FROM tbl_submissao s
JOIN tbl_atribuicao_revisao a ON a.ce_submissao = s.cp_id_submissao
JOIN tbl_imp_revisao r ON r.ce_atribuicao = a.cp_id_atribuicao
GROUP BY s.cp_id_submissao, s.titulo_submissao
HAVING COUNT(r.cp_id_revisao) >= 2
ORDER BY divergencia DESC, s.cp_id_submissao
FETCH FIRST 50 ROWS ONLY'),
('I17', 'baseline', 4, 'SELECT i.nm_instituicao, i.pais_instituicao, COUNT(DISTINCT s.cp_id_submissao) AS total_submissoes
FROM tbl_instituicao i
JOIN tbl_pessoa_instituicao vi ON vi.ce_instituicao = i.cp_id_instituicao
JOIN tbl_pessoa_submissao ps ON ps.ce_pessoa = vi.ce_pessoa
JOIN tbl_submissao s ON s.cp_id_submissao = ps.ce_submissao
 AND CAST(s.dt_registro AS DATE) BETWEEN vi.dt_inicio AND COALESCE(vi.dt_fim, DATE ''9999-12-31'')
GROUP BY i.cp_id_instituicao, i.nm_instituicao, i.pais_instituicao
ORDER BY total_submissoes DESC, i.cp_id_instituicao
FETCH FIRST 30 ROWS ONLY'),
('I18', 'baseline', 5, 'SELECT s.cp_id_submissao, s.titulo_submissao,
       COUNT(DISTINCT ps.ce_pessoa) AS autores,
       COUNT(DISTINCT vi.ce_instituicao) AS instituicoes
FROM tbl_submissao s
JOIN tbl_pessoa_submissao ps ON ps.ce_submissao = s.cp_id_submissao
JOIN tbl_pessoa_instituicao vi ON vi.ce_pessoa = ps.ce_pessoa
 AND CAST(s.dt_registro AS DATE) BETWEEN vi.dt_inicio AND COALESCE(vi.dt_fim, DATE ''9999-12-31'')
GROUP BY s.cp_id_submissao, s.titulo_submissao
ORDER BY instituicoes DESC, s.cp_id_submissao
FETCH FIRST 50 ROWS ONLY'),
('I22', 'baseline', 6, 'SELECT a.tp_origem_atribuicao, a.status_aceite, COUNT(*) AS total,
       ROUND(AVG(EXTRACT(DAY FROM (a.dt_resposta - a.dt_atribuicao)) * 24
               + EXTRACT(HOUR FROM (a.dt_resposta - a.dt_atribuicao))), 1) AS horas_medias_resposta
FROM tbl_atribuicao_revisao a
JOIN tbl_submissao s ON s.cp_id_submissao = a.ce_submissao
JOIN tbl_trilha t ON t.cp_id_trilha = s.ce_trilha
WHERE a.dt_resposta IS NOT NULL
GROUP BY a.tp_origem_atribuicao, a.status_aceite
ORDER BY a.tp_origem_atribuicao, a.status_aceite'),
('I23', 'baseline', 7, 'SELECT t.nm_trilha, e.ano_edicao, a.tp_origem_atribuicao, COUNT(*) AS total
FROM tbl_atribuicao_revisao a
JOIN tbl_submissao s ON s.cp_id_submissao = a.ce_submissao
JOIN tbl_trilha t ON t.cp_id_trilha = s.ce_trilha
JOIN tbl_edicao e ON e.cp_id_edicao = t.ce_edicao
GROUP BY t.cp_id_trilha, t.nm_trilha, e.ano_edicao, a.tp_origem_atribuicao
ORDER BY t.nm_trilha, e.ano_edicao, a.tp_origem_atribuicao'),
('I24', 'baseline', 8, 'SELECT pt.nivel_expertise, COUNT(*) AS revisoes,
       ROUND(AVG((r.nota_metodologia + r.nota_originalidade + r.nota_relevancia) / 3), 2) AS nota_media
FROM tbl_imp_revisao r
JOIN tbl_atribuicao_revisao a ON a.cp_id_atribuicao = r.ce_atribuicao
JOIN tbl_submissao_topico st ON st.ce_submissao = a.ce_submissao
JOIN tbl_pessoa_topico pt ON pt.ce_pessoa = a.ce_pessoa AND pt.ce_topico = st.ce_topico
GROUP BY pt.nivel_expertise
ORDER BY pt.nivel_expertise'),
('I25', 'baseline', 9, 'SELECT a.tp_origem_atribuicao, COUNT(DISTINCT a.cp_id_atribuicao) AS atribuicoes,
       COUNT(pt.ce_topico) AS topicos_em_comum,
       ROUND(1.0 * COUNT(pt.ce_topico) / COUNT(DISTINCT a.cp_id_atribuicao), 3) AS media_topicos_em_comum
FROM tbl_atribuicao_revisao a
JOIN tbl_submissao_topico st ON st.ce_submissao = a.ce_submissao
LEFT JOIN tbl_pessoa_topico pt ON pt.ce_pessoa = a.ce_pessoa AND pt.ce_topico = st.ce_topico
GROUP BY a.tp_origem_atribuicao
ORDER BY a.tp_origem_atribuicao'),
('I29', 'baseline', 10, 'SELECT p.cp_id_pessoa, p.nm_pessoa, COUNT(vi.cp_id_vinculo) AS vinculos, COUNT(DISTINCT i.cp_id_instituicao) AS instituicoes
FROM tbl_pessoa p
JOIN tbl_pessoa_instituicao vi ON vi.ce_pessoa = p.cp_id_pessoa
JOIN tbl_instituicao i ON i.cp_id_instituicao = vi.ce_instituicao
GROUP BY p.cp_id_pessoa, p.nm_pessoa
HAVING COUNT(DISTINCT i.cp_id_instituicao) >= 3
ORDER BY vinculos DESC, p.cp_id_pessoa
FETCH FIRST 50 ROWS ONLY'),
('A01', 'baseline', 11, 'SELECT x.nm_trilha, x.cp_id_submissao, x.nota_media, x.posicao
FROM (
    SELECT t.nm_trilha, t.cp_id_trilha, s.cp_id_submissao,
           ROUND(AVG((r.nota_metodologia + r.nota_originalidade + r.nota_relevancia) / 3), 2) AS nota_media,
           RANK() OVER (PARTITION BY t.cp_id_trilha ORDER BY AVG((r.nota_metodologia + r.nota_originalidade + r.nota_relevancia) / 3) DESC) AS posicao
    FROM tbl_imp_revisao r
    JOIN tbl_atribuicao_revisao a ON a.cp_id_atribuicao = r.ce_atribuicao
    JOIN tbl_submissao s ON s.cp_id_submissao = a.ce_submissao
    JOIN tbl_trilha t ON t.cp_id_trilha = s.ce_trilha
    GROUP BY t.cp_id_trilha, t.nm_trilha, s.cp_id_submissao
) x
WHERE x.posicao <= 3
ORDER BY x.cp_id_trilha, x.posicao, x.cp_id_submissao'),
('A02', 'baseline', 12, 'WITH carga AS (
    SELECT t.cp_id_trilha, t.nm_trilha, p.cp_id_pessoa, p.nm_pessoa, COUNT(*) AS total
    FROM tbl_atribuicao_revisao a
    JOIN tbl_submissao s ON s.cp_id_submissao = a.ce_submissao
    JOIN tbl_trilha t ON t.cp_id_trilha = s.ce_trilha
    JOIN tbl_pessoa p ON p.cp_id_pessoa = a.ce_pessoa
    WHERE a.status_aceite = ''aceito''
    GROUP BY t.cp_id_trilha, t.nm_trilha, p.cp_id_pessoa, p.nm_pessoa
)
SELECT c.nm_trilha, c.nm_pessoa, c.total, ROUND(m.media_trilha, 2) AS media_trilha
FROM carga c
JOIN (SELECT k.cp_id_trilha, AVG(k.total) AS media_trilha FROM carga k GROUP BY k.cp_id_trilha) m
  ON m.cp_id_trilha = c.cp_id_trilha
WHERE c.total > m.media_trilha
ORDER BY c.total DESC, c.cp_id_pessoa
FETCH FIRST 100 ROWS ONLY'),
('A03', 'baseline', 13, 'WITH divergencia AS (
    SELECT s.cp_id_submissao, s.ce_trilha,
           MAX((r.nota_metodologia + r.nota_originalidade + r.nota_relevancia) / 3)
         - MIN((r.nota_metodologia + r.nota_originalidade + r.nota_relevancia) / 3) AS valor
    FROM tbl_submissao s
    JOIN tbl_atribuicao_revisao a ON a.ce_submissao = s.cp_id_submissao
    JOIN tbl_imp_revisao r ON r.ce_atribuicao = a.cp_id_atribuicao
    GROUP BY s.cp_id_submissao, s.ce_trilha
    HAVING COUNT(*) >= 2
)
SELECT t.nm_trilha, d.cp_id_submissao, ROUND(d.valor, 2) AS divergencia
FROM divergencia d
JOIN tbl_trilha t ON t.cp_id_trilha = d.ce_trilha
WHERE d.valor > (SELECT AVG(d2.valor) FROM divergencia d2 WHERE d2.ce_trilha = d.ce_trilha)
ORDER BY d.valor DESC, d.cp_id_submissao
FETCH FIRST 100 ROWS ONLY'),
('A06', 'baseline', 14, 'SELECT t.nm_trilha, p.nm_pessoa, s.cp_id_submissao, a.status_aceite,
       COUNT(*) OVER () AS total_ocorrencias
FROM tbl_atribuicao_revisao a
JOIN tbl_pessoa p ON p.cp_id_pessoa = a.ce_pessoa
JOIN tbl_submissao s ON s.cp_id_submissao = a.ce_submissao
JOIN tbl_trilha t ON t.cp_id_trilha = s.ce_trilha
WHERE a.status_aceite = ''aceito''
  AND EXISTS (SELECT 1 FROM tbl_conflito_interesse c
               WHERE c.ce_pessoa = a.ce_pessoa AND c.ce_submissao = a.ce_submissao AND NOT c.ind_impeditivo)
ORDER BY t.nm_trilha, s.cp_id_submissao
FETCH FIRST 100 ROWS ONLY'),
('A07', 'baseline', 15, 'SELECT t.nm_trilha, e.ano_edicao, COUNT(*) AS atribuicoes_sem_aderencia
FROM tbl_atribuicao_revisao a
JOIN tbl_submissao s ON s.cp_id_submissao = a.ce_submissao
JOIN tbl_trilha t ON t.cp_id_trilha = s.ce_trilha
JOIN tbl_edicao e ON e.cp_id_edicao = t.ce_edicao
WHERE NOT EXISTS (SELECT 1
                    FROM tbl_submissao_topico st
                    JOIN tbl_pessoa_topico pt ON pt.ce_topico = st.ce_topico
                   WHERE st.ce_submissao = a.ce_submissao AND pt.ce_pessoa = a.ce_pessoa)
GROUP BY t.cp_id_trilha, t.nm_trilha, e.ano_edicao
ORDER BY atribuicoes_sem_aderencia DESC, t.nm_trilha'),
('A11', 'baseline', 16, 'SELECT r.pais_instituicao, r.nm_instituicao, r.aceitas, r.posicao
FROM (
    SELECT i.pais_instituicao, i.nm_instituicao, COUNT(DISTINCT s.cp_id_submissao) AS aceitas,
           RANK() OVER (PARTITION BY i.pais_instituicao ORDER BY COUNT(DISTINCT s.cp_id_submissao) DESC) AS posicao
    FROM tbl_instituicao i
    JOIN tbl_pessoa_instituicao vi ON vi.ce_instituicao = i.cp_id_instituicao
    JOIN tbl_pessoa_submissao ps ON ps.ce_pessoa = vi.ce_pessoa
    JOIN tbl_submissao s ON s.cp_id_submissao = ps.ce_submissao
     AND s.status_submissao = ''aceita''
     AND CAST(s.dt_registro AS DATE) BETWEEN vi.dt_inicio AND COALESCE(vi.dt_fim, DATE ''9999-12-31'')
    GROUP BY i.cp_id_instituicao, i.pais_instituicao, i.nm_instituicao
) r
WHERE r.posicao = 1
ORDER BY r.aceitas DESC, r.pais_instituicao
FETCH FIRST 30 ROWS ONLY'),
('A13', 'baseline', 17, 'SELECT s.cp_id_submissao, d.resultado_decisao,
       SUM(CASE WHEN r.recomendacao_final = ''rejeitar'' THEN 1 ELSE 0 END) AS recomendacoes_rejeitar,
       SUM(CASE WHEN r.recomendacao_final = ''aceitar'' THEN 1 ELSE 0 END) AS recomendacoes_aceitar
FROM tbl_submissao s
JOIN tbl_imp_decisao d ON d.ce_submissao = s.cp_id_submissao
JOIN tbl_atribuicao_revisao a ON a.ce_submissao = s.cp_id_submissao
JOIN tbl_imp_revisao r ON r.ce_atribuicao = a.cp_id_atribuicao
WHERE d.resultado_decisao = ''aceita''
  AND d.dt_decisao = (SELECT MAX(d2.dt_decisao) FROM tbl_imp_decisao d2 WHERE d2.ce_submissao = s.cp_id_submissao)
GROUP BY s.cp_id_submissao, d.resultado_decisao
HAVING SUM(CASE WHEN r.recomendacao_final = ''rejeitar'' THEN 1 ELSE 0 END) >
       SUM(CASE WHEN r.recomendacao_final = ''aceitar'' THEN 1 ELSE 0 END)
ORDER BY s.cp_id_submissao'),
('A15', 'baseline', 18, 'SELECT t.nm_trilha, e.ano_edicao, COUNT(*) AS submissoes,
       ROUND(AVG(EXTRACT(DAY FROM (u.dt_decisao - u.ultima_revisao))), 1) AS dias_medios
FROM (
    SELECT s.cp_id_submissao, s.ce_trilha, MAX(r.dt_revisao) AS ultima_revisao,
           (SELECT MAX(d.dt_decisao) FROM tbl_imp_decisao d WHERE d.ce_submissao = s.cp_id_submissao) AS dt_decisao
    FROM tbl_submissao s
    JOIN tbl_atribuicao_revisao a ON a.ce_submissao = s.cp_id_submissao
    JOIN tbl_imp_revisao r ON r.ce_atribuicao = a.cp_id_atribuicao
    GROUP BY s.cp_id_submissao, s.ce_trilha
) u
JOIN tbl_trilha t ON t.cp_id_trilha = u.ce_trilha
JOIN tbl_edicao e ON e.cp_id_edicao = t.ce_edicao
WHERE u.dt_decisao IS NOT NULL
GROUP BY t.cp_id_trilha, t.nm_trilha, e.ano_edicao
ORDER BY dias_medios DESC, t.nm_trilha'),
('A16', 'baseline', 19, 'SELECT ev.sg_evento, e.ano_edicao, COUNT(DISTINCT p.cp_id_pessoa) AS autores_que_tambem_revisam
FROM tbl_pessoa p
JOIN tbl_pessoa_submissao ps ON ps.ce_pessoa = p.cp_id_pessoa
JOIN tbl_submissao s ON s.cp_id_submissao = ps.ce_submissao
JOIN tbl_trilha t ON t.cp_id_trilha = s.ce_trilha
JOIN tbl_edicao e ON e.cp_id_edicao = t.ce_edicao
JOIN tbl_evento ev ON ev.cp_id_evento = e.ce_evento
WHERE EXISTS (SELECT 1
                FROM tbl_atribuicao_revisao a
                JOIN tbl_submissao s2 ON s2.cp_id_submissao = a.ce_submissao
                JOIN tbl_trilha t2 ON t2.cp_id_trilha = s2.ce_trilha
               WHERE a.ce_pessoa = p.cp_id_pessoa AND t2.ce_edicao = t.ce_edicao AND a.status_aceite = ''aceito'')
GROUP BY ev.sg_evento, e.cp_id_edicao, e.ano_edicao
ORDER BY ev.sg_evento, e.ano_edicao'),
('A19', 'baseline', 20, 'WITH media_revisor AS (
    SELECT t.cp_id_trilha, t.nm_trilha, p.cp_id_pessoa, p.nm_pessoa, COUNT(*) AS revisoes,
           AVG((r.nota_metodologia + r.nota_originalidade + r.nota_relevancia) / 3) AS nota_media
    FROM tbl_imp_revisao r
    JOIN tbl_atribuicao_revisao a ON a.cp_id_atribuicao = r.ce_atribuicao
    JOIN tbl_submissao s ON s.cp_id_submissao = a.ce_submissao
    JOIN tbl_trilha t ON t.cp_id_trilha = s.ce_trilha
    JOIN tbl_pessoa p ON p.cp_id_pessoa = a.ce_pessoa
    GROUP BY t.cp_id_trilha, t.nm_trilha, p.cp_id_pessoa, p.nm_pessoa
    HAVING COUNT(*) >= 2
)
SELECT x.nm_trilha, x.nm_pessoa, x.revisoes, ROUND(x.nota_media, 2) AS nota_media, ROUND(x.media_trilha, 2) AS media_trilha
FROM (
    SELECT m.*, AVG(m.nota_media) OVER (PARTITION BY m.cp_id_trilha) AS media_trilha
    FROM media_revisor m
) x
WHERE x.nota_media < x.media_trilha - 1
ORDER BY x.media_trilha - x.nota_media DESC, x.cp_id_pessoa
FETCH FIRST 100 ROWS ONLY'),
('I05', 'algebra', 1, 'SELECT t.nm_trilha, e.ano_edicao, p.nm_pessoa, x.carga
FROM (
    SELECT s.ce_trilha, a.ce_pessoa, COUNT(*) AS carga
    FROM tbl_atribuicao_revisao a
    JOIN tbl_submissao s ON s.cp_id_submissao = a.ce_submissao
    WHERE a.status_aceite = ''aceito''
    GROUP BY s.ce_trilha, a.ce_pessoa
    HAVING COUNT(*) > 8
) x
JOIN tbl_trilha t ON t.cp_id_trilha = x.ce_trilha
JOIN tbl_edicao e ON e.cp_id_edicao = t.ce_edicao
JOIN tbl_pessoa p ON p.cp_id_pessoa = x.ce_pessoa
ORDER BY x.carga DESC, p.nm_pessoa'),
('I11', 'algebra', 2, 'SELECT t.nm_trilha, e.ano_edicao, x.recomendacao_final, x.total
FROM (
    SELECT s.ce_trilha, r.recomendacao_final, COUNT(*) AS total
    FROM tbl_imp_revisao r
    JOIN tbl_atribuicao_revisao a ON a.cp_id_atribuicao = r.ce_atribuicao
    JOIN tbl_submissao s ON s.cp_id_submissao = a.ce_submissao
    GROUP BY s.ce_trilha, r.recomendacao_final
) x
JOIN tbl_trilha t ON t.cp_id_trilha = x.ce_trilha
JOIN tbl_edicao e ON e.cp_id_edicao = t.ce_edicao
ORDER BY t.nm_trilha, e.ano_edicao, x.recomendacao_final'),
('I12', 'algebra', 3, 'SELECT s.cp_id_submissao, s.titulo_submissao, x.revisoes,
       ROUND(x.maxima - x.minima, 2) AS divergencia
FROM (
    SELECT a.ce_submissao, COUNT(r.cp_id_revisao) AS revisoes,
           MAX((r.nota_metodologia + r.nota_originalidade + r.nota_relevancia) / 3) AS maxima,
           MIN((r.nota_metodologia + r.nota_originalidade + r.nota_relevancia) / 3) AS minima
    FROM tbl_atribuicao_revisao a
    JOIN tbl_imp_revisao r ON r.ce_atribuicao = a.cp_id_atribuicao
    GROUP BY a.ce_submissao
    HAVING COUNT(r.cp_id_revisao) >= 2
) x
JOIN tbl_submissao s ON s.cp_id_submissao = x.ce_submissao
ORDER BY divergencia DESC, s.cp_id_submissao
FETCH FIRST 50 ROWS ONLY'),
('I17', 'algebra', 4, 'SELECT i.nm_instituicao, i.pais_instituicao, x.total_submissoes
FROM (
    SELECT vi.ce_instituicao, COUNT(DISTINCT s.cp_id_submissao) AS total_submissoes
    FROM tbl_pessoa_instituicao vi
    JOIN tbl_pessoa_submissao ps ON ps.ce_pessoa = vi.ce_pessoa
    JOIN tbl_submissao s ON s.cp_id_submissao = ps.ce_submissao
     AND CAST(s.dt_registro AS DATE) BETWEEN vi.dt_inicio AND COALESCE(vi.dt_fim, DATE ''9999-12-31'')
    GROUP BY vi.ce_instituicao
) x
JOIN tbl_instituicao i ON i.cp_id_instituicao = x.ce_instituicao
ORDER BY x.total_submissoes DESC, i.cp_id_instituicao
FETCH FIRST 30 ROWS ONLY'),
('I18', 'algebra', 5, 'SELECT s.cp_id_submissao, s.titulo_submissao, x.autores, x.instituicoes
FROM (
    SELECT ps.ce_submissao,
           COUNT(DISTINCT ps.ce_pessoa) AS autores,
           COUNT(DISTINCT vi.ce_instituicao) AS instituicoes
    FROM tbl_pessoa_submissao ps
    JOIN (SELECT cp_id_submissao, CAST(dt_registro AS DATE) AS dt FROM tbl_submissao) d
      ON d.cp_id_submissao = ps.ce_submissao
    JOIN tbl_pessoa_instituicao vi ON vi.ce_pessoa = ps.ce_pessoa
     AND d.dt BETWEEN vi.dt_inicio AND COALESCE(vi.dt_fim, DATE ''9999-12-31'')
    GROUP BY ps.ce_submissao
) x
JOIN tbl_submissao s ON s.cp_id_submissao = x.ce_submissao
ORDER BY x.instituicoes DESC, s.cp_id_submissao
FETCH FIRST 50 ROWS ONLY'),
('I22', 'algebra', 6, 'SELECT a.tp_origem_atribuicao, a.status_aceite, COUNT(*) AS total,
       ROUND(AVG(EXTRACT(DAY FROM (a.dt_resposta - a.dt_atribuicao)) * 24
               + EXTRACT(HOUR FROM (a.dt_resposta - a.dt_atribuicao))), 1) AS horas_medias_resposta
FROM tbl_atribuicao_revisao a
WHERE a.dt_resposta IS NOT NULL
GROUP BY a.tp_origem_atribuicao, a.status_aceite
ORDER BY a.tp_origem_atribuicao, a.status_aceite'),
('I23', 'algebra', 7, 'SELECT t.nm_trilha, e.ano_edicao, x.tp_origem_atribuicao, x.total
FROM (
    SELECT s.ce_trilha, a.tp_origem_atribuicao, COUNT(*) AS total
    FROM tbl_atribuicao_revisao a
    JOIN tbl_submissao s ON s.cp_id_submissao = a.ce_submissao
    GROUP BY s.ce_trilha, a.tp_origem_atribuicao
) x
JOIN tbl_trilha t ON t.cp_id_trilha = x.ce_trilha
JOIN tbl_edicao e ON e.cp_id_edicao = t.ce_edicao
ORDER BY t.nm_trilha, e.ano_edicao, x.tp_origem_atribuicao'),
('I24', 'algebra', 8, 'SELECT pt.nivel_expertise, COUNT(*) AS revisoes,
       ROUND(AVG(x.nota), 2) AS nota_media
FROM (
    SELECT a.ce_pessoa, a.ce_submissao,
           (r.nota_metodologia + r.nota_originalidade + r.nota_relevancia) / 3 AS nota
    FROM tbl_imp_revisao r
    JOIN tbl_atribuicao_revisao a ON a.cp_id_atribuicao = r.ce_atribuicao
) x
JOIN tbl_submissao_topico st ON st.ce_submissao = x.ce_submissao
JOIN tbl_pessoa_topico pt ON pt.ce_pessoa = x.ce_pessoa AND pt.ce_topico = st.ce_topico
GROUP BY pt.nivel_expertise
ORDER BY pt.nivel_expertise'),
('I25', 'algebra', 9, 'SELECT g.tp_origem_atribuicao, COUNT(*) AS atribuicoes,
       SUM(g.comuns) AS topicos_em_comum,
       ROUND(1.0 * SUM(g.comuns) / COUNT(*), 3) AS media_topicos_em_comum
FROM (
    SELECT a.cp_id_atribuicao, a.tp_origem_atribuicao, COUNT(pt.ce_topico) AS comuns
    FROM tbl_atribuicao_revisao a
    JOIN tbl_submissao_topico st ON st.ce_submissao = a.ce_submissao
    LEFT JOIN tbl_pessoa_topico pt ON pt.ce_pessoa = a.ce_pessoa AND pt.ce_topico = st.ce_topico
    GROUP BY a.cp_id_atribuicao, a.tp_origem_atribuicao
) g
GROUP BY g.tp_origem_atribuicao
ORDER BY g.tp_origem_atribuicao'),
('I29', 'algebra', 10, 'SELECT p.cp_id_pessoa, p.nm_pessoa, x.vinculos, x.instituicoes
FROM (
    SELECT vi.ce_pessoa, COUNT(*) AS vinculos, COUNT(DISTINCT vi.ce_instituicao) AS instituicoes
    FROM tbl_pessoa_instituicao vi
    GROUP BY vi.ce_pessoa
    HAVING COUNT(DISTINCT vi.ce_instituicao) >= 3
) x
JOIN tbl_pessoa p ON p.cp_id_pessoa = x.ce_pessoa
ORDER BY x.vinculos DESC, p.cp_id_pessoa
FETCH FIRST 50 ROWS ONLY'),
('A01', 'algebra', 11, 'SELECT t.nm_trilha, y.cp_id_submissao, ROUND(y.nota, 2) AS nota_media, y.posicao
FROM (
    SELECT s.ce_trilha, s.cp_id_submissao, x.nota,
           RANK() OVER (PARTITION BY s.ce_trilha ORDER BY x.nota DESC) AS posicao
    FROM (
        SELECT a.ce_submissao,
               AVG((r.nota_metodologia + r.nota_originalidade + r.nota_relevancia) / 3) AS nota
        FROM tbl_imp_revisao r
        JOIN tbl_atribuicao_revisao a ON a.cp_id_atribuicao = r.ce_atribuicao
        GROUP BY a.ce_submissao
    ) x
    JOIN tbl_submissao s ON s.cp_id_submissao = x.ce_submissao
) y
JOIN tbl_trilha t ON t.cp_id_trilha = y.ce_trilha
WHERE y.posicao <= 3
ORDER BY y.ce_trilha, y.posicao, y.cp_id_submissao'),
('A02', 'algebra', 12, 'WITH carga AS (
    SELECT s.ce_trilha, a.ce_pessoa, COUNT(*) AS total
    FROM tbl_atribuicao_revisao a
    JOIN tbl_submissao s ON s.cp_id_submissao = a.ce_submissao
    WHERE a.status_aceite = ''aceito''
    GROUP BY s.ce_trilha, a.ce_pessoa
)
SELECT t.nm_trilha, p.nm_pessoa, x.total, ROUND(x.media_trilha, 2) AS media_trilha
FROM (
    SELECT c.ce_trilha, c.ce_pessoa, c.total,
           AVG(c.total) OVER (PARTITION BY c.ce_trilha) AS media_trilha
    FROM carga c
) x
JOIN tbl_trilha t ON t.cp_id_trilha = x.ce_trilha
JOIN tbl_pessoa p ON p.cp_id_pessoa = x.ce_pessoa
WHERE x.total > x.media_trilha
ORDER BY x.total DESC, x.ce_pessoa
FETCH FIRST 100 ROWS ONLY'),
('A03', 'algebra', 13, 'WITH divergencia AS (
    SELECT s.cp_id_submissao, s.ce_trilha,
           MAX((r.nota_metodologia + r.nota_originalidade + r.nota_relevancia) / 3)
         - MIN((r.nota_metodologia + r.nota_originalidade + r.nota_relevancia) / 3) AS valor
    FROM tbl_submissao s
    JOIN tbl_atribuicao_revisao a ON a.ce_submissao = s.cp_id_submissao
    JOIN tbl_imp_revisao r ON r.ce_atribuicao = a.cp_id_atribuicao
    GROUP BY s.cp_id_submissao, s.ce_trilha
    HAVING COUNT(*) >= 2
)
SELECT t.nm_trilha, x.cp_id_submissao, ROUND(x.valor, 2) AS divergencia
FROM (
    SELECT d.cp_id_submissao, d.ce_trilha, d.valor,
           AVG(d.valor) OVER (PARTITION BY d.ce_trilha) AS media_trilha
    FROM divergencia d
) x
JOIN tbl_trilha t ON t.cp_id_trilha = x.ce_trilha
WHERE x.valor > x.media_trilha
ORDER BY x.valor DESC, x.cp_id_submissao
FETCH FIRST 100 ROWS ONLY'),
('A06', 'algebra', 14, 'SELECT t.nm_trilha, p.nm_pessoa, s.cp_id_submissao, a.status_aceite,
       COUNT(*) OVER () AS total_ocorrencias
FROM tbl_atribuicao_revisao a
JOIN (SELECT DISTINCT c.ce_pessoa, c.ce_submissao
        FROM tbl_conflito_interesse c
       WHERE NOT c.ind_impeditivo) k ON k.ce_pessoa = a.ce_pessoa AND k.ce_submissao = a.ce_submissao
JOIN tbl_pessoa p ON p.cp_id_pessoa = a.ce_pessoa
JOIN tbl_submissao s ON s.cp_id_submissao = a.ce_submissao
JOIN tbl_trilha t ON t.cp_id_trilha = s.ce_trilha
WHERE a.status_aceite = ''aceito''
ORDER BY t.nm_trilha, s.cp_id_submissao
FETCH FIRST 100 ROWS ONLY'),
('A07', 'algebra', 15, 'SELECT t.nm_trilha, e.ano_edicao, x.atribuicoes_sem_aderencia
FROM (
    SELECT s.ce_trilha, COUNT(*) AS atribuicoes_sem_aderencia
    FROM tbl_atribuicao_revisao a
    JOIN tbl_submissao s ON s.cp_id_submissao = a.ce_submissao
    WHERE NOT EXISTS (SELECT 1
                        FROM tbl_submissao_topico st
                       WHERE st.ce_submissao = a.ce_submissao
                         AND EXISTS (SELECT 1 FROM tbl_pessoa_topico pt
                                      WHERE pt.ce_pessoa = a.ce_pessoa AND pt.ce_topico = st.ce_topico))
    GROUP BY s.ce_trilha
) x
JOIN tbl_trilha t ON t.cp_id_trilha = x.ce_trilha
JOIN tbl_edicao e ON e.cp_id_edicao = t.ce_edicao
ORDER BY x.atribuicoes_sem_aderencia DESC, t.nm_trilha'),
('A11', 'algebra', 16, 'SELECT r.pais_instituicao, r.nm_instituicao, r.aceitas, r.posicao
FROM (
    SELECT i.pais_instituicao, i.nm_instituicao, x.aceitas,
           RANK() OVER (PARTITION BY i.pais_instituicao ORDER BY x.aceitas DESC) AS posicao
    FROM (
        SELECT vi.ce_instituicao, COUNT(DISTINCT sa.cp_id_submissao) AS aceitas
        FROM tbl_pessoa_instituicao vi
        JOIN tbl_pessoa_submissao ps ON ps.ce_pessoa = vi.ce_pessoa
        JOIN (SELECT cp_id_submissao, CAST(dt_registro AS DATE) AS dt
                FROM tbl_submissao
               WHERE status_submissao = ''aceita'') sa ON sa.cp_id_submissao = ps.ce_submissao
         AND sa.dt BETWEEN vi.dt_inicio AND COALESCE(vi.dt_fim, DATE ''9999-12-31'')
        GROUP BY vi.ce_instituicao
    ) x
    JOIN tbl_instituicao i ON i.cp_id_instituicao = x.ce_instituicao
) r
WHERE r.posicao = 1
ORDER BY r.aceitas DESC, r.pais_instituicao
FETCH FIRST 30 ROWS ONLY'),
('A13', 'algebra', 17, 'SELECT d.ce_submissao AS cp_id_submissao, d.resultado_decisao,
       x.recomendacoes_rejeitar, x.recomendacoes_aceitar
FROM tbl_imp_decisao d
JOIN (
    SELECT ce_submissao, MAX(dt_decisao) AS ultima
    FROM tbl_imp_decisao
    GROUP BY ce_submissao
) ud ON ud.ce_submissao = d.ce_submissao AND ud.ultima = d.dt_decisao
JOIN (
    SELECT a.ce_submissao,
           SUM(CASE WHEN r.recomendacao_final = ''rejeitar'' THEN 1 ELSE 0 END) AS recomendacoes_rejeitar,
           SUM(CASE WHEN r.recomendacao_final = ''aceitar'' THEN 1 ELSE 0 END) AS recomendacoes_aceitar
    FROM tbl_atribuicao_revisao a
    JOIN tbl_imp_revisao r ON r.ce_atribuicao = a.cp_id_atribuicao
    GROUP BY a.ce_submissao
    HAVING SUM(CASE WHEN r.recomendacao_final = ''rejeitar'' THEN 1 ELSE 0 END) >
           SUM(CASE WHEN r.recomendacao_final = ''aceitar'' THEN 1 ELSE 0 END)
) x ON x.ce_submissao = d.ce_submissao
WHERE d.resultado_decisao = ''aceita''
ORDER BY d.ce_submissao'),
('A15', 'algebra', 18, 'SELECT t.nm_trilha, e.ano_edicao, COUNT(*) AS submissoes,
       ROUND(AVG(EXTRACT(DAY FROM (d.ultima_decisao - u.ultima_revisao))), 1) AS dias_medios
FROM (
    SELECT a.ce_submissao, MAX(r.dt_revisao) AS ultima_revisao
    FROM tbl_atribuicao_revisao a
    JOIN tbl_imp_revisao r ON r.ce_atribuicao = a.cp_id_atribuicao
    GROUP BY a.ce_submissao
) u
JOIN (
    SELECT ce_submissao, MAX(dt_decisao) AS ultima_decisao
    FROM tbl_imp_decisao
    GROUP BY ce_submissao
) d ON d.ce_submissao = u.ce_submissao
JOIN tbl_submissao s ON s.cp_id_submissao = u.ce_submissao
JOIN tbl_trilha t ON t.cp_id_trilha = s.ce_trilha
JOIN tbl_edicao e ON e.cp_id_edicao = t.ce_edicao
GROUP BY t.cp_id_trilha, t.nm_trilha, e.ano_edicao
ORDER BY dias_medios DESC, t.nm_trilha'),
('A16', 'algebra', 19, 'SELECT ev.sg_evento, e.ano_edicao, COUNT(DISTINCT ps.ce_pessoa) AS autores_que_tambem_revisam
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
    WHERE a.status_aceite = ''aceito''
) rv ON rv.ce_pessoa = ps.ce_pessoa AND rv.ce_edicao = t.ce_edicao
GROUP BY ev.sg_evento, e.cp_id_edicao, e.ano_edicao
ORDER BY ev.sg_evento, e.ano_edicao'),
('A19', 'algebra', 20, 'WITH media_revisor AS (
    SELECT s.ce_trilha, a.ce_pessoa, COUNT(*) AS revisoes,
           AVG((r.nota_metodologia + r.nota_originalidade + r.nota_relevancia) / 3) AS nota_media
    FROM tbl_imp_revisao r
    JOIN tbl_atribuicao_revisao a ON a.cp_id_atribuicao = r.ce_atribuicao
    JOIN tbl_submissao s ON s.cp_id_submissao = a.ce_submissao
    GROUP BY s.ce_trilha, a.ce_pessoa
    HAVING COUNT(*) >= 2
)
SELECT t.nm_trilha, p.nm_pessoa, x.revisoes, ROUND(x.nota_media, 2) AS nota_media, ROUND(x.media_trilha, 2) AS media_trilha
FROM (
    SELECT m.ce_trilha, m.ce_pessoa, m.revisoes, m.nota_media,
           AVG(m.nota_media) OVER (PARTITION BY m.ce_trilha) AS media_trilha
    FROM media_revisor m
) x
JOIN tbl_trilha t ON t.cp_id_trilha = x.ce_trilha
JOIN tbl_pessoa p ON p.cp_id_pessoa = x.ce_pessoa
WHERE x.nota_media < x.media_trilha - 1
ORDER BY x.media_trilha - x.nota_media DESC, x.ce_pessoa
FETCH FIRST 100 ROWS ONLY');

INSERT INTO tbl_imp_plano_indice (cd_plano, nr_ordem, ds_criar, ds_remover)
VALUES
('p1_indices_fk', 1, 'CREATE INDEX idx_pessoa_instituicao_instituicao ON tbl_pessoa_instituicao (ce_instituicao)', 'DROP INDEX idx_pessoa_instituicao_instituicao'),
('p1_indices_fk', 2, 'CREATE INDEX idx_edicao_evento ON tbl_edicao (ce_evento)', 'DROP INDEX idx_edicao_evento'),
('p1_indices_fk', 3, 'CREATE INDEX idx_trilha_edicao ON tbl_trilha (ce_edicao)', 'DROP INDEX idx_trilha_edicao'),
('p1_indices_fk', 4, 'CREATE INDEX idx_trilha_coordenador ON tbl_trilha (ce_coordenador)', 'DROP INDEX idx_trilha_coordenador'),
('p1_indices_fk', 5, 'CREATE INDEX idx_submissao_trilha ON tbl_submissao (ce_trilha)', 'DROP INDEX idx_submissao_trilha'),
('p1_indices_fk', 6, 'CREATE INDEX idx_submissao_topico_topico ON tbl_submissao_topico (ce_topico)', 'DROP INDEX idx_submissao_topico_topico'),
('p1_indices_fk', 7, 'CREATE INDEX idx_pessoa_topico_topico ON tbl_pessoa_topico (ce_topico)', 'DROP INDEX idx_pessoa_topico_topico'),
('p1_indices_fk', 8, 'CREATE INDEX idx_atribuicao_submissao ON tbl_atribuicao_revisao (ce_submissao)', 'DROP INDEX idx_atribuicao_submissao'),
('p1_indices_fk', 9, 'CREATE INDEX idx_conflito_submissao ON tbl_conflito_interesse (ce_submissao)', 'DROP INDEX idx_conflito_submissao'),
('p1_indices_fk', 10, 'CREATE INDEX idx_decisao_responsavel ON tbl_imp_decisao (ce_responsavel)', 'DROP INDEX idx_decisao_responsavel'),
('p2_indices_compostos', 1, 'CREATE INDEX idx_p2_atrib_status_sub_pessoa ON tbl_atribuicao_revisao (status_aceite, ce_submissao, ce_pessoa)', 'DROP INDEX idx_p2_atrib_status_sub_pessoa'),
('p2_indices_compostos', 2, 'CREATE INDEX idx_p2_atrib_sub_pessoa ON tbl_atribuicao_revisao (ce_submissao, ce_pessoa)', 'DROP INDEX idx_p2_atrib_sub_pessoa'),
('p2_indices_compostos', 3, 'CREATE INDEX idx_p2_subtopico_topico_sub ON tbl_submissao_topico (ce_topico, ce_submissao)', 'DROP INDEX idx_p2_subtopico_topico_sub'),
('p2_indices_compostos', 4, 'CREATE INDEX idx_p2_pessoatopico_topico_pessoa ON tbl_pessoa_topico (ce_topico, ce_pessoa)', 'DROP INDEX idx_p2_pessoatopico_topico_pessoa'),
('p2_indices_compostos', 5, 'CREATE INDEX idx_p2_conflito_sub_pessoa ON tbl_conflito_interesse (ce_submissao, ce_pessoa)', 'DROP INDEX idx_p2_conflito_sub_pessoa'),
('p2_indices_compostos', 6, 'CREATE INDEX idx_p2_submissao_status_trilha ON tbl_submissao (status_submissao, ce_trilha)', 'DROP INDEX idx_p2_submissao_status_trilha'),
('p2_indices_compostos', 7, 'CREATE INDEX idx_p2_pessoainst_pessoa_datas ON tbl_pessoa_instituicao (ce_pessoa, dt_inicio, dt_fim)', 'DROP INDEX idx_p2_pessoainst_pessoa_datas'),
('p2_indices_compostos', 8, 'CREATE INDEX idx_p2_decisao_resultado_sub ON tbl_imp_decisao (resultado_decisao, ce_submissao, dt_decisao)', 'DROP INDEX idx_p2_decisao_resultado_sub'),
('p3_indices_cobertura', 1, 'CREATE INDEX idx_p3_atrib_cob ON tbl_atribuicao_revisao (ce_submissao, cp_id_atribuicao, ce_pessoa, status_aceite, tp_origem_atribuicao, dt_atribuicao, dt_resposta)', 'DROP INDEX idx_p3_atrib_cob'),
('p3_indices_cobertura', 2, 'CREATE INDEX idx_p3_revisao_cob ON tbl_imp_revisao (ce_atribuicao, nota_metodologia, nota_originalidade, nota_relevancia, recomendacao_final, dt_revisao)', 'DROP INDEX idx_p3_revisao_cob'),
('p3_indices_cobertura', 3, 'CREATE INDEX idx_p3_submissao_cob ON tbl_submissao (cp_id_submissao, ce_trilha, status_submissao, dt_registro)', 'DROP INDEX idx_p3_submissao_cob'),
('p3_indices_cobertura', 4, 'CREATE INDEX idx_p3_pessoainst_cob ON tbl_pessoa_instituicao (ce_pessoa, dt_inicio, dt_fim, ce_instituicao)', 'DROP INDEX idx_p3_pessoainst_cob'),
('p3_indices_cobertura', 5, 'CREATE INDEX idx_p3_pessoatopico_cob ON tbl_pessoa_topico (ce_pessoa, ce_topico, nivel_expertise)', 'DROP INDEX idx_p3_pessoatopico_cob'),
('p3_indices_cobertura', 6, 'CREATE INDEX idx_p3_decisao_cob ON tbl_imp_decisao (ce_submissao, dt_decisao, resultado_decisao)', 'DROP INDEX idx_p3_decisao_cob');
