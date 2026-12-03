# Catálogo das consultas (Marco 2)

Arquivo: `sql/consultas.sql`. A ordem das consultas no arquivo é a ordem deste catálogo: I01 a I30 (intermediárias) e A01 a A20 (avançadas).

Conferência automática: `tools/verificar_consultas.py`. As colunas **Tab.** e **Recursos** vêm dela.

RF42-xiv (aceitos sem versão final) está fora do escopo, porque versões do manuscrito foram excluídas.

## Intermediárias (30)

| ID | Objetivo | Tab. | Recursos | RF | Justificativa |
|---|---|:-:|---|---|---|
| I01 | Submissões registradas por evento, edição e trilha | 4 | JOIN, GROUP BY, COUNT | RF1, RF2, RF6, RF42-i | Indicador básico de volume por trilha. Usa `LEFT JOIN` para listar trilhas sem submissão. |
| I02 | Registradas versus dentro do prazo de submissão da trilha | 3 | JOIN, GROUP BY, COUNT | RF6, RF37, RF42-i | Compara o registro com as datas da trilha. Mostra o controle de prazo. |
| I03 | Tópicos com mais submissões | 3 | JOIN, GROUP BY, COUNT | RF9, RF42-ii | Mostra quais tópicos concentram trabalhos em cada trilha. |
| I04 | Revisores com mais atribuições aceitas | 3 | JOIN, GROUP BY, COUNT | RF15, RF17, RF42-iii | Distribuição de trabalhos entre revisores. |
| I05 | Revisores com mais de 8 submissões aceitas na trilha | 5 | JOIN, GROUP BY, COUNT | RF17, RF42-iv | Detecta carga acima do limite desejado pela coordenação. |
| I06 | Submissões com menos revisores aceitos que o desejado | 3 | JOIN, GROUP BY, COUNT | RF13, RF15, RF42-v | Compara a carga real com `nr_revisores_desejado` da trilha. |
| I07 | Revisões aceitas e ainda não entregues, por trilha | 5 | JOIN, GROUP BY, COUNT | RF25, RF42-vi | Revisões pendentes. `LEFT JOIN` com `IS NULL`. |
| I08 | Revisores com revisões entregues mais de 21 dias após aceitar | 3 | JOIN, GROUP BY, COUNT | RF25, RF37, RF42-vi | Revisões atrasadas. O limite de 21 dias é uma premissa do grupo. |
| I09 | Tópicos com menos especialistas (expertise 4 ou 5) | 3 | JOIN, GROUP BY, COUNT | RF10, RF42-vii | Cobertura temática do comitê. |
| I10 | Conflitos por origem e motivo, com total impeditivo | 3 | JOIN, GROUP BY, COUNT | RF18, RF19, RF42-viii | Conflitos detectados e sua origem. |
| I11 | Recomendações dos revisores por trilha | 5 | JOIN, GROUP BY, COUNT | RF26, RF42-ix | Distribuição de aceitar, ressalvas e rejeitar. |
| I12 | Submissões com maior divergência entre notas dos revisores | 3 | JOIN, GROUP BY, COUNT | RF25, RF42-x | Amplitude (máxima menos mínima) da nota média de cada revisão. |
| I13 | Taxa de aceitação por trilha | 4 | JOIN, GROUP BY, COUNT | RF31, RF42-xi | Considera só submissões decididas. |
| I14 | Taxa de aceitação por tópico | 3 | JOIN, GROUP BY, COUNT | RF9, RF31, RF42-xii | Agrupa pelo nome do tópico, que se repete entre trilhas. |
| I15 | Submissões por idioma e ano | 3 | JOIN, GROUP BY, COUNT | RF6, RF42-xiii | Evolução temporal das submissões. |
| I16 | Autores com 3 ou mais submissões | 3 | JOIN, GROUP BY, COUNT | RF7, RF42-xv | Autores com múltiplas submissões. |
| I17 | Instituições com mais submissões na data de registro | 4 | JOIN, GROUP BY, COUNT | RF5, RF42-xv | Usa o vínculo vigente na data, e não a instituição atual (resposta ao feedback sobre histórico). |
| I18 | Autores e instituições distintas por submissão | 3 | JOIN, GROUP BY, COUNT | RF5, RF7 | Resolve a pergunta da seção 1.5 do caso sobre qual instituição vale em cada edição. |
| I19 | Ranking de carga de revisão dentro de cada trilha | 5 | JOIN, GROUP BY, WINDOW, COUNT | RF17, RF42-iii | `RANK()` particionado por trilha. |
| I20 | Ranking das submissões por nota média dentro da trilha | 4 | JOIN, GROUP BY, WINDOW | RF25, RF26 | Apoia a decisão da coordenação sem substituí-la. |
| I21 | Revisores que mais recusaram convites | 4 | JOIN, GROUP BY, COUNT | RF15 | Estado da atribuição (`recusado`). |
| I22 | Tempo médio de resposta ao convite por origem e estado | 3 | JOIN, GROUP BY, COUNT | RF15, RF16 | Compara origem manual, automática e importada. |
| I23 | Atribuições por origem em cada trilha | 4 | JOIN, GROUP BY, COUNT | RF16 | Distingue como cada atribuição foi feita. |
| I24 | Nota média por nível de expertise do revisor | 4 | JOIN, GROUP BY, COUNT | RF10, RF25 | Avalia se a expertise declarada se reflete nas notas. |
| I25 | Tópicos em comum entre revisor e submissão, por origem da atribuição | 3 | JOIN, GROUP BY, COUNT | RF10, RF15 | Mede a aderência temática por tipo de origem. |
| I26 | Coordenadores de trilha e volume de submissões | 4 | JOIN, GROUP BY, COUNT | RF2, RF4 | Papel contextual de coordenador. |
| I27 | Conflitos impeditivos vigentes por trilha | 4 | JOIN, GROUP BY, COUNT | RF18, RF20, RF42-viii | Considera `dt_fim` nulo ou futuro. |
| I28 | Conflitos por motivo e situação temporal | 3 | JOIN, GROUP BY, COUNT | RF20 | Sem prazo, temporário vigente e temporário expirado. |
| I29 | Pessoas com 3 ou mais instituições ao longo do tempo | 3 | JOIN, GROUP BY, COUNT | RF5 | Histórico de vínculos. |
| I30 | Decisões por coordenador e resultado | 4 | JOIN, GROUP BY, COUNT | RF4, RF31 | Responsável e resultado de cada decisão. |

