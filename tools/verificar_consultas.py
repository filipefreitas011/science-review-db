import os
import re
import subprocess
import sys
import time

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PSQL = r'C:\Program Files\PostgreSQL\18\bin\psql.exe'
ARGS = ['-U', 'postgres', '-h', 'localhost', '-p', '5433', '-d', 'sr_test', '-X', '-q']

with open(os.path.join(ROOT, 'sql', 'consultas.sql'), encoding='utf-8') as f:
    texto = f.read()

partes = texto.replace('\r\n', '\n').strip().split(';\n\n')
consultas = [p.strip().rstrip(';') + ';' for p in partes if p.strip()]


def ident(i):
    return ('I%02d' % i) if i <= 30 else ('A%02d' % (i - 30))


def analisar(sql):
    s = re.sub(r'\s+', ' ', sql)
    tabelas = set(re.findall(r'\b(?:FROM|JOIN)\s+(tbl_\w+)', s, flags=re.I))
    rec = []
    if re.search(r'\bJOIN\b', s, flags=re.I):
        rec.append('JOIN')
    if re.search(r'\bGROUP BY\b', s, flags=re.I):
        rec.append('GROUP BY')
    if re.search(r'\bOVER\s*\(', s, flags=re.I):
        rec.append('WINDOW')
    if re.search(r'\bCOUNT\s*\(', s, flags=re.I):
        rec.append('COUNT')
    if re.search(r'\(\s*SELECT\b', s, flags=re.I) or re.match(r'WITH\b', s, flags=re.I):
        rec.append('SUBCONSULTA')
    return sorted(tabelas), rec


PROIBIDO = [r'\bSERIAL\b', r'\bBIGSERIAL\b', r'\bTEXT\b', r'\bIF EXISTS\b', r'generate_series', r'\bRETURNING\b',
            r'::', r'\bILIKE\b', r'\bON CONFLICT\b', r'\bCOPY\b', r'\bDISTINCT ON\b', r'\bLIMIT\b', r'date_trunc',
            r'\bEPOCH\b', r'\bnextval\b', r'\bpg_']

executar = '--run' in sys.argv
print('total de consultas:', len(consultas))
ok = True
for i, q in enumerate(consultas, start=1):
    tabelas, rec = analisar(q)
    avancada = i > 30
    minimo = 3 if avancada else 2
    regra_ok = len(tabelas) >= 3 and len(rec) >= minimo
    proibidos = [p for p in PROIBIDO if re.search(p, q, flags=re.I)]
    linha = '%s tabelas=%d recursos=%d [%s] %s' % (ident(i), len(tabelas), len(rec), ','.join(rec), 'OK' if regra_ok and not proibidos else 'FALHA')
    if proibidos:
        linha += ' proibido=' + repr(proibidos)
    if executar:
        t0 = time.time()
        r = subprocess.run([PSQL] + ARGS + ['-v', 'ON_ERROR_STOP=1', '-t', '-A', '-c', q.rstrip(';')],
                           capture_output=True, text=True, encoding='utf-8')
        dt = (time.time() - t0) * 1000
        if r.returncode != 0:
            linha += ' ERRO: ' + r.stderr.strip().splitlines()[0][:150]
            ok = False
        else:
            n = len([x for x in r.stdout.splitlines() if x.strip()])
            linha += ' linhas=%d tempo=%.0fms' % (n, dt)
    if not regra_ok or proibidos:
        ok = False
    print(linha)
print('GERAL:', 'OK' if ok else 'COM PROBLEMAS')
