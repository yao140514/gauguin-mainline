#!/usr/bin/env python3
"""gauguin DTS: 内部音频修复（v4）——补 va dmic 采样率与 wcd937x MBHC 阈值（幂等）"""
import pathlib
import sys

MARK = "gauguin sound codec v4"

path = pathlib.Path(sys.argv[1] if len(sys.argv) > 1
                    else "arch/arm64/boot/dts/qcom/sm7225-xiaomi-gauguin.dts")
src = path.read_text()

if MARK in src:
    print("sound codec fix already applied")
    sys.exit(0)

NODE = """
/* """ + MARK + """: 补 va dmic 采样率 + wcd937x MBHC 阈值 */
&vamacro {
\tqcom,dmic-sample-rate = <600000>;
};

&wcd9370 {
\tqcom,mbhc-buttons-vthreshold-microvolt =
\t\t<75000 150000 237000 500000 500000 500000 500000 500000>;
\tqcom,mbhc-headset-vthreshold-microvolt = <1700000>;
\tqcom,mbhc-headphone-vthreshold-microvolt = <50000>;
};
"""

path.write_text(src.rstrip("\n") + "\n" + NODE)
print("sound codec fix applied")
