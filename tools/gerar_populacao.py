import collections
import datetime as dt
import math
import os
import random
import subprocess
from decimal import Decimal

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, 'sql')
random.seed(20261203)
NOW = dt.datetime(2026, 12, 2)
TOTAL_SUBMISSOES = 1700

PAISES = {
    'Brasil': 'BR', 'Portugal': 'PT', 'Estados Unidos': 'US', 'Reino Unido': 'GB',
    'Alemanha': 'DE', 'França': 'FR', 'Itália': 'IT', 'Espanha': 'ES',
    'Argentina': 'AR', 'Chile': 'CL', 'Colômbia': 'CO', 'México': 'MX',
    'Canadá': 'CA', 'Japão': 'JP', 'China': 'CN', 'Índia': 'IN',
    'Paquistão': 'PK', 'Gana': 'GH', 'Nigéria': 'NG', 'Quênia': 'KE',
    'África do Sul': 'ZA', 'Egito': 'EG', 'Austrália': 'AU', 'Rússia': 'RU',
    'Coreia do Sul': 'KR', 'Holanda': 'NL', 'Países Baixos': 'NL', 'Suécia': 'SE',
    'Suíça': 'CH', 'Peru': 'PE', 'Uruguai': 'UY', 'Bélgica': 'BE',
    'Áustria': 'AT', 'Noruega': 'NO', 'Dinamarca': 'DK', 'Finlândia': 'FI',
    'Irlanda': 'IE', 'Polônia': 'PL', 'Turquia': 'TR', 'Israel': 'IL',
    'Singapura': 'SG', 'Nova Zelândia': 'NZ', 'Indonésia': 'ID', 'Vietnã': 'VN',
    'Tailândia': 'TH', 'Marrocos': 'MA', 'Etiópia': 'ET', 'Venezuela': 'VE',
    'Equador': 'EC', 'Bolívia': 'BO', 'Paraguai': 'PY', 'Grécia': 'GR',
    'Irã': 'IR', 'Arábia Saudita': 'SA', 'Bangladesh': 'BD', 'Filipinas': 'PH',
    'Malásia': 'MY', 'Tunísia': 'TN', 'Argélia': 'DZ', 'Ucrânia': 'UA',
    'República Tcheca': 'CZ', 'Hungria': 'HU', 'Romênia': 'RO', 'Cuba': 'CU',
    'Costa Rica': 'CR', 'Panamá': 'PA', 'Angola': 'AO',
    'Brunei': 'BN', 'Bulgária': 'BG', 'Cabo Verde': 'CV', 'Camboja': 'KH', 'Catar': 'QA',
    'Cazaquistão': 'KZ', 'Chipre': 'CY', 'Croácia': 'HR', 'El Salvador': 'SV',
    'Emirados Árabes Unidos': 'AE', 'Eslováquia': 'SK', 'Eslovênia': 'SI', 'Estônia': 'EE',
    'Fiji': 'FJ', 'Guatemala': 'GT', 'Honduras': 'HN', 'Hong Kong': 'HK', 'Islândia': 'IS',
    'Jamaica': 'JM', 'Jordânia': 'JO', 'Kuwait': 'KW', 'Laos': 'LA', 'Letônia': 'LV',
    'Lituânia': 'LT', 'Luxemburgo': 'LU', 'Líbano': 'LB', 'Macau': 'MO', 'Malta': 'MT',
    'Mianmar': 'MM', 'Nicarágua': 'NI', 'Omã': 'OM', 'Papua-Nova Guiné': 'PG',
    'Porto Rico': 'PR', 'República Dominicana': 'DO', 'Senegal': 'SN', 'Somália': 'SO',
    'Sri Lanka': 'LK', 'São Tomé e Príncipe': 'ST', 'Sérvia': 'RS', 'Taiwan': 'TW',
    'Tanzânia': 'TZ', 'Uganda': 'UG', 'Moçambique': 'MZ',
}


def conv(tok):
    if tok == 'NULL':
        return None
    if tok == 'TRUE':
        return True
    if tok == 'FALSE':
        return False
    try:
        return int(tok)
    except ValueError:
        pass
    try:
        return float(tok)
    except ValueError:
        return tok


