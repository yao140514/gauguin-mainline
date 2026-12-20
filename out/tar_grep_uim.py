import tarfile, re
p = r'/home/yao14/gauguin/dl/pmaports-gauguin.tar.gz'
t = tarfile.open(p, 'r:gz')
pat = re.compile(r'(uim-change|provisioning|session index|primary[ _-]?gw|--uim)', re.I)
n = 0
for m in t.getmembers():
    if not m.isfile():
        continue
    if m.size > 300000:
        continue
    try:
        f = t.extractfile(m)
        data = f.read().decode('utf-8', 'ignore')
    except Exception:
        continue
    if pat.search(data):
        print('===', m.name)
        for i, line in enumerate(data.splitlines(), 1):
            if pat.search(line):
                print(f'  {i}: {line.strip()[:160]}')
        n += 1
        if n > 12:
            break
print('done', n)
