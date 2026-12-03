SELECT ev.sg_evento, e.ano_edicao, t.nm_trilha, COUNT(s.cp_id_submissao) AS total_submissoes
FROM tbl_trilha t
JOIN tbl_edicao e ON e.cp_id_edicao = t.ce_edicao
JOIN tbl_evento ev ON ev.cp_id_evento = e.ce_evento
LEFT JOIN tbl_submissao s ON s.ce_trilha = t.cp_id_trilha
GROUP BY ev.sg_evento, e.ano_edicao, t.cp_id_trilha, t.nm_trilha
ORDER BY ev.sg_evento, e.ano_edicao, t.nm_trilha;

SELECT t.cp_id_trilha, t.nm_trilha, e.ano_edicao,
       COUNT(s.cp_id_submissao) AS registradas,
       SUM(CASE WHEN CAST(s.dt_registro AS DATE) BETWEEN t.dt_inicio_submissao AND t.dt_fim_submissao THEN 1 ELSE 0 END) AS dentro_do_prazo
FROM tbl_trilha t
JOIN tbl_edicao e ON e.cp_id_edicao = t.ce_edicao
JOIN tbl_submissao s ON s.ce_trilha = t.cp_id_trilha
GROUP BY t.cp_id_trilha, t.nm_trilha, e.ano_edicao
ORDER BY e.ano_edicao, t.nm_trilha;

SELECT tp.cp_id_topico, tp.nm_topico, t.nm_trilha, COUNT(st.ce_submissao) AS total_submissoes
FROM tbl_topico tp
JOIN tbl_trilha t ON t.cp_id_trilha = tp.ce_trilha
LEFT JOIN tbl_submissao_topico st ON st.ce_topico = tp.cp_id_topico
GROUP BY tp.cp_id_topico, tp.nm_topico, t.nm_trilha
ORDER BY total_submissoes DESC, tp.cp_id_topico
FETCH FIRST 50 ROWS ONLY;

SELECT p.cp_id_pessoa, p.nm_pessoa, COUNT(a.cp_id_atribuicao) AS total_aceitas
FROM tbl_pessoa p
JOIN tbl_atribuicao_revisao a ON a.ce_pessoa = p.cp_id_pessoa
JOIN tbl_submissao s ON s.cp_id_submissao = a.ce_submissao
WHERE a.status_aceite = 'aceito'
GROUP BY p.cp_id_pessoa, p.nm_pessoa
ORDER BY total_aceitas DESC, p.cp_id_pessoa
FETCH FIRST 50 ROWS ONLY;

SELECT t.nm_trilha, e.ano_edicao, p.nm_pessoa, COUNT(*) AS carga
FROM tbl_atribuicao_revisao a
JOIN tbl_submissao s ON s.cp_id_submissao = a.ce_submissao
JOIN tbl_trilha t ON t.cp_id_trilha = s.ce_trilha
JOIN tbl_edicao e ON e.cp_id_edicao = t.ce_edicao
JOIN tbl_pessoa p ON p.cp_id_pessoa = a.ce_pessoa
WHERE a.status_aceite = 'aceito'
GROUP BY t.cp_id_trilha, t.nm_trilha, e.ano_edicao, p.cp_id_pessoa, p.nm_pessoa
HAVING COUNT(*) > 8
ORDER BY carga DESC, p.nm_pessoa;

SELECT s.cp_id_submissao, t.nm_trilha, t.nr_revisores_desejado, COUNT(a.cp_id_atribuicao) AS revisores_aceitos
FROM tbl_submissao s
JOIN tbl_trilha t ON t.cp_id_trilha = s.ce_trilha
LEFT JOIN tbl_atribuicao_revisao a ON a.ce_submissao = s.cp_id_submissao AND a.status_aceite = 'aceito'
GROUP BY s.cp_id_submissao, t.nm_trilha, t.nr_revisores_desejado
HAVING COUNT(a.cp_id_atribuicao) < t.nr_revisores_desejado
ORDER BY t.nm_trilha, s.cp_id_submissao;

SELECT t.nm_trilha, e.ano_edicao, COUNT(*) AS revisoes_pendentes
FROM tbl_atribuicao_revisao a
JOIN tbl_submissao s ON s.cp_id_submissao = a.ce_submissao
JOIN tbl_trilha t ON t.cp_id_trilha = s.ce_trilha
JOIN tbl_edicao e ON e.cp_id_edicao = t.ce_edicao
LEFT JOIN tbl_imp_revisao r ON r.ce_atribuicao = a.cp_id_atribuicao
WHERE a.status_aceite = 'aceito' AND r.cp_id_revisao IS NULL
GROUP BY t.cp_id_trilha, t.nm_trilha, e.ano_edicao
ORDER BY revisoes_pendentes DESC, t.nm_trilha;