## Avançadas (20)

| ID | Objetivo | Tab. | Recursos | RF | Justificativa |
|---|---|:-:|---|---|---|
| A01 | 3 melhores submissões por nota média em cada trilha | 4 | JOIN, GROUP BY, WINDOW, SUBCONSULTA | RF25, RF26 | Filtra o `RANK()` em tabela derivada. |
| A02 | Revisores com carga acima da média da própria trilha | 4 | JOIN, GROUP BY, COUNT, SUBCONSULTA | RF17, RF42-iv | CTE que alimenta duas agregações. |
| A03 | Submissões com divergência maior que a média da trilha | 4 | JOIN, GROUP BY, COUNT, SUBCONSULTA | RF25, RF42-x | Subconsulta correlacionada sobre a CTE. |
| A04 | Submissões em revisão com menos revisores aceitos que o desejado | 5 | JOIN, COUNT, SUBCONSULTA | RF13, RF42-v | Subconsultas correlacionadas de contagem. |
| A05 | Revisores com revisões aceitas e não entregues | 4 | JOIN, GROUP BY, COUNT, SUBCONSULTA | RF25, RF42-vi | `NOT EXISTS` sobre `tbl_imp_revisao`. |
| A06 | Atribuições aceitas com conflito não impeditivo registrado | 5 | JOIN, WINDOW, COUNT, SUBCONSULTA | RF18, RF19 | Conflito sinalizado, mas não bloqueante. `COUNT() OVER` dá o total. |
| A07 | Atribuições sem nenhum tópico em comum, por trilha | 6 | JOIN, GROUP BY, COUNT, SUBCONSULTA | RF10, RF15 | Mostra atribuições sem aderência temática. |
| A08 | Trilhas com taxa de aceitação acima da taxa global | 3 | JOIN, GROUP BY, COUNT, SUBCONSULTA | RF42-xi | Compara cada trilha com a média geral. |
| A09 | Tópicos com taxa de aceitação acima da global | 4 | JOIN, GROUP BY, COUNT, SUBCONSULTA | RF42-xii | `HAVING` com subconsulta escalar. |
| A10 | Submissões por mês e acumulado no ano | 3 | JOIN, GROUP BY, WINDOW, COUNT | RF42-xiii | Soma acumulada com `SUM(COUNT(*)) OVER`. |
| A11 | Instituição líder em aceitas por país | 4 | JOIN, GROUP BY, WINDOW, COUNT, SUBCONSULTA | RF5, RF42-xv | `RANK()` por país e vínculo vigente na data. |
| A12 | Autores com 3 ou mais submissões e quantas foram aceitas | 3 | JOIN, GROUP BY, COUNT, SUBCONSULTA | RF7, RF42-xv | `IN` com subconsulta agregada. |
| A13 | Aceitas cuja maioria das recomendações foi rejeitar | 4 | JOIN, GROUP BY, SUBCONSULTA | RF26, RF31 | A decisão não é derivada das notas. A decisão vigente é a mais recente. |
| A14 | Histórico de decisões com a decisão anterior | 3 | JOIN, GROUP BY, WINDOW, COUNT, SUBCONSULTA | RF32 | `LAG()` sobre submissões com mais de uma decisão. |
| A15 | Dias entre a última revisão e a decisão, por trilha | 6 | JOIN, GROUP BY, COUNT, SUBCONSULTA | RF31, RF37 | Tabela derivada com subconsulta escalar. |
| A16 | Autores que também revisam na mesma edição | 7 | JOIN, GROUP BY, COUNT, SUBCONSULTA | RF3, RF4 | Mostra a mesma pessoa em papéis diferentes na edição. |
| A17 | Autores revisando a própria submissão (deve retornar 0) | 5 | JOIN, GROUP BY, COUNT, SUBCONSULTA | RF18, RF44 | Auditoria do problema apontado no feedback. |
| A18 | Tópicos sem nenhum revisor com expertise 5 | 4 | JOIN, GROUP BY, COUNT, SUBCONSULTA | RF10, RF42-vii | Lacuna de cobertura temática do comitê. |
| A19 | Revisores mais rigorosos que a média da trilha | 5 | JOIN, GROUP BY, WINDOW, COUNT, SUBCONSULTA | RF25 | Usa `AVG() OVER` por trilha sobre uma CTE. |
| A20 | Atribuições com mesma instituição do autor e sem conflito registrado (deve retornar 0) | 7 | JOIN, GROUP BY, COUNT, SUBCONSULTA | RF5, RF18, RF19 | Auditoria da regra de conflito institucional (RF20 temporal). |

A17 e A20 retornam zero linhas nos dados atuais, por serem auditorias de integridade. Elas valem como consultas, mas não são boas candidatas à otimização.
