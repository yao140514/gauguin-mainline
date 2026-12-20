import zipfile
z = zipfile.ZipFile('/home/yao14/gauguin/lineage24/src.zip')
names = z.namelist()
print("total files:", len(names))
keys = ['qcril_qmi_nas', 'qcril_qmi_client', 'qcril_qmi_uim', 'qcril_qmi_singleton', 'qcril_qmi_util', 'qmi_client', 'qcril_qmi_dms']
hits = [n for n in names if any(k in n.lower() for k in keys)]
print("hits:", len(hits))
for n in hits[:60]:
    print(n)