SELECT p.cp_id_pessoa, p.nm_pessoa, COUNT(*) AS revisoes_atrasadas
FROM tbl_imp_revisao r
JOIN tbl_atribuicao_revisao a ON a.cp_id_atribuicao = r.ce_atribuicao
JOIN tbl_pessoa p ON p.cp_id_pessoa = a.ce_pessoa
WHERE EXTRACT(DAY FROM (r.dt_revisao - a.dt_resposta)) > 21
GROUP BY p.cp_id_pessoa, p.nm_pessoa
ORDER BY revisoes_atrasadas DESC, p.cp_id_pessoa
FETCH FIRST 50 ROWS ONLY;

SELECT t.nm_trilha, tp.nm_topico, COUNT(pt.ce_pessoa) AS especialistas
FROM tbl_topico tp
JOIN tbl_trilha t ON t.cp_id_trilha = tp.ce_trilha
LEFT JOIN tbl_pessoa_topico pt ON pt.ce_topico = tp.cp_id_topico AND pt.nivel_expertise >= 4
GROUP BY t.cp_id_trilha, t.nm_trilha, tp.cp_id_topico, tp.nm_topico
ORDER BY especialistas, t.nm_trilha, tp.nm_topico
FETCH FIRST 50 ROWS ONLY;

SELECT c.tp_origem_conflito, c.tp_motivo_conflito, COUNT(*) AS total,
       SUM(CASE WHEN c.ind_impeditivo THEN 1 ELSE 0 END) AS impeditivos
FROM tbl_conflito_interesse c
JOIN tbl_submissao s ON s.cp_id_submissao = c.ce_submissao
JOIN tbl_trilha t ON t.cp_id_trilha = s.ce_trilha
GROUP BY c.tp_origem_conflito, c.tp_motivo_conflito
ORDER BY total DESC;

SELECT t.nm_trilha, e.ano_edicao, r.recomendacao_final, COUNT(*) AS total
FROM tbl_imp_revisao r
JOIN tbl_atribuicao_revisao a ON a.cp_id_atribuicao = r.ce_atribuicao
JOIN tbl_submissao s ON s.cp_id_submissao = a.ce_submissao
JOIN tbl_trilha t ON t.cp_id_trilha = s.ce_trilha
JOIN tbl_edicao e ON e.cp_id_edicao = t.ce_edicao
GROUP BY t.cp_id_trilha, t.nm_trilha, e.ano_edicao, r.recomendacao_final
ORDER BY t.nm_trilha, e.ano_edicao, r.recomendacao_final;

SELECT s.cp_id_submissao, s.titulo_submissao, COUNT(r.cp_id_revisao) AS revisoes,
       ROUND(MAX((r.nota_metodologia + r.nota_originalidade + r.nota_relevancia) / 3)
           - MIN((r.nota_metodologia + r.nota_originalidade + r.nota_relevancia) / 3), 2) AS divergencia
FROM tbl_submissao s
JOIN tbl_atribuicao_revisao a ON a.ce_submissao = s.cp_id_submissao
JOIN tbl_imp_revisao r ON r.ce_atribuicao = a.cp_id_atribuicao
GROUP BY s.cp_id_submissao, s.titulo_submissao
HAVING COUNT(r.cp_id_revisao) >= 2
ORDER BY divergencia DESC, s.cp_id_submissao
FETCH FIRST 50 ROWS ONLY;

SELECT ev.sg_evento, t.nm_trilha, e.ano_edicao, COUNT(*) AS decididas,
       SUM(CASE WHEN s.status_submissao = 'aceita' THEN 1 ELSE 0 END) AS aceitas,
       ROUND(100.0 * SUM(CASE WHEN s.status_submissao = 'aceita' THEN 1 ELSE 0 END) / COUNT(*), 2) AS taxa_aceitacao
FROM tbl_submissao s
JOIN tbl_trilha t ON t.cp_id_trilha = s.ce_trilha
JOIN tbl_edicao e ON e.cp_id_edicao = t.ce_edicao
JOIN tbl_evento ev ON ev.cp_id_evento = e.ce_evento
WHERE s.status_submissao IN ('aceita', 'rejeitada')
GROUP BY ev.sg_evento, t.cp_id_trilha, t.nm_trilha, e.ano_edicao
ORDER BY taxa_aceitacao DESC, ev.sg_evento, t.nm_trilha;

SELECT tp.nm_topico, COUNT(*) AS decididas,
       ROUND(100.0 * SUM(CASE WHEN s.status_submissao = 'aceita' THEN 1 ELSE 0 END) / COUNT(*), 2) AS taxa_aceitacao
