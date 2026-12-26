#!/usr/bin/env python3
"""修改 WSL 的 build-gauguin.sh：加入 CS35L41 DTS 补丁步骤 + CONFIG_SND_SOC_CS35L41_I2C=y。
先备份 .bak-cs35l41-<ts>。幂等。"""
import pathlib
import shutil
import sys
import time

p = pathlib.Path("/home/yao14/gauguin/scripts/build-gauguin.sh")
s = p.read_text()

if "patch_cs35l41_dts.py" in s:
    print("build script already patched for cs35l41")
    sys.exit(0)

bak = p.with_name(p.name + ".bak-cs35l41-" + time.strftime("%m%d-%H%M%S"))
shutil.copy2(p, bak)
print("backup:", bak)

# 1) 2.15 段落：插在 '# ---------- 3. 配置 ----------' 之前
anchor = "# ---------- 3. 配置 ----------\n"
if anchor not in s:
    sys.exit("!! 找不到配置段锚点")
seg = (
    "# ---------- 2.15 CS35L41 扬声器（i2c7@0x40）+ TERTIARY MI2S2 ----------\n"
    'log "2.15/6 CS35L41 扬声器（i2c7@0x40 + MI2S2）"\n'
    'python3 "$PATCH/patch_cs35l41_dts.py" "$DTS"\n'
    'grep -q "gauguin cs35l41 + mi2s2 v1" "$DTS" || { echo "!! CS35L41 DTS 补丁失败"; exit 1; }\n'
    "\n"
)
s = s.replace(anchor, seg + anchor, 1)

# 2) --enable SND_SOC_CS35L41_I2C：跟在 SND_SOC_LPASS_TX_MACRO 之后
old = "    --enable SND_SOC_LPASS_TX_MACRO \\\n"
if old not in s:
    sys.exit("!! 找不到 LPASS_TX_MACRO 锚点")
s = s.replace(old, old + "    --enable SND_SOC_CS35L41_I2C \\\n", 1)

# 3) for 检查列表加 SND_SOC_CS35L41_I2C
old = "SND_SOC_LPASS_RX_MACRO PINCTRL_SM6350_LPASS_LPI; do"
if old not in s:
    sys.exit("!! 找不到 for 检查列表锚点")
s = s.replace(old, "SND_SOC_LPASS_RX_MACRO SND_SOC_CS35L41_I2C PINCTRL_SM6350_LPASS_LPI; do", 1)

# 4) WM_ADSP 断言（select 进来）
anchor = 'grep -q "^CONFIG_QCOM_PD_MAPPER=y" .config || { echo "!! PD Mapper 未内建（WiFi wlan_pd 需要）"; exit 1; }\n'
if anchor not in s:
    sys.exit("!! 找不到 PD Mapper 断言锚点")
s = s.replace(anchor, anchor +
              'grep -q "^CONFIG_SND_SOC_CS35L41_I2C=y" .config || { echo "!! CS35L41 I2C 未内建"; exit 1; }\n'
              'grep -q "^CONFIG_SND_SOC_WM_ADSP=y" .config || { echo "!! WM_ADSP 未内建（CS35L41 依赖）"; exit 1; }\n', 1)

p.write_text(s)
print("build script patched for cs35l41")
