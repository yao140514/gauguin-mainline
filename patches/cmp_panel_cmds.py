# 对比 vendor 面板 on-command 与 mainline 面板驱动初始化序列
import re
import sys

vendor = open(sys.argv[1]).read()
mainl = open(sys.argv[2]).read()

# ---- vendor: 解析 qcom,mdss-dsi-on-command 段 ----
m = re.search(r"qcom,mdss-dsi-on-command\s*=\s*\[(.*?)\];", vendor, re.S)
vs = []
for line in m.group(1).splitlines():
    line = line.strip()
    if not line or line.startswith("/*"):
        continue
    parts = [p for p in line.split() if p]
    if len(parts) < 8:
        continue
    # 15 00 00 00 00 00 02 REG VAL   /  39 00 00 00 00 00 0N b0 b1 ...
    dlen = int(parts[6], 16)
    reg = int(parts[7], 16)
    data = [int(x, 16) for x in parts[8:8 + dlen]]
    vs.append((reg, data))

# ---- mainline: mipi_dsi_dcs_write_seq_multi(&dsi_ctx, reg, ...) ----
ms = []
for line in mainl.splitlines():
    mm = re.search(r"mipi_dsi_dcs_write_seq_multi\(&dsi_ctx,\s*(0x[0-9a-fA-F]+)((?:,\s*0x[0-9a-fA-F]+)*)\)", line)
    if mm:
        reg = int(mm.group(1), 16)
        data = [int(x, 16) for x in re.findall(r"0x[0-9a-fA-F]+", mm.group(2))]
        ms.append((reg, data))

print("vendor 指令数: %d, mainline 指令数: %d" % (len(vs), len(ms)))

sv = ["%02x:%s" % (r, " ".join("%02x" % d for d in v)) for r, v in vs]
sm = ["%02x:%s" % (r, " ".join("%02x" % d for d in v)) for r, v in ms]

missing = [x for x in sv if x not in sm]
extra = [x for x in sm if x not in sv]
print("\n== vendor 有、mainline 没有（%d 条）==" % len(missing))
for x in missing:
    print("  ", x)
print("\n== mainline 有、vendor 没有（%d 条）==" % len(extra))
for x in extra:
    print("  ", x)
