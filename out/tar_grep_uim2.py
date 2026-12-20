import tarfile, re
p = r'/home/yao14/gauguin/dl/pmaports-gauguin.tar.gz'
t = tarfile.open(p, 'r:gz')
pat = re.compile(r'(uim-change-provisioning|session-type|provisioning-session|--uim-|UIM_CHANGE)', re.I)
for m in t.getmembers():
    if not m.isfile() or m.size > 300000:
        continue
    try:
        data = t.extractfile(m).read().decode('utf-8', 'ignore')
    except Exception:
        continue
    if pat.search(data):
        print('===', m.name)
        for i, line in enumerate(data.splitlines(), 1):
            if pat.search(line):
                print(f'  {i}: {line.strip()[:200]}')