def parse_rows(text):
    rows = []
    for chunk in text.split('VALUES')[1:]:
        i = 0
        n = len(chunk)
        while i < n:
            ch = chunk[i]
            if ch == ';':
                break
            if ch != '(':
                i += 1
                continue
            i += 1
            row = []
            while True:
                while chunk[i] == ' ':
                    i += 1
                if chunk[i] == "'":
                    i += 1
                    buf = []
                    while True:
                        if chunk[i] == "'":
                            if chunk[i + 1] == "'":
                                buf.append("'")
                                i += 2
                                continue
                            i += 1
                            break
                        buf.append(chunk[i])
                        i += 1
                    row.append(''.join(buf))
                else:
                    j = i
                    while chunk[j] not in ',)':
                        j += 1
                    row.append(conv(chunk[i:j].strip()))
                    i = j
                while chunk[i] == ' ':
                    i += 1
                if chunk[i] == ',':
                    i += 1
                    continue
                if chunk[i] == ')':
                    i += 1
                    break
            rows.append(tuple(row))
    return rows


def git_rows(name):
    r = subprocess.run(['git', 'show', 'marco-1:sql/' + name], capture_output=True, check=True, cwd=ROOT)
    return parse_rows(r.stdout.decode('utf-8'))


def lit(v):
    if v is None:
        return 'NULL'
    if isinstance(v, bool):
        return 'TRUE' if v else 'FALSE'
    if isinstance(v, Decimal):
        return format(v, '.2f')
    if isinstance(v, int):
        return str(v)
    if isinstance(v, dt.datetime):
        return "'" + v.strftime('%Y-%m-%d %H:%M:%S') + "'"
    if isinstance(v, dt.date):
        return "'" + v.strftime('%Y-%m-%d') + "'"
    return "'" + str(v).replace("'", "''") + "'"


def emit(filename, table, cols, rows, chunk=500):
    path = os.path.join(OUT, filename)
    with open(path, 'w', encoding='utf-8', newline='\n') as f:
        for k in range(0, len(rows), chunk):
            part = rows[k:k + chunk]
            f.write('INSERT INTO %s (%s)\nVALUES\n' % (table, ', '.join(cols)))
            f.write(',\n'.join('(' + ', '.join(lit(x) for x in r) + ')' for r in part))
            f.write(';\n\n')
    return len(rows)


def wsample(cands, weights, k):
    c = list(cands)
    w = list(weights)
    out = []
    for _ in range(min(k, len(c))):
        i = random.choices(range(len(c)), weights=w)[0]
        out.append(c.pop(i))
        w.pop(i)
    return out


def clip(x, lo, hi):
    return max(lo, min(hi, x))


def d2(x):
    return Decimal(str(round(x, 2)))


def rand_ts(a, b):
    span = int((b - a).total_seconds())
    return a + dt.timedelta(seconds=random.randint(0, span))


old_inst = git_rows('populate_instituicao.sql')
old_pessoa = git_rows('populate_pessoa.sql')
old_topico = git_rows('populate_topico.sql')
old_evento = git_rows('populate_evento.sql')

faltando = sorted({r[2] for r in old_inst} | {r[3] for r in old_pessoa}) 
faltando = [p for p in faltando if p not in PAISES]
if faltando:
    raise SystemExit('paises sem mapeamento: ' + repr(faltando))

instituicoes = []
for nm, sg, pais, cidade, uf in old_inst:
    uf2 = uf if isinstance(uf, str) and len(uf) == 2 else None
    sg2 = sg if sg is None or len(sg) <= 30 else sg[:30]
    instituicoes.append((nm, sg2, PAISES[pais], cidade, uf2))
NI = len(instituicoes)
inst_ids = list(range(1, NI + 1))
rank = inst_ids[:]
random.shuffle(rank)
inst_w = [1.0 / (rank[i] ** 0.8) for i in range(NI)]

orcids = set()


def novo_orcid():
    while True:
        o = '0000-%04d-%04d-%03d%s' % (random.randint(0, 9999), random.randint(0, 9999), random.randint(0, 999), random.choice('0123456789X'))
        if o not in orcids:
            orcids.add(o)
            return o


pessoas = []
for nm, email, orcid, pais, inst in old_pessoa:
    pessoas.append((nm, email, novo_orcid() if random.random() < 0.85 else None, PAISES[pais]))
