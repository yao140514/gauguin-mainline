import zipfile
z = zipfile.ZipFile('/home/yao14/gauguin/lineage24/src.zip')
names = z.namelist()
vd = [n for n in names if '/arch/arm64/boot/dts/vendor/' in n]
print("vendor dts files:", len(vd))
for n in vd[:20]:
    print("  ", n)
g = [n for n in vd if any(k in n.split('/')[-1].lower() for k in ('gauguin', 'lagoon'))]
print("gauguin/lagoon matches:", len(g))
for n in g[:60]:
    print("  ", n)
