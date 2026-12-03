import csv
import re
from pathlib import Path

RAIZ = Path(__file__).resolve().parent.parent
SAIDA = RAIZ / "relatorio" / "marco-2" / "main.tex"
MODELO = RAIZ / "tools" / "relatorio_template.tex"

SELECIONADAS_I = ["I05", "I11", "I12", "I17", "I18", "I22", "I23", "I24", "I25", "I29"]
SELECIONADAS_A = ["A01", "A02", "A03", "A06", "A07", "A11", "A13", "A15", "A16", "A19"]

ALGEBRA = {
    "I05": ("Agrega por (trilha, revisor) sobre atribuição e submissão e aplica o HAVING antes de juntar trilha, edição e pessoa.", "A, B"),
    "I11": ("Agrega por trilha antes de juntar trilha e edição, reduzindo as linhas que entram nos joins.", "A, B"),
    "I12": ("Agrupa por submissão direto sobre atribuição e revisão e junta tbl_submissao só no final.", "A, D"),
    "I17": ("Agrega por instituição sobre vínculo, autoria e submissão e junta tbl_instituicao depois da agregação.", "A, B"),
    "I18": ("Pré-agrega autores e instituições por submissão e projeta só a data de registro antes do join por período.", "A, B"),
    "I22": ("Remove os joins com tbl_submissao e tbl_trilha, que não filtram nem projetam colunas (FK obrigatória).", "D"),
    "I23": ("Agrega por trilha e origem antes de juntar trilha e edição.", "A, B"),
    "I24": ("Calcula a nota média da revisão numa derivada que projeta só pessoa, submissão e nota.", "B"),
    "I25": ("Conta tópicos em comum por atribuição numa derivada e agrega por origem sobre o resultado.", "A"),
    "I29": ("Agrega vínculos por pessoa sobre tbl_pessoa_instituicao e elimina o join com tbl_instituicao, que não contribui.", "A, D"),
    "A01": ("Calcula a nota média por submissão antes de juntar submissão e trilha. O ranking roda sobre a derivada.", "A, B"),
    "A02": ("Carga por (trilha, revisor) só com identificadores. AVG() OVER substitui o join da CTE com a própria agregação.", "D, F"),
    "A03": ("AVG() OVER por trilha substitui a subconsulta correlacionada sobre a CTE.", "F"),
    "A06": ("Conflitos não impeditivos viram um conjunto DISTINCT já filtrado, unido por join (semi-join) no lugar do EXISTS correlacionado.", "C, E"),
    "A07": ("EXISTS aninhado para a aderência temática, e agregação por trilha antes de juntar trilha e edição.", "A, D, E"),
    "A11": ("Filtra status aceita e projeta a data numa derivada. Agrega por instituição antes de juntar tbl_instituicao e ranquear.", "A, B, C"),
    "A13": ("Decisão vigente por join com a derivada MAX(dt_decisao) e recomendações agregadas por submissão antes do join.", "A, E"),
    "A15": ("Última revisão e última decisão em duas agregações independentes unidas por join, sem subconsulta escalar correlacionada.", "A, E"),
    "A16": ("Pares distintos (revisor, edição) formam um semi-join materializado no lugar do EXISTS correlacionado por autor.", "E"),
    "A19": ("Agrupa por (trilha, revisor) sem juntar tbl_trilha e tbl_pessoa. Os nomes entram só depois da janela.", "A, D, F"),
}