NP = len(pessoas)
pf = [random.lognormvariate(0, 0.6) for _ in range(NP + 1)]

vinculos = []
person_v = {}
for p in range(1, NP + 1):
    k = random.choices([1, 2, 3], [45, 40, 15])[0]
    start = dt.date(2005, 1, 1) + dt.timedelta(days=random.randint(0, 365 * 9))
    prev = None
    lst = []
    for j in range(k):
        inst = random.choices(inst_ids, weights=inst_w)[0]
        while inst == prev:
            inst = random.choices(inst_ids, weights=inst_w)[0]
        last = j == k - 1
        if last:
            if random.random() < 0.9:
                end = None
            else:
                end = min(start + dt.timedelta(days=random.randint(200, 1500)), NOW.date())
        else:
            end = start + dt.timedelta(days=random.randint(365, 365 * 4))
        lst.append((inst, start, end))
        vinculos.append((p, inst, start, end))
        prev = inst
        if end is not None:
            start = end + dt.timedelta(days=1)
    person_v[p] = lst


def inst_at(p, d):
    for inst, s, e in person_v[p]:
        if s <= d and (e is None or e >= d):
            return inst
    return None


series = []
for r in old_evento:
    if isinstance(r[0], str) and (r[0], r[1]) not in series:
        series.append((r[0], r[1]))
series += [
    ('SBSI', 'Simpósio Brasileiro de Sistemas de Informação'),
    ('SBIE', 'Simpósio Brasileiro de Informática na Educação'),
    ('SBSC', 'Simpósio Brasileiro de Sistemas Colaborativos'),
]
series = series[:6]
eventos = [(sg, nm, 'Série histórica de eventos científicos: ' + nm + '.') for sg, nm in series]

ANOS = [2024, 2025, 2026]
edicoes = []
for ei in range(len(eventos)):
    for yi, y in enumerate(ANOS):
        ini = dt.date(y, 10, 1) + dt.timedelta(days=7 * ei)
        edicoes.append((ei + 1, 30 + ei + yi, y, ini, ini + dt.timedelta(days=4)))

NOMES_TRILHA = ['Pesquisa', 'Indústria', 'Educação', 'Ferramentas']
trilhas = []
for edi, (ce_evento, nr, ano, ini, fim) in enumerate(edicoes, start=1):
    k = random.choice([2, 3, 3, 4])
    for nm in random.sample(NOMES_TRILHA, k):
        off = 3 * len(trilhas) % 45
        s0 = dt.date(ano, 3, 1) + dt.timedelta(days=off)
        s1 = s0 + dt.timedelta(days=75)
        trilhas.append({
            'id': len(trilhas) + 1, 'edicao': edi, 'ano': ano,
            'coord': random.randint(1, NP), 'nome': nm,
            'ds': 'Trilha de %s da edição %d.' % (nm.lower(), ano),
            'anon': random.choice(['nao_anonimo', 'simples_anonimo', 'duplo_anonimo', 'duplo_anonimo']),
            'nrev': random.choice([3, 3, 3, 2, 4]), 's0': s0, 's1': s1,
        })
NT = len(trilhas)

topicos = []
pessoa_topico = []
exp = {}
for t in trilhas:
    nomes = random.sample(old_topico, 8)
    t['topicos'] = []
    for nm, ds in nomes:
        topicos.append((t['id'], nm, ds))
        t['topicos'].append((len(topicos), nm))
    candidatos = [p for p in range(1, NP + 1) if p != t['coord']]
    t['pool'] = random.sample(candidatos, 50)
    for p in t['pool']:
        for tid, nm in random.sample(t['topicos'], 3):
            nivel = random.choice([1, 2, 3, 3, 4, 4, 5])
            pessoa_topico.append((p, tid, nivel))
            exp[(p, tid)] = nivel

base = 20
extra = TOTAL_SUBMISSOES - base * NT
contagem = [base] * NT
for i in random.choices(range(NT), k=extra):
    contagem[i] += 1

DOM = ['', ' aplicada à saúde', ' no contexto educacional', ' em ambientes de nuvem', ' para dados em larga escala', ' em cidades inteligentes']
TIT = ['Uma abordagem para %s%s', 'Avaliação experimental de técnicas de %s%s', 'Estudo de caso sobre %s%s',
       'Desafios e oportunidades em %s%s', 'Um método escalável para %s%s', 'Análise comparativa em %s%s']
