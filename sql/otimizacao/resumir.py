"""Calcula o speedup médio e o desvio padrão de cada plano em relação ao baseline.

Uso: python3 sql/otimizacao/resumir.py [pasta_dos_resultados]

Ferramenta opcional, fora do banco: o cálculo oficial é medicao_resumo.sql,
em SQL padrão. Lê <pasta>/p0_baseline.csv e os demais <pasta>/p*.csv
exportados de tbl_imp_medicao. O speedup da execução i é S_i = t_base_i / t_plano_i;
reporta-se a média e o desvio padrão amostral dos N valores de S_i.
Grava <pasta>/resumo.csv e imprime uma tabela.
"""
import csv
import statistics
import sys
from pathlib import Path

PASTA = Path(sys.argv[1] if len(sys.argv) > 1 else Path(__file__).parent / "../../docs/resultados")
PLANOS = ["p1_indices_fk", "p2_indices_compostos", "p3_indices_cobertura", "pa_algebra"]


def ler(nome):
    tempos = {}
    with open(PASTA / f"{nome}.csv", newline="", encoding="utf-8-sig") as f:
        for linha in csv.DictReader(f):
            tempos.setdefault(linha["Id"], []).append(float(linha["Ms"]))
    return tempos


base = ler("p0_baseline")
planos = {p: ler(p) for p in PLANOS}
cab = ["Id", "BaseMs"] + [f"{p}_{c}" for p in PLANOS for c in ("Ms", "Speedup", "DP")]
linhas = []
for q, tb in base.items():
    linha = [q, f"{statistics.mean(tb):.3f}"]
    for p in PLANOS:
        tp = planos[p][q]
        s = [b / t for b, t in zip(tb, tp)]
        linha += [f"{statistics.mean(tp):.3f}", f"{statistics.mean(s):.2f}", f"{statistics.stdev(s):.2f}"]
    linhas.append(linha)

with open(PASTA / "resumo.csv", "w", newline="", encoding="utf-8") as f:
    w = csv.writer(f, quoting=csv.QUOTE_ALL)
    w.writerow(cab)
    w.writerows(linhas)

print("Id    base_ms  " + "  ".join(f"{p[:6]:>13}" for p in PLANOS))
for l in linhas:
    print(f"{l[0]:5} {float(l[1]):8.3f}  " + "  ".join(f"{l[3 + 3 * i]:>6}±{l[4 + 3 * i]:<6}" for i in range(len(PLANOS))))
print("média " + " " * 9 + "  ".join(
    f"{statistics.mean(float(l[3 + 3 * i]) for l in linhas):>13.2f}" for i in range(len(PLANOS))))
