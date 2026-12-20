#!/usr/bin/env python3
"""gauguin DTS: 修正 TX/麦克风 audio-routing —— TX SWR_ADC2 ← ADC2_OUTPUT（幂等 v1）

根因（tx5 实测，录音 0.10s 时 DAPM）：txmacro TX SWR_ADC2 On，但 codec ADC2/ADC2_OUTPUT/MIC BIAS3 全 Off。
因为 DTS audio-routing 写的是 "TX SWR_ADC1", "ADC2_OUTPUT"（错位：ADC2 输出应给 TX SWR_ADC2，
vendor gauguin-audio-overlay 同款 "TX SWR_ADC2", "ADC2_OUTPUT"）→ DAPM 无法沿链上电 codec ADC2。
本补丁把该路由改为 "TX SWR_ADC2", "ADC2_OUTPUT"。
"""
import pathlib
import shutil
import sys
import time

MARK = "gauguin tx routing v1"
path = pathlib.Path(sys.argv[1] if len(sys.argv) > 1
                    else "arch/arm64/boot/dts/qcom/sm7225-xiaomi-gauguin.dts")
src = path.read_text()
if MARK in src:
    print("tx routing v1 already applied")
    sys.exit(0)

old = '\t\t\t"TX SWR_ADC1", "ADC2_OUTPUT";\n'
new = '\t\t\t"TX SWR_ADC2", "ADC2_OUTPUT"; /* ' + MARK + ': was TX SWR_ADC1 */\n'
if old not in src:
    # 也兼容不同缩进
    old2 = '"TX SWR_ADC1", "ADC2_OUTPUT"'
    if old2 not in src:
        sys.exit("!! 找不到 TX SWR_ADC1/ADC2_OUTPUT 路由锚点")
    src = src.replace(old2, '"TX SWR_ADC2", "ADC2_OUTPUT" /* ' + MARK + ' */', 1)
else:
    src = src.replace(old, new, 1)

bak = path.with_name(path.name + ".bak-txrouting-" + time.strftime("%m%d-%H%M%S"))
shutil.copy2(path, bak)
path.write_text(src)
print("tx routing v1 applied, backup:", bak)
