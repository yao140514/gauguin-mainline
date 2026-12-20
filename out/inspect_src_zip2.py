import zipfile
z = zipfile.ZipFile('/home/yao14/gauguin/lineage24/src.zip')
names = z.namelist()
print("first 30:")
for n in names[:30]:
    print(" ", n)
tops = sorted(set(n.split('/')[0] for n in names))
print("top dirs:", tops[:40])
# 看有没有 kernel 设备树相关
hits = [n for n in names if 'xiaomi' in n.lower() and ('dts' in n.lower() or 'modem' in n.lower())]
print("xiaomi hits:", len(hits))
for n in hits[:30]:
    print(" ", n)
