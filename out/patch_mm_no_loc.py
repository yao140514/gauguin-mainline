#!/usr/bin/env python3
# 补丁 2：MM 不分配 LOC 客户端（qmi_services[] 去掉 QMI_SERVICE_LOC），
# 让 GPS 交给独立 qmi-loc 守护进程独占 LOC。
import sys, shutil
path = sys.argv[1] if len(sys.argv) > 1 else '/home/yao14/gauguin/tmp/mm-src/src/mm-broadband-modem-qmi.c'
src = open(path).read()
if 'MM_PATCH_NO_LOC_CLIENT_V1' in src:
    print('already patched'); sys.exit(0)
old = '    QMI_SERVICE_UIM,\n    QMI_SERVICE_LOC,\n    QMI_SERVICE_PDC,'
new = '    QMI_SERVICE_UIM,\n    /* MM_PATCH_NO_LOC_CLIENT_V1: LOC 交给独立 qmi-loc-gan 守护进程 */\n    /* QMI_SERVICE_LOC, */\n    QMI_SERVICE_PDC,'
if old not in src:
    print('ERROR: pattern not found'); sys.exit(1)
shutil.copy2(path, path + '.bak-no-loc')
open(path, 'w').write(src.replace(old, new, 1))
print('patched no-loc OK')