FROM tbl_topico tp
JOIN tbl_submissao_topico st ON st.ce_topico = tp.cp_id_topico
JOIN tbl_submissao s ON s.cp_id_submissao = st.ce_submissao
WHERE s.status_submissao IN ('aceita', 'rejeitada')
GROUP BY tp.nm_topico
ORDER BY taxa_aceitacao DESC, tp.nm_topico;

SELECT e.ano_edicao, s.idioma_submissao, COUNT(*) AS total
FROM tbl_submissao s
JOIN tbl_trilha t ON t.cp_id_trilha = s.ce_trilha
JOIN tbl_edicao e ON e.cp_id_edicao = t.ce_edicao
GROUP BY e.ano_edicao, s.idioma_submissao
ORDER BY e.ano_edicao, total DESC;

SELECT p.cp_id_pessoa, p.nm_pessoa, p.pais_pessoa, COUNT(ps.ce_submissao) AS total_submissoes
FROM tbl_pessoa p
JOIN tbl_pessoa_submissao ps ON ps.ce_pessoa = p.cp_id_pessoa
JOIN tbl_submissao s ON s.cp_id_submissao = ps.ce_submissao
GROUP BY p.cp_id_pessoa, p.nm_pessoa, p.pais_pessoa
HAVING COUNT(ps.ce_submissao) >= 3
ORDER BY total_submissoes DESC, p.cp_id_pessoa
FETCH FIRST 50 ROWS ONLY;

SELECT i.nm_instituicao, i.pais_instituicao, COUNT(DISTINCT s.cp_id_submissao) AS total_submissoes
FROM tbl_instituicao i
JOIN tbl_pessoa_instituicao vi ON vi.ce_instituicao = i.cp_id_instituicao
JOIN tbl_pessoa_submissao ps ON ps.ce_pessoa = vi.ce_pessoa
JOIN tbl_submissao s ON s.cp_id_submissao = ps.ce_submissao
 AND CAST(s.dt_registro AS DATE) BETWEEN vi.dt_inicio AND COALESCE(vi.dt_fim, DATE '9999-12-31')
GROUP BY i.cp_id_instituicao, i.nm_instituicao, i.pais_instituicao
ORDER BY total_submissoes DESC, i.cp_id_instituicao
FETCH FIRST 30 ROWS ONLY;

SELECT s.cp_id_submissao, s.titulo_submissao,
       COUNT(DISTINCT ps.ce_pessoa) AS autores,
       COUNT(DISTINCT vi.ce_instituicao) AS instituicoes
FROM tbl_submissao s
JOIN tbl_pessoa_submissao ps ON ps.ce_submissao = s.cp_id_submissao
JOIN tbl_pessoa_instituicao vi ON vi.ce_pessoa = ps.ce_pessoa
 AND CAST(s.dt_registro AS DATE) BETWEEN vi.dt_inicio AND COALESCE(vi.dt_fim, DATE '9999-12-31')
GROUP BY s.cp_id_submissao, s.titulo_submissao
ORDER BY instituicoes DESC, s.cp_id_submissao
FETCH FIRST 50 ROWS ONLY;

SELECT t.nm_trilha, e.ano_edicao, p.nm_pessoa, COUNT(*) AS carga,
       RANK() OVER (PARTITION BY t.cp_id_trilha ORDER BY COUNT(*) DESC) AS posicao
FROM tbl_atribuicao_revisao a
JOIN tbl_submissao s ON s.cp_id_submissao = a.ce_submissao
JOIN tbl_trilha t ON t.cp_id_trilha = s.ce_trilha
JOIN tbl_edicao e ON e.cp_id_edicao = t.ce_edicao
JOIN tbl_pessoa p ON p.cp_id_pessoa = a.ce_pessoa
WHERE a.status_aceite = 'aceito'
GROUP BY t.cp_id_trilha, t.nm_trilha, e.ano_edicao, p.cp_id_pessoa, p.nm_pessoa
ORDER BY t.cp_id_trilha, posicao, p.cp_id_pessoa
FETCH FIRST 100 ROWS ONLY;

SELECT t.nm_trilha, s.cp_id_submissao,
       ROUND(AVG((r.nota_metodologia + r.nota_originalidade + r.nota_relevancia) / 3), 2) AS nota_media,
       RANK() OVER (PARTITION BY t.cp_id_trilha ORDER BY AVG((r.nota_metodologia + r.nota_originalidade + r.nota_relevancia) / 3) DESC) AS posicao
