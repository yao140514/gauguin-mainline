import zipfile
z = zipfile.ZipFile('/home/yao14/gauguin/lineage24/src.zip')
names = z.namelist()
hits = [n for n in names if ('gauguin' in n.lower() or 'j17' in n.lower()) and ('.dts' in n.lower() or '.dtsi' in n.lower())]
print("hits:", len(hits))
for n in hits[:60]:
    print(n)
# 也找 DTS 目录
d = sorted(set('/'.join(n.split('/')[:6]) for n in names if n.endswith('.dtsi') or n.endswith('.dts')))
for x in d[:30]:
    print("DIR:", x)
