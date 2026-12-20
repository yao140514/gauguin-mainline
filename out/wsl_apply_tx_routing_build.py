#!/usr/bin/env python3
"""给 WSL build-gauguin.sh 追加 patch_tx_routing.py 调用（备份+幂等）"""
import pathlib
import shutil
import sys
import time

p = pathlib.Path("/home/yao14/gauguin/scripts/build-gauguin.sh")
s = p.read_text()
if "patch_tx_routing.py" in s:
    print("already patched")
    sys.exit(0)
bak = p.with_name(p.name + ".bak-txrouting-" + time.strftime("%m%d-%H%M%S"))
shutil.copy2(p, bak)
print("backup:", bak)

anchor = 'grep -q "gauguin cs35l41 sclk pll" sound/soc/qcom/sm8250.c || { echo "!! CS35L41 machine 补丁失败"; exit 1; }\n'
if anchor not in s:
    sys.exit("!! anchor not found")
s = s.replace(anchor, anchor +
              'python3 "$PATCH/patch_tx_routing.py" "$DTS"\n'
              'grep -q "gauguin tx routing v1" "$DTS" || { echo "!! TX routing 补丁失败"; exit 1; }\n', 1)
p.write_text(s)
print("build script patched for tx routing")