PARECER = {
    'aceitar': ['O trabalho é bem fundamentado e os resultados sustentam as conclusões.',
                'Contribuição relevante, texto claro e experimentos adequados.',
                'Metodologia sólida e boa discussão dos trabalhos relacionados.'],
    'aceitar_com_ressalvas': ['A proposta é promissora, mas a avaliação experimental precisa ser ampliada.',
                              'Contribuição interessante; recomenda-se detalhar melhor a metodologia.',
                              'Bom tema, porém a comparação com trabalhos relacionados é limitada.'],
    'rejeitar': ['A contribuição é incremental e a validação não sustenta as conclusões.',
                 'Faltam rigor metodológico e comparação com o estado da arte.',
                 'O texto não deixa claro o problema tratado nem a originalidade da proposta.'],
}
JUST_DEC = {
    'aceita': 'Aceito conforme parecer dos revisores e discussão da coordenação.',
    'rejeitada': 'Rejeitado: avaliações abaixo do limiar de aceitação da trilha.',
    'revisao_solicitada': 'Revisores solicitaram ajustes antes da decisão final.',
}
JUST_CONF = {
    'orientacao': 'Relação de orientação entre autor e revisor.',
    'coautoria_recente': 'Coautoria em trabalho recente.',
    'outro': 'Situação declarada pela parte envolvida.',
    'vinculo_institucional': 'Mesma instituição no momento da submissão.',
}

submissoes = []
autoria = []
sub_topicos = []
atribuicoes = []
conflitos = []
revisoes = []
decisoes = []
conf_keys = set()


def add_conflito(c, sid, origem, motivo, just, imp, ini, fim=None):
    key = (c, sid, motivo, ini)
    if key in conf_keys:
        return
    conf_keys.add(key)
    conflitos.append((c, sid, origem, motivo, just, imp, ini, fim))


