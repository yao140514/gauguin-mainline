import zipfile, re
z = zipfile.ZipFile(r'/home/yao14/gauguin/lineage24/src.zip')
names = [n.split('/', 1)[1] if '/' in n else n for n in z.namelist()]
out = []
for n in names:
    ln = n.lower()
    if re.search(r'(gauguin|sm7225|lagoon)', ln):
        if re.search(r'(\.dtsi?$|sound|asoc|codec|wcd|wsa|aw8|audio)', ln) and 'Documentation' not in n and 'tools/' not in n:
            out.append(n)
print('\n'.join(out[:80]))
print('TOTAL', len(out))