FROM tbl_imp_revisao r
JOIN tbl_atribuicao_revisao a ON a.cp_id_atribuicao = r.ce_atribuicao
JOIN tbl_submissao s ON s.cp_id_submissao = a.ce_submissao
JOIN tbl_trilha t ON t.cp_id_trilha = s.ce_trilha
GROUP BY t.cp_id_trilha, t.nm_trilha, s.cp_id_submissao
ORDER BY t.cp_id_trilha, posicao, s.cp_id_submissao
FETCH FIRST 100 ROWS ONLY;

SELECT p.cp_id_pessoa, p.nm_pessoa, COUNT(*) AS recusas, COUNT(DISTINCT t.cp_id_trilha) AS trilhas
FROM tbl_atribuicao_revisao a
JOIN tbl_pessoa p ON p.cp_id_pessoa = a.ce_pessoa
JOIN tbl_submissao s ON s.cp_id_submissao = a.ce_submissao
JOIN tbl_trilha t ON t.cp_id_trilha = s.ce_trilha
WHERE a.status_aceite = 'recusado'
GROUP BY p.cp_id_pessoa, p.nm_pessoa
HAVING COUNT(*) >= 2
ORDER BY recusas DESC, p.cp_id_pessoa
FETCH FIRST 50 ROWS ONLY;

SELECT a.tp_origem_atribuicao, a.status_aceite, COUNT(*) AS total,
       ROUND(AVG(EXTRACT(DAY FROM (a.dt_resposta - a.dt_atribuicao)) * 24
               + EXTRACT(HOUR FROM (a.dt_resposta - a.dt_atribuicao))), 1) AS horas_medias_resposta
FROM tbl_atribuicao_revisao a
JOIN tbl_submissao s ON s.cp_id_submissao = a.ce_submissao
JOIN tbl_trilha t ON t.cp_id_trilha = s.ce_trilha
WHERE a.dt_resposta IS NOT NULL
GROUP BY a.tp_origem_atribuicao, a.status_aceite
ORDER BY a.tp_origem_atribuicao, a.status_aceite;

SELECT t.nm_trilha, e.ano_edicao, a.tp_origem_atribuicao, COUNT(*) AS total
FROM tbl_atribuicao_revisao a
JOIN tbl_submissao s ON s.cp_id_submissao = a.ce_submissao
JOIN tbl_trilha t ON t.cp_id_trilha = s.ce_trilha
JOIN tbl_edicao e ON e.cp_id_edicao = t.ce_edicao
GROUP BY t.cp_id_trilha, t.nm_trilha, e.ano_edicao, a.tp_origem_atribuicao
ORDER BY t.nm_trilha, e.ano_edicao, a.tp_origem_atribuicao;

SELECT pt.nivel_expertise, COUNT(*) AS revisoes,
       ROUND(AVG((r.nota_metodologia + r.nota_originalidade + r.nota_relevancia) / 3), 2) AS nota_media
FROM tbl_imp_revisao r
JOIN tbl_atribuicao_revisao a ON a.cp_id_atribuicao = r.ce_atribuicao
JOIN tbl_submissao_topico st ON st.ce_submissao = a.ce_submissao
JOIN tbl_pessoa_topico pt ON pt.ce_pessoa = a.ce_pessoa AND pt.ce_topico = st.ce_topico
GROUP BY pt.nivel_expertise
ORDER BY pt.nivel_expertise;

SELECT a.tp_origem_atribuicao, COUNT(DISTINCT a.cp_id_atribuicao) AS atribuicoes,
       COUNT(pt.ce_topico) AS topicos_em_comum,
       ROUND(1.0 * COUNT(pt.ce_topico) / COUNT(DISTINCT a.cp_id_atribuicao), 3) AS media_topicos_em_comum
FROM tbl_atribuicao_revisao a
JOIN tbl_submissao_topico st ON st.ce_submissao = a.ce_submissao
LEFT JOIN tbl_pessoa_topico pt ON pt.ce_pessoa = a.ce_pessoa AND pt.ce_topico = st.ce_topico
GROUP BY a.tp_origem_atribuicao
ORDER BY a.tp_origem_atribuicao;

SELECT p.cp_id_pessoa, p.nm_pessoa, COUNT(DISTINCT t.cp_id_trilha) AS trilhas, COUNT(s.cp_id_submissao) AS submissoes
FROM tbl_pessoa p
JOIN tbl_trilha t ON t.ce_coordenador = p.cp_id_pessoa
JOIN tbl_edicao e ON e.cp_id_edicao = t.ce_edicao
LEFT JOIN tbl_submissao s ON s.ce_trilha = t.cp_id_trilha
GROUP BY p.cp_id_pessoa, p.nm_pessoa
ORDER BY submissoes DESC, p.cp_id_pessoa
FETCH FIRST 30 ROWS ONLY;