sid = 0
for t, qtd in zip(trilhas, contagem):
    coord = t['coord']
    for _ in range(qtd):
        sid += 1
        reg = rand_ts(dt.datetime.combine(t['s0'], dt.time(0)), dt.datetime.combine(t['s1'], dt.time(23, 59, 59)))
        idioma = random.choices(['pt', 'en', 'es'], [70, 25, 5])[0]
        k = random.choices([1, 2, 3], [30, 45, 25])[0]
        tps = random.sample(t['topicos'], k)
        for tid, nm in tps:
            sub_topicos.append((sid, tid, t['id']))
        t1 = tps[0][1].lower()
        t2 = tps[-1][1].lower()
        titulo = random.choice(TIT) % (t1, random.choice(DOM))
        if idioma == 'en':
            resumo = 'This work investigates %s with a focus on %s. We present the method, the experiments and the results obtained on public datasets.' % (t1, t2)
        else:
            resumo = 'Este trabalho investiga %s com foco em %s. Apresentamos o método, os experimentos realizados e os resultados obtidos em conjuntos de dados públicos.' % (t1, t2)

        na = random.choices([1, 2, 3, 4, 5], [10, 25, 30, 20, 15])[0]
        autores = random.sample([p for p in range(1, NP + 1) if p != coord], na)
        resp = 0 if random.random() < 0.8 else random.randrange(na)
        for ordem, a in enumerate(autores, start=1):
            autoria.append((a, sid, ordem, ordem - 1 == resp))
        aset = set(autores)
        rd = reg.date()

        cands = [c for c in t['pool'] if c not in aset]
        excl = set()
        ainst = {inst_at(a, rd) for a in autores} - {None}
        for c in cands:
            ci = inst_at(c, rd)
            if ci is not None and ci in ainst:
                excl.add(c)
                add_conflito(c, sid, 'automatico', 'vinculo_institucional', JUST_CONF['vinculo_institucional'], True, rd)
        if random.random() < 0.25:
            livres = [c for c in cands if c not in excl]
            c = random.choice(livres)
            motivo = random.choice(['orientacao', 'coautoria_recente', 'outro'])
            fim = rd + dt.timedelta(days=1095) if motivo == 'coautoria_recente' else None
            add_conflito(c, sid, 'declarado_autor', motivo, JUST_CONF[motivo], True, rd, fim)
            excl.add(c)

        elegiveis = [c for c in cands if c not in excl]
        pesos = []
        for c in elegiveis:
            sc = sum(exp.get((c, tid), 0) for tid, nm in tps)
            pesos.append((1 + 2 * sc) * pf[c])
        n = t['nrev']
        escolhidos = wsample(elegiveis, pesos, n + 5)
        primarios = escolhidos[:n]
        reserva = escolhidos[n:]

        andamento = t['ano'] == 2026 and random.random() < 0.2
        basea = dt.datetime.combine(t['s1'], dt.time(0)) + dt.timedelta(days=random.randint(1, 10))
        lista = []

        def nova(c, quando, st):
            at = quando + dt.timedelta(hours=random.randint(0, 48))
            resp_dt = None if st == 'pendente' else at + dt.timedelta(hours=random.randint(6, 144))
            lista.append({'c': c, 'at': at, 'st': st, 'resp': resp_dt})
            return lista[-1]

        removido = False
        for c in primarios:
            if andamento:
                st = random.choices(['aceito', 'pendente'], [65, 35])[0]
            else:
                st = random.choices(['aceito', 'recusado'], [85, 15])[0]
            a = nova(c, basea, st)
            if st == 'recusado':
                if random.random() < 0.3:
                    add_conflito(c, sid, 'declarado_revisor', 'outro', JUST_CONF['outro'], True, a['resp'].date())
                if reserva:
                    r = reserva.pop(0)
                    nova(r, a['resp'] + dt.timedelta(days=random.randint(1, 3)), 'aceito')
            elif st == 'aceito' and not andamento and not removido and random.random() < 0.05 and reserva:
                removido = True
                a['st'] = 'removido'
                add_conflito(c, sid, 'coordenacao', 'outro', 'Conflito reconhecido posteriormente pela coordenação.', True, (a['resp'] + dt.timedelta(days=10)).date())
                r = reserva.pop(0)
                nova(r, a['resp'] + dt.timedelta(days=random.randint(11, 14)), 'aceito')
            elif st == 'aceito' and random.random() < 0.03:
                add_conflito(c, sid, 'declarado_revisor', 'coautoria_recente', JUST_CONF['coautoria_recente'], False, rd, rd + dt.timedelta(days=1095))

        q = clip(random.gauss(6.0, 1.6), 1.0, 9.5)
        notas_sub = []
        ultima_rev = None
        for a in lista:
            atid = len(atribuicoes) + 1
            ts_resp = a['resp']
            atribuicoes.append((a['c'], sid, a['at'], random.choices(['manual', 'automatica', 'importada'], [55, 35, 10])[0], a['st'], ts_resp))
            if a['st'] != 'aceito':
                continue
            if andamento and random.random() < 0.5:
                continue
            bias = random.gauss(0, 0.6)
            n1 = clip(q + bias + random.gauss(0, 0.9), 0, 10)
            n2 = clip(q + bias + random.gauss(0, 0.9), 0, 10)
            n3 = clip(q + bias + random.gauss(0, 0.9), 0, 10)
            m = (n1 + n2 + n3) / 3
            rec = 'aceitar' if m >= 7 else ('aceitar_com_ressalvas' if m >= 5 else 'rejeitar')
            dr = ts_resp + dt.timedelta(days=random.randint(7, 30), hours=random.randint(0, 23))
            revisoes.append((atid, d2(n1), d2(n2), d2(n3), random.choice(PARECER[rec]), dr, rec))
            notas_sub.append(m)
            if ultima_rev is None or dr > ultima_rev:
                ultima_rev = dr

        status = 'em_revisao'
        if not andamento and notas_sub:
            media = sum(notas_sub) / len(notas_sub)
            p_ac = 1 / (1 + math.exp(-(media - 6.0) * 1.2))
            final = 'aceita' if random.random() < p_ac else 'rejeitada'
            dec_dt = ultima_rev + dt.timedelta(days=random.randint(2, 12))
            if random.random() < 0.35:
                decisoes.append((sid, coord, 'revisao_solicitada', JUST_DEC['revisao_solicitada'], dec_dt))
                dec_dt = dec_dt + dt.timedelta(days=random.randint(10, 40))
            if random.random() < 0.08:
                decisoes.append((sid, coord, 'revisao_solicitada', JUST_DEC['revisao_solicitada'], dec_dt))
            else:
                decisoes.append((sid, coord, final, JUST_DEC[final], dec_dt))
                status = final
        submissoes.append((t['id'], titulo, resumo, idioma, reg, status))

