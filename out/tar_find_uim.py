import tarfile, re
p = r'/home/yao14/gauguin/dl/pmaports-gauguin.tar.gz'
t = tarfile.open(p, 'r:gz')
names = t.getnames()
hits = [n for n in names if re.search(r'(uim|modem|qmi|sim)', n, re.I) and ('device' in n or 'script' in n or '.sh' in n or 'service' in n)]
for h in hits[:60]:
    print(h)
print('TOTAL', len(hits))