SELECT t.nm_trilha, e.ano_edicao, COUNT(*) AS conflitos_vigentes
FROM tbl_conflito_interesse c
JOIN tbl_submissao s ON s.cp_id_submissao = c.ce_submissao
JOIN tbl_trilha t ON t.cp_id_trilha = s.ce_trilha
JOIN tbl_edicao e ON e.cp_id_edicao = t.ce_edicao
WHERE c.ind_impeditivo AND (c.dt_fim IS NULL OR c.dt_fim >= CURRENT_DATE)
GROUP BY t.cp_id_trilha, t.nm_trilha, e.ano_edicao
ORDER BY conflitos_vigentes DESC, t.nm_trilha;

SELECT c.tp_motivo_conflito,
       CASE WHEN c.dt_fim IS NULL THEN 'sem_prazo'
            WHEN c.dt_fim >= CURRENT_DATE THEN 'temporario_vigente'
            ELSE 'temporario_expirado' END AS situacao,
       COUNT(*) AS total
FROM tbl_conflito_interesse c
JOIN tbl_submissao s ON s.cp_id_submissao = c.ce_submissao
JOIN tbl_trilha t ON t.cp_id_trilha = s.ce_trilha
GROUP BY c.tp_motivo_conflito,
         CASE WHEN c.dt_fim IS NULL THEN 'sem_prazo'
              WHEN c.dt_fim >= CURRENT_DATE THEN 'temporario_vigente'
              ELSE 'temporario_expirado' END
ORDER BY c.tp_motivo_conflito, situacao;

SELECT p.cp_id_pessoa, p.nm_pessoa, COUNT(vi.cp_id_vinculo) AS vinculos, COUNT(DISTINCT i.cp_id_instituicao) AS instituicoes
FROM tbl_pessoa p
JOIN tbl_pessoa_instituicao vi ON vi.ce_pessoa = p.cp_id_pessoa
JOIN tbl_instituicao i ON i.cp_id_instituicao = vi.ce_instituicao
GROUP BY p.cp_id_pessoa, p.nm_pessoa
HAVING COUNT(DISTINCT i.cp_id_instituicao) >= 3
ORDER BY vinculos DESC, p.cp_id_pessoa
FETCH FIRST 50 ROWS ONLY;

SELECT p.nm_pessoa AS coordenador, d.resultado_decisao, COUNT(*) AS total
FROM tbl_imp_decisao d
JOIN tbl_pessoa p ON p.cp_id_pessoa = d.ce_responsavel
JOIN tbl_submissao s ON s.cp_id_submissao = d.ce_submissao
JOIN tbl_trilha t ON t.cp_id_trilha = s.ce_trilha
GROUP BY p.cp_id_pessoa, p.nm_pessoa, d.resultado_decisao
ORDER BY total DESC, p.cp_id_pessoa, d.resultado_decisao
FETCH FIRST 50 ROWS ONLY;

SELECT x.nm_trilha, x.cp_id_submissao, x.nota_media, x.posicao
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
ORDER BY x.cp_id_trilha, x.posicao, x.cp_id_submissao;

WITH carga AS (
    SELECT t.cp_id_trilha, t.nm_trilha, p.cp_id_pessoa, p.nm_pessoa, COUNT(*) AS total
    FROM tbl_atribuicao_revisao a
    JOIN tbl_submissao s ON s.cp_id_submissao = a.ce_submissao
    JOIN tbl_trilha t ON t.cp_id_trilha = s.ce_trilha
    JOIN tbl_pessoa p ON p.cp_id_pessoa = a.ce_pessoa
    WHERE a.status_aceite = 'aceito'
    GROUP BY t.cp_id_trilha, t.nm_trilha, p.cp_id_pessoa, p.nm_pessoa
)
SELECT c.nm_trilha, c.nm_pessoa, c.total, ROUND(m.media_trilha, 2) AS media_trilha
FROM carga c
JOIN (SELECT k.cp_id_trilha, AVG(k.total) AS media_trilha FROM carga k GROUP BY k.cp_id_trilha) m
  ON m.cp_id_trilha = c.cp_id_trilha
WHERE c.total > m.media_trilha
ORDER BY c.total DESC, c.cp_id_pessoa
FETCH FIRST 100 ROWS ONLY;