assert len(submissoes) == TOTAL_SUBMISSOES

tot = {}
tot['instituicao'] = emit('populate_instituicao.sql', 'tbl_instituicao',
    ['nm_instituicao', 'sg_instituicao', 'pais_instituicao', 'cidade_instituicao', 'uf_instituicao'], instituicoes)
tot['pessoa'] = emit('populate_pessoa.sql', 'tbl_pessoa',
    ['nm_pessoa', 'email_principal', 'cd_orcid', 'pais_pessoa'], pessoas)
tot['pessoa_instituicao'] = emit('populate_pessoa_instituicao.sql', 'tbl_pessoa_instituicao',
    ['ce_pessoa', 'ce_instituicao', 'dt_inicio', 'dt_fim'], vinculos)
tot['evento'] = emit('populate_evento.sql', 'tbl_evento', ['sg_evento', 'nm_evento', 'ds_evento'], eventos)
tot['edicao'] = emit('populate_edicao.sql', 'tbl_edicao',
    ['ce_evento', 'nr_edicao', 'ano_edicao', 'dt_inicio', 'dt_fim'], edicoes)
tot['trilha'] = emit('populate_trilha.sql', 'tbl_trilha',
    ['ce_edicao', 'ce_coordenador', 'nm_trilha', 'ds_trilha', 'tp_anonimato', 'nr_revisores_desejado', 'dt_inicio_submissao', 'dt_fim_submissao'],
    [(t['edicao'], t['coord'], t['nome'], t['ds'], t['anon'], t['nrev'], t['s0'], t['s1']) for t in trilhas])
tot['topico'] = emit('populate_topico.sql', 'tbl_topico', ['ce_trilha', 'nm_topico', 'ds_topico'], topicos)
tot['submissao'] = emit('populate_submissao.sql', 'tbl_submissao',
    ['ce_trilha', 'titulo_submissao', 'resumo_submissao', 'idioma_submissao', 'dt_registro', 'status_submissao'], submissoes)
tot['pessoa_submissao'] = emit('populate_pessoa_submissao.sql', 'tbl_pessoa_submissao',
    ['ce_pessoa', 'ce_submissao', 'ordem_autoria', 'ind_responsavel'], autoria)
tot['submissao_topico'] = emit('populate_submissao_topico.sql', 'tbl_submissao_topico',
    ['ce_submissao', 'ce_topico', 'ce_trilha'], sub_topicos)
tot['pessoa_topico'] = emit('populate_pessoa_topico.sql', 'tbl_pessoa_topico',
    ['ce_pessoa', 'ce_topico', 'nivel_expertise'], pessoa_topico)
tot['atribuicao_revisao'] = emit('populate_atribuicao_revisao.sql', 'tbl_atribuicao_revisao',
    ['ce_pessoa', 'ce_submissao', 'dt_atribuicao', 'tp_origem_atribuicao', 'status_aceite', 'dt_resposta'], atribuicoes)
tot['conflito_interesse'] = emit('populate_conflito_interesse.sql', 'tbl_conflito_interesse',
    ['ce_pessoa', 'ce_submissao', 'tp_origem_conflito', 'tp_motivo_conflito', 'ds_justificativa', 'ind_impeditivo', 'dt_inicio', 'dt_fim'], conflitos)
tot['imp_revisao'] = emit('populate_imp_revisao.sql', 'tbl_imp_revisao',
    ['ce_atribuicao', 'nota_metodologia', 'nota_originalidade', 'nota_relevancia', 'parecer_texto', 'dt_revisao', 'recomendacao_final'], revisoes)
tot['imp_decisao'] = emit('populate_imp_decisao.sql', 'tbl_imp_decisao',
    ['ce_submissao', 'ce_responsavel', 'resultado_decisao', 'ds_justificativa', 'dt_decisao'], decisoes)

for k, v in tot.items():
    print('%-22s %6d' % (k, v))
