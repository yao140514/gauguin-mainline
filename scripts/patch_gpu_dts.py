#!/usr/bin/env python3
"""在 gauguin DTS 中启用 Adreno 619 GPU 并指定 a615 zap shader 固件路径（幂等，可重复执行）。

用法: python3 patch_gpu_dts.py <dts> [...]
"""
import pathlib
import re
import sys

NEW = '''&gpu {
\tstatus = "okay";
};

/*
 * The zap shader is signed with device specific keys, so it is not in
 * linux-firmware.  The blob is extracted from the stock firmware and
 * installed by the initramfs (see build-gauguin.sh).
 */
&gpu_zap_shader {
\tfirmware-name = "qcom/sm7225/gauguin/a615_zap.mdt";
};
'''

def patch(path):
    p = pathlib.Path(path)
    s = p.read_text()
    if "qcom/sm7225/gauguin/a615_zap.mdt" in s:
        print(f"{path}: 已打补丁，跳过")
        return
    s2, n = re.subn(r'&gpu \{\s*status = "disabled";\s*\};', NEW, s, count=1)
    if n != 1:
        print(f"{path}: 未找到 &gpu 块，失败")
        sys.exit(1)
    p.write_text(s2)
    print(f"{path}: GPU 已启用 (zap mdt)")

for arg in sys.argv[1:]:
    patch(arg)