INDICES = {
    "I05": ("idx_atrib_status_sub_pessoa", "Filtro por status aceito e agrupamento por revisor."),
    "I11": ("nenhum dedicado", "Agregação varre tbl_imp_revisao inteira. Só valem os índices de FK do DDL."),
    "I12": ("nenhum dedicado", "Agregação sobre todas as revisões."),
    "I17": ("idx_pessoainst_pessoa_inst", "Join de vínculo por pessoa e período."),
    "I18": ("idx_pessoainst_pessoa_inst", "Join de vínculo por pessoa e período."),
    "I22": ("nenhum dedicado", "O filtro dt_resposta IS NOT NULL seleciona quase todas as linhas."),
    "I23": ("nenhum dedicado", "Agregação sobre todas as atribuições."),
    "I24": ("idx_subtopico_topico_sub, idx_pessoatopico_topico_pessoa", "Join por (pessoa, tópico) e por tópico."),
    "I25": ("idx_atrib_pessoa_sub, idx_subtopico_topico_sub, idx_pessoatopico_topico_pessoa", "Join atribuição, tópico da submissão e expertise do revisor."),
    "I29": ("idx_pessoainst_pessoa_inst", "Agregação por pessoa coberta pelo índice."),
    "A01": ("nenhum dedicado", "Agregação sobre todas as revisões."),
    "A02": ("idx_atrib_status_sub_pessoa", "Filtro por status e agrupamento por revisor."),
    "A03": ("nenhum dedicado", "Agregação sobre todas as revisões."),
    "A06": ("idx_conflito_pessoa_sub, idx_atrib_status_sub_pessoa", "Busca do conflito por (pessoa, submissão)."),
    "A07": ("idx_atrib_pessoa_sub, idx_subtopico_topico_sub, idx_pessoatopico_topico_pessoa", "Verificação de tópico em comum por atribuição."),
    "A11": ("idx_submissao_status_trilha, idx_pessoainst_pessoa_inst", "Filtro por status aceita e join de vínculo por período."),
    "A13": ("idx_decisao_sub_data", "Última decisão por submissão."),
    "A15": ("idx_decisao_sub_data", "Última decisão por submissão."),
    "A16": ("idx_atrib_status_sub_pessoa", "Revisores aceitos por pessoa e submissão."),
    "A19": ("nenhum dedicado", "Agregação sobre todas as revisões."),
}


def esc(t):
    t = t.replace("\\", "\\textbackslash{}")
    for a, b in (("&", "\\&"), ("%", "\\%"), ("$", "\\$"), ("#", "\\#"), ("_", "\\_"), ("{", "\\{"), ("}", "\\}")):
        t = t.replace(a, b)
    return t


def md(t):
    partes = t.split("`")
    saida = []
    for i, p in enumerate(partes):
        saida.append("\\tb{" + esc(p) + "}" if i % 2 == 1 else esc(p))
    return "".join(saida)


def virg(x, casas=2):
    return f"{float(x):.{casas}f}".replace(".", ",")


def ler_catalogo():
    dados = {}
    for linha in (RAIZ / "docs" / "catalogo_consultas.md").read_text(encoding="utf-8").splitlines():
        m = re.match(r"^\|\s*([IA]\d\d)\s*\|(.*)\|\s*$", linha)
        if m:
            c = [x.strip() for x in m.group(2).split("|")]
            dados[m.group(1)] = dict(obj=c[0], tab=c[1], rec=c[2], rf=c[3], just=c[4])
    return dados


def ler_resumo():
    with open(RAIZ / "docs" / "resultados" / "resumo.csv", encoding="utf-8-sig") as f:
        return {r["Id"]: r for r in csv.DictReader(f)}


def linhas_catalogo(cat, prefixo):
    saida = []
    for k in sorted(cat):
        if k.startswith(prefixo):
            c = cat[k]
            saida.append(f"{k} & {md(c['obj'])} & {c['tab']} & {md(c['rec'])} & {md(c['rf'])} & {md(c['just'])} \\\\")
    return "\n".join(saida)


def linhas_selecao(cat, res, ids):
    saida = []
    for k in ids:
        c = cat[k]
        base = float(res[k]["BaseMs"])
        if base >= 3.5:
            crit = f"Tempo médio de {virg(base, 1)} ms, acima de 3,5 ms. {c['rf'].split(',')[0]}."
        else:
            crit = f"Requisito nuclear ({c['rf'].split(',')[0]}), tempo de {virg(base, 1)} ms."
        saida.append(f"{k} & {md(crit)} & {c['tab']} tab.; {md(c['rec'])} & {virg(base, 3)} \\\\")
    return "\n".join(saida)


def linhas_algebra(ids):
    return "\n".join(f"{k} & {md(ALGEBRA[k][0])} & {ALGEBRA[k][1]} \\\\" for k in ids)


def linhas_indices(ids):
    saida = []
    for k in ids:
        nomes, motivo = INDICES[k]
        if nomes.startswith("nenhum"):
            n = esc(nomes)
        else:
            n = ", ".join("\\tb{" + esc(x.strip()) + "}" for x in nomes.split(","))
        saida.append(f"{k} & {n} & {esc(motivo)} \\\\")
    return "\n".join(saida)


