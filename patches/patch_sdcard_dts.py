#!/usr/bin/env python3
"""gauguin DTS: 启用 microSD 卡槽 sdhc_2（幂等）

下游 gauguin-sm6350.dtsi:
  &sdhc_2 { vdd = L9E(2.96V), vdd-io = L6E(1.8V),
            cd-gpios = <&tlmm 94 GPIO_ACTIVE_HIGH> }
主线属性名为 vmmc-supply / vqmmc-supply。

用法:
    python3 patch_sdcard_dts.py <sm7225-xiaomi-gauguin.dts>
"""
import pathlib
import sys

MARK = "gauguin sdhc2 microsd v1"

path = pathlib.Path(sys.argv[1] if len(sys.argv) > 1
                    else "arch/arm64/boot/dts/qcom/sm7225-xiaomi-gauguin.dts")
src = path.read_text()

if MARK in src:
    print("sdhc2 already applied")
    sys.exit(0)

NODE = """
/* """ + MARK + """: microSD 卡槽（下游 vdd=L9E, vdd-io=L6E, CD=tlmm94） */
&sdhc_2 {
\tstatus = "okay";
\tvmmc-supply = <&vreg_l9e>;
\tvqmmc-supply = <&vreg_l6e>;
\tcd-gpios = <&tlmm 94 GPIO_ACTIVE_HIGH>;
\tbus-width = <4>;
};
"""

path.write_text(src.rstrip("\n") + "\n" + NODE)
print("sdhc2 microsd patch applied")