WITH divergencia AS (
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
FETCH FIRST 100 ROWS ONLY;

SELECT s.cp_id_submissao, t.nm_trilha, t.nr_revisores_desejado,
       (SELECT COUNT(*) FROM tbl_atribuicao_revisao a
         WHERE a.ce_submissao = s.cp_id_submissao AND a.status_aceite = 'aceito') AS revisores_aceitos,
       (SELECT COUNT(*) FROM tbl_imp_revisao r
          JOIN tbl_atribuicao_revisao a2 ON a2.cp_id_atribuicao = r.ce_atribuicao
         WHERE a2.ce_submissao = s.cp_id_submissao) AS revisoes_entregues
FROM tbl_submissao s
JOIN tbl_trilha t ON t.cp_id_trilha = s.ce_trilha
JOIN tbl_edicao e ON e.cp_id_edicao = t.ce_edicao
WHERE s.status_submissao = 'em_revisao'
  AND (SELECT COUNT(*) FROM tbl_atribuicao_revisao a3
        WHERE a3.ce_submissao = s.cp_id_submissao AND a3.status_aceite = 'aceito') < t.nr_revisores_desejado
ORDER BY t.nm_trilha, s.cp_id_submissao;

SELECT p.cp_id_pessoa, p.nm_pessoa, COUNT(*) AS aceitas_sem_revisao
FROM tbl_pessoa p
JOIN tbl_atribuicao_revisao a ON a.ce_pessoa = p.cp_id_pessoa
JOIN tbl_submissao s ON s.cp_id_submissao = a.ce_submissao
WHERE a.status_aceite = 'aceito'
  AND NOT EXISTS (SELECT 1 FROM tbl_imp_revisao r WHERE r.ce_atribuicao = a.cp_id_atribuicao)
GROUP BY p.cp_id_pessoa, p.nm_pessoa
ORDER BY aceitas_sem_revisao DESC, p.cp_id_pessoa
FETCH FIRST 50 ROWS ONLY;

SELECT t.nm_trilha, p.nm_pessoa, s.cp_id_submissao, a.status_aceite,
       COUNT(*) OVER () AS total_ocorrencias
FROM tbl_atribuicao_revisao a
JOIN tbl_pessoa p ON p.cp_id_pessoa = a.ce_pessoa
JOIN tbl_submissao s ON s.cp_id_submissao = a.ce_submissao
JOIN tbl_trilha t ON t.cp_id_trilha = s.ce_trilha
WHERE a.status_aceite = 'aceito'
  AND EXISTS (SELECT 1 FROM tbl_conflito_interesse c
               WHERE c.ce_pessoa = a.ce_pessoa AND c.ce_submissao = a.ce_submissao AND NOT c.ind_impeditivo)
ORDER BY t.nm_trilha, s.cp_id_submissao
FETCH FIRST 100 ROWS ONLY;

SELECT t.nm_trilha, e.ano_edicao, COUNT(*) AS atribuicoes_sem_aderencia
FROM tbl_atribuicao_revisao a
JOIN tbl_submissao s ON s.cp_id_submissao = a.ce_submissao
JOIN tbl_trilha t ON t.cp_id_trilha = s.ce_trilha
JOIN tbl_edicao e ON e.cp_id_edicao = t.ce_edicao
WHERE NOT EXISTS (SELECT 1
                    FROM tbl_submissao_topico st
                    JOIN tbl_pessoa_topico pt ON pt.ce_topico = st.ce_topico
                   WHERE st.ce_submissao = a.ce_submissao AND pt.ce_pessoa = a.ce_pessoa)
GROUP BY t.cp_id_trilha, t.nm_trilha, e.ano_edicao
ORDER BY atribuicoes_sem_aderencia DESC, t.nm_trilha;

SELECT t.nm_trilha, e.ano_edicao,
       ROUND(100.0 * SUM(CASE WHEN s.status_submissao = 'aceita' THEN 1 ELSE 0 END) / COUNT(*), 2) AS taxa_trilha
FROM tbl_submissao s
JOIN tbl_trilha t ON t.cp_id_trilha = s.ce_trilha
JOIN tbl_edicao e ON e.cp_id_edicao = t.ce_edicao
WHERE s.status_submissao IN ('aceita', 'rejeitada')
GROUP BY t.cp_id_trilha, t.nm_trilha, e.ano_edicao
HAVING 100.0 * SUM(CASE WHEN s.status_submissao = 'aceita' THEN 1 ELSE 0 END) / COUNT(*) >
       (SELECT 100.0 * SUM(CASE WHEN g.status_submissao = 'aceita' THEN 1 ELSE 0 END) / COUNT(*)
          FROM tbl_submissao g WHERE g.status_submissao IN ('aceita', 'rejeitada'))
ORDER BY taxa_trilha DESC, t.nm_trilha;

SELECT tp.nm_topico, COUNT(*) AS decididas,
       ROUND(100.0 * SUM(CASE WHEN s.status_submissao = 'aceita' THEN 1 ELSE 0 END) / COUNT(*), 2) AS taxa_aceitacao
FROM tbl_topico tp
JOIN tbl_submissao_topico st ON st.ce_topico = tp.cp_id_topico
JOIN tbl_submissao s ON s.cp_id_submissao = st.ce_submissao
JOIN tbl_trilha t ON t.cp_id_trilha = s.ce_trilha
WHERE s.status_submissao IN ('aceita', 'rejeitada')
GROUP BY tp.nm_topico
HAVING 100.0 * SUM(CASE WHEN s.status_submissao = 'aceita' THEN 1 ELSE 0 END) / COUNT(*) >
       (SELECT 100.0 * SUM(CASE WHEN g.status_submissao = 'aceita' THEN 1 ELSE 0 END) / COUNT(*)
          FROM tbl_submissao g WHERE g.status_submissao IN ('aceita', 'rejeitada'))
ORDER BY taxa_aceitacao DESC, tp.nm_topico;

SELECT e.ano_edicao, EXTRACT(MONTH FROM s.dt_registro) AS mes, COUNT(*) AS no_mes,
       SUM(COUNT(*)) OVER (PARTITION BY e.ano_edicao ORDER BY EXTRACT(MONTH FROM s.dt_registro)) AS acumulado
FROM tbl_submissao s
JOIN tbl_trilha t ON t.cp_id_trilha = s.ce_trilha
JOIN tbl_edicao e ON e.cp_id_edicao = t.ce_edicao
GROUP BY e.ano_edicao, EXTRACT(MONTH FROM s.dt_registro)
ORDER BY e.ano_edicao, mes;

SELECT r.pais_instituicao, r.nm_instituicao, r.aceitas, r.posicao
FROM (
    SELECT i.pais_instituicao, i.nm_instituicao, COUNT(DISTINCT s.cp_id_submissao) AS aceitas,
           RANK() OVER (PARTITION BY i.pais_instituicao ORDER BY COUNT(DISTINCT s.cp_id_submissao) DESC) AS posicao
    FROM tbl_instituicao i
    JOIN tbl_pessoa_instituicao vi ON vi.ce_instituicao = i.cp_id_instituicao
    JOIN tbl_pessoa_submissao ps ON ps.ce_pessoa = vi.ce_pessoa
    JOIN tbl_submissao s ON s.cp_id_submissao = ps.ce_submissao
     AND s.status_submissao = 'aceita'
     AND CAST(s.dt_registro AS DATE) BETWEEN vi.dt_inicio AND COALESCE(vi.dt_fim, DATE '9999-12-31')
    GROUP BY i.cp_id_instituicao, i.pais_instituicao, i.nm_instituicao
) r
WHERE r.posicao = 1
ORDER BY r.aceitas DESC, r.pais_instituicao
FETCH FIRST 30 ROWS ONLY;

SELECT p.cp_id_pessoa, p.nm_pessoa, COUNT(*) AS submissoes,
       SUM(CASE WHEN s.status_submissao = 'aceita' THEN 1 ELSE 0 END) AS aceitas
FROM tbl_pessoa p
JOIN tbl_pessoa_submissao ps ON ps.ce_pessoa = p.cp_id_pessoa
JOIN tbl_submissao s ON s.cp_id_submissao = ps.ce_submissao
WHERE p.cp_id_pessoa IN (SELECT ps2.ce_pessoa FROM tbl_pessoa_submissao ps2
                          GROUP BY ps2.ce_pessoa HAVING COUNT(*) >= 3)
GROUP BY p.cp_id_pessoa, p.nm_pessoa
ORDER BY aceitas DESC, submissoes DESC, p.cp_id_pessoa
FETCH FIRST 50 ROWS ONLY;

SELECT s.cp_id_submissao, d.resultado_decisao,
       SUM(CASE WHEN r.recomendacao_final = 'rejeitar' THEN 1 ELSE 0 END) AS recomendacoes_rejeitar,
       SUM(CASE WHEN r.recomendacao_final = 'aceitar' THEN 1 ELSE 0 END) AS recomendacoes_aceitar
FROM tbl_submissao s
JOIN tbl_imp_decisao d ON d.ce_submissao = s.cp_id_submissao
JOIN tbl_atribuicao_revisao a ON a.ce_submissao = s.cp_id_submissao
JOIN tbl_imp_revisao r ON r.ce_atribuicao = a.cp_id_atribuicao
WHERE d.resultado_decisao = 'aceita'
  AND d.dt_decisao = (SELECT MAX(d2.dt_decisao) FROM tbl_imp_decisao d2 WHERE d2.ce_submissao = s.cp_id_submissao)
GROUP BY s.cp_id_submissao, d.resultado_decisao
HAVING SUM(CASE WHEN r.recomendacao_final = 'rejeitar' THEN 1 ELSE 0 END) >
       SUM(CASE WHEN r.recomendacao_final = 'aceitar' THEN 1 ELSE 0 END)
ORDER BY s.cp_id_submissao;

SELECT d.ce_submissao, d.dt_decisao, d.resultado_decisao,
       LAG(d.resultado_decisao) OVER (PARTITION BY d.ce_submissao ORDER BY d.dt_decisao) AS decisao_anterior,
       p.nm_pessoa AS responsavel
FROM tbl_imp_decisao d
JOIN tbl_pessoa p ON p.cp_id_pessoa = d.ce_responsavel
JOIN tbl_submissao s ON s.cp_id_submissao = d.ce_submissao
WHERE d.ce_submissao IN (SELECT d2.ce_submissao FROM tbl_imp_decisao d2
                          GROUP BY d2.ce_submissao HAVING COUNT(*) > 1)
ORDER BY d.ce_submissao, d.dt_decisao
FETCH FIRST 100 ROWS ONLY;

SELECT t.nm_trilha, e.ano_edicao, COUNT(*) AS submissoes,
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
ORDER BY dias_medios DESC, t.nm_trilha;

SELECT ev.sg_evento, e.ano_edicao, COUNT(DISTINCT p.cp_id_pessoa) AS autores_que_tambem_revisam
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
               WHERE a.ce_pessoa = p.cp_id_pessoa AND t2.ce_edicao = t.ce_edicao AND a.status_aceite = 'aceito')