def tabela_tempos(res, ids):
    saida = []
    for k in ids:
        r = res[k]
        saida.append(f"{k} & {virg(r['BaseMs'], 3)} & {virg(r['p1_algebra_Ms'], 3)} & {virg(r['p2_indices_Ms'], 3)} & {virg(r['p3_algebra_indices_Ms'], 3)} \\\\")
    return "\n".join(saida)


def tabela_speedup(res, ids):
    saida = []
    for k in ids:
        r = res[k]
        def c(p):
            return f"${virg(r[p + '_Speedup'])}\\pm {virg(r[p + '_DP'])}$"
        saida.append(f"{k} & {c('p1_algebra')} & {c('p2_indices')} & {c('p3_algebra_indices')} \\\\")
    return "\n".join(saida)


def estatisticas(res, ids):
    out = {}
    for nome, p in (("ALG", "p1_algebra"), ("IDX", "p2_indices"), ("AMB", "p3_algebra_indices")):
        v = [float(res[k][p + "_Speedup"]) for k in ids]
        out[nome + "_MEDIA"] = virg(sum(v) / len(v))
        out[nome + "_MELHORES"] = str(sum(1 for x in v if x > 1.05))
        out[nome + "_PIORES"] = str(sum(1 for x in v if x < 0.95))
        out[nome + "_MAX"] = virg(max(v))
    return out


def listagem(texto):
    return "\\begin{lstlisting}\n" + texto.strip() + "\n\\end{lstlisting}"


def sql_consultas():
    blocos = (RAIZ / "sql" / "consultas.sql").read_text(encoding="utf-8").strip().split(";\n\n")
    saida = []
    for i, b in enumerate(blocos):
        k = f"I{i + 1:02d}" if i < 30 else f"A{i - 29:02d}"
        saida.append("\\paragraph{" + k + "}\n" + listagem(b.strip().rstrip(";") + ";"))
    return "\n".join(saida)


def sql_algebra(ids):
    saida = []
    for k in ids:
        t = (RAIZ / "sql" / "otimizacao" / "algebra" / f"{k}.sql").read_text(encoding="utf-8")
        saida.append("\\paragraph{" + k + "}\n" + listagem(t))
    return "\n".join(saida)


def main():
    cat = ler_catalogo()
    res = ler_resumo()
    ids = SELECIONADAS_I + SELECIONADAS_A
    texto = MODELO.read_text(encoding="utf-8")
    trocas = {
        "CAT_I": linhas_catalogo(cat, "I"),
        "CAT_A": linhas_catalogo(cat, "A"),
        "SEL_I": linhas_selecao(cat, res, SELECIONADAS_I),
        "SEL_A": linhas_selecao(cat, res, SELECIONADAS_A),
        "ALG_I": linhas_algebra(SELECIONADAS_I),
        "ALG_A": linhas_algebra(SELECIONADAS_A),
        "IDX_I": linhas_indices(SELECIONADAS_I),
        "IDX_A": linhas_indices(SELECIONADAS_A),
        "TEMPOS_I": tabela_tempos(res, SELECIONADAS_I),
        "TEMPOS_A": tabela_tempos(res, SELECIONADAS_A),
        "SPEED_I": tabela_speedup(res, SELECIONADAS_I),
        "SPEED_A": tabela_speedup(res, SELECIONADAS_A),
        "SQL_DDL": listagem((RAIZ / "sql" / "DDL_schema.sql").read_text(encoding="utf-8")),
        "SQL_CONSULTAS": sql_consultas(),
        "SQL_ALGEBRA": sql_algebra(ids),
        "SQL_INDICES": listagem((RAIZ / "sql" / "otimizacao" / "indices_criar.sql").read_text(encoding="utf-8")),
    }
    trocas.update(estatisticas(res, ids))
    for k, v in trocas.items():
        texto = texto.replace("%%" + k + "%%", v)
    SAIDA.write_text(texto, encoding="utf-8", newline="\n")
    sobras = re.findall(r"%%[A-Z_]+%%", texto)
    print("sobras:", sobras)


main()
