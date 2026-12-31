"""Build the viewer's local index. Only --refresh contacts the public site."""
import argparse
import json
from pathlib import Path
import re
import time
from urllib.request import urlopen

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent
SITE = 'https://solveathome.org/projects/twin-primes/research-routes'
CACHE = HERE / 'routes.json'

def save(path, value):
    tmp = path.with_suffix('.tmp')
    tmp.write_text(json.dumps(value, ensure_ascii=False), encoding='utf-8')
    tmp.replace(path)

def fetch():
    found = {}
    for page in range(1, 201):
        url = SITE if page == 1 else f'{SITE}?page={page}'
        for attempt in range(3):
            try:
                with urlopen(url, timeout=15) as response:
                    body = response.read().decode()
                break
            except OSError:
                if attempt == 2:
                    raise
                time.sleep(2)
        rows = re.findall(r'^- \[(.*)\]\(/projects/twin-primes/research-routes/(\d+)\): ([\w -]+)\. ?(.*)', body, re.M)
        if not rows:
            if 'Research routes' not in body:
                raise ValueError(f'Unexpected route index on page {page}')
            break
        before = len(found)
        for name, key, status, limit in rows:
            found[key] = [name, status, limit]
        if before == len(found):
            raise ValueError(f'Repeated route page {page}')
        print(page, len(found), flush=True)
        if len(rows) != body.count('](/projects/twin-primes/research-routes/'):
            raise ValueError(f'Unparsed route on page {page}')
        if len(rows) < 100:
            break
        time.sleep(.25)
    else:
        raise ValueError('Page limit reached, retaining the old snapshot')
    if not found:
        raise ValueError('No routes returned')
    save(CACHE, found)

def read(name):
    return (ROOT / name).read_text(encoding='utf-8').splitlines()

def cells(line):
    return line.strip('| ').replace(r'\|', '∣').split(' | ')

def docs(line):
    return re.findall(r'\]\(([^)#]+\.md)', line)

# Explicit TODO membership always takes precedence. Topic links are suggestions.
topics = {
    'Rank & factor counts': r'rank|cofactor|factorization|rough|smooth|semiprime|triprime|factor count',
    'Prime detection': r'detector|prime stock|primality|literal|composite|prime anchor|twin mass',
    'Transport & phases': r'transport|phase|giant|bank|transfer|receiver|prefix|history',
    'Width, depth & phase': r'shtuka|shtuki|chiral|prime.power subdivision|natural.line|phase grid|frobenius|adic depth',
    'Fold & survival': r'fold|wheel|moire|moiré|tile|kill.run|primorial|crt |surviv|subdivision',
    'Parity & signed sums': r'parity|signed|vaughan|m.bi(us|us)|liouville|chen |sieve|type ?i',
    'Occupancy & gaps': r'occupan|gaps?\b|head|tail|zone|interval|covering|jacobsthal',
    'Moments & distribution': r'variance|covariance|moment|correlation|density|equidistrib|concentrat',
    'Computation & checks': r'comput|audit|review|script|validat|certificat|benchmark|measur|lean\b',
    'Literature & records': r'oeis|literature|source|manuscript|histor|paper|prior art|attribu',
    'Analytic methods': r'zeta|dirichlet|fourier|spectral|harmonic|exponential|riemann|mellin',
}

def build():
    records = []
    def add(key, name, status, detail, source, tags=(), files=()):
        matches = [tag for tag, pattern in topics.items() if re.search(pattern, name, re.I)]
        if not matches and not tags:
            matches = [tag for tag, pattern in topics.items() if re.search(pattern, detail[:260], re.I)]
        records.append(dict(key=key, name=name, status=status, detail=detail,
                            source=source, tags=list(tags), topics=matches[:2] or ([] if tags else ['Unclassified']), files=files))

    for i, line in enumerate(read('TODO.md'), 1):
        match = re.match(r'^\*\*([A-Za-z0-9]+)\. (.+)\*\*$', line)
        if match:
            lane, title = match.groups()
            add('Plan '+lane, title, 'TODO', f'Board section • {section}',
                f'TODO.md:{i}', [lane])
        if line.startswith('## '):
            section = line[3:]

    for i, line in enumerate(read('research/QUESTIONS.md'), 1):
        if line.startswith('| '+chr(96)+'Q-'):
            key, status, question, verdict, todo, notes = cells(line)
            tags = [] if todo == 'none' else todo.split(', ')
            status = status.split(' ')[0]
            add(key.strip(chr(96)), question, status, verdict,
                f'research/QUESTIONS.md:{i}', tags, docs(notes))

    lines = read('research/OUTCOMES.md')
    # Keep the outcome's own scope, citation list and revisit conditions.
    starts = [i for i, line in enumerate(lines) if line.startswith('#### ')]
    stop = lines.index('## Closed routes')
    for i, end in zip(starts, starts[1:] + [stop]):
        text = '\n'.join(lines[i+1:end]).split('\n### ')[0].strip()
        add(f'Outcome L{i+1}', lines[i][5:], 'OUTCOME', text,
            f'research/OUTCOMES.md:{i+1}', files=sorted(set(docs(text))))

    for i, line in enumerate(lines, 1):
        closed = i > stop
        if closed and line.startswith('| ') and not line.startswith('| route |'):
            title, grade, reason, date, evidence = cells(line)
            add(f'Closed L{i}', title, 'CLOSED', f'{grade} · {date}\n{reason}\n{evidence}',
                f'research/OUTCOMES.md:{i}', files=docs(evidence))
    for i, line in enumerate(read('research/OBSERVATIONS.md'), 1):
        m = re.match(r'^#{2,3} (\d+[a-z]?)\. (.*)', line)
        if m:
            add('Observation '+m[1], m[2], 'LOG', 'See the entry for the individual evidence grade.',
                f'research/OBSERVATIONS.md:{i}', files=['OBSERVATIONS.md'])
    add('Zeta mechanics', 'Alpöge • from a late window to zero exclusion',
        'NOTE', 'Architecture guide to the RH argument.', 'research/zeta-mechanics.md:1')
    if CACHE.exists():
        for key, (title, state, limit) in json.loads(CACHE.read_text(encoding='utf-8')).items():
            add('Route '+key, title, state, limit, SITE+'/'+key)
    keys = {row['key'] for row in records}
    if len(keys) != len(records):
        raise ValueError('Duplicate record ID')
    if not {'Q-prime-power-subdivision', 'Q-natural-line-sweep'} <= keys:
        raise ValueError('Ledger anchors missing. Check the table format.')
    by_key = {row['key']: row for row in records}
    for line in (HERE / 'strategies.tsv').read_text(encoding='utf8').splitlines():
        if not line.strip() or line.startswith('#'):
            continue
        label, anchor = (x.strip() for x in line.split('|', 1))
        if anchor not in by_key:
            if anchor.startswith('Route '):
                print(f'{anchor} absent from this public snapshot')
                continue
            raise ValueError(f'Missing strategy anchor: {anchor}')
        row = by_key[anchor]
        links = row.setdefault('strategies', [])
        if label not in links:
            links.append(label)
    save(HERE / 'atlas.json', records)
    print(f'{len(records)} entries from the local mirror and cached public pages')

if __name__ == '__main__':
    args = argparse.ArgumentParser()
    args.add_argument('--refresh', action='store_true')
    if args.parse_args().refresh:
        fetch()
    build()