GROUP BY ev.sg_evento, e.cp_id_edicao, e.ano_edicao
ORDER BY ev.sg_evento, e.ano_edicao;

SELECT t.nm_trilha, e.ano_edicao, COUNT(*) AS autores_revisando_propria_submissao
FROM tbl_atribuicao_revisao a
JOIN tbl_submissao s ON s.cp_id_submissao = a.ce_submissao
JOIN tbl_trilha t ON t.cp_id_trilha = s.ce_trilha
JOIN tbl_edicao e ON e.cp_id_edicao = t.ce_edicao
WHERE EXISTS (SELECT 1 FROM tbl_pessoa_submissao ps
               WHERE ps.ce_submissao = a.ce_submissao AND ps.ce_pessoa = a.ce_pessoa)
GROUP BY t.cp_id_trilha, t.nm_trilha, e.ano_edicao
ORDER BY autores_revisando_propria_submissao DESC, t.nm_trilha;

SELECT t.nm_trilha, tp.nm_topico, COUNT(st.ce_submissao) AS submissoes
FROM tbl_topico tp
JOIN tbl_trilha t ON t.cp_id_trilha = tp.ce_trilha
LEFT JOIN tbl_submissao_topico st ON st.ce_topico = tp.cp_id_topico
WHERE NOT EXISTS (SELECT 1 FROM tbl_pessoa_topico pt
                   WHERE pt.ce_topico = tp.cp_id_topico AND pt.nivel_expertise = 5)
GROUP BY t.cp_id_trilha, t.nm_trilha, tp.cp_id_topico, tp.nm_topico
ORDER BY submissoes DESC, t.nm_trilha, tp.nm_topico;

WITH media_revisor AS (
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
FETCH FIRST 100 ROWS ONLY;

SELECT t.nm_trilha, e.ano_edicao, COUNT(DISTINCT a.cp_id_atribuicao) AS atribuicoes_sem_conflito_registrado
FROM tbl_atribuicao_revisao a
JOIN tbl_submissao s ON s.cp_id_submissao = a.ce_submissao
JOIN tbl_trilha t ON t.cp_id_trilha = s.ce_trilha
JOIN tbl_edicao e ON e.cp_id_edicao = t.ce_edicao
JOIN tbl_pessoa_submissao ps ON ps.ce_submissao = s.cp_id_submissao
JOIN tbl_pessoa_instituicao va ON va.ce_pessoa = a.ce_pessoa
 AND CAST(s.dt_registro AS DATE) BETWEEN va.dt_inicio AND COALESCE(va.dt_fim, DATE '9999-12-31')
JOIN tbl_pessoa_instituicao vb ON vb.ce_pessoa = ps.ce_pessoa AND vb.ce_instituicao = va.ce_instituicao
 AND CAST(s.dt_registro AS DATE) BETWEEN vb.dt_inicio AND COALESCE(vb.dt_fim, DATE '9999-12-31')
WHERE NOT EXISTS (SELECT 1 FROM tbl_conflito_interesse c
                   WHERE c.ce_pessoa = a.ce_pessoa AND c.ce_submissao = a.ce_submissao
                     AND c.tp_motivo_conflito = 'vinculo_institucional')
GROUP BY t.cp_id_trilha, t.nm_trilha, e.ano_edicao
ORDER BY atribuicoes_sem_conflito_registrado DESC, t.nm_trilha;
