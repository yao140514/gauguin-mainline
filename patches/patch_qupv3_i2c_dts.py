#!/usr/bin/env python3
"""启用 qupv3_id_1 控制器（i2c10 所在总线，AW8624 用）（幂等）

用法:
    python3 patch_qupv3_i2c_dts.py <sm7225-xiaomi-gauguin.dts>

sm6350.dtsi 里 qupv3_id_1: geniqup@9c0000 默认 status = "disabled"，
只把子节点 i2c10 设 okay 不会 probe，必须同时打开父控制器。
"""
import pathlib
import sys

path = pathlib.Path(sys.argv[1] if len(sys.argv) > 1
                    else "arch/arm64/boot/dts/qcom/sm7225-xiaomi-gauguin.dts")
src = path.read_text()

if "&qupv3_id_1 {" in src:
    print("qupv3_id_1 already enabled")
    sys.exit(0)

NODE = """
/* i2c10（AW8624 触觉）所在 QUP 控制器，sm6350.dtsi 默认 disabled */
&qupv3_id_1 {
\tstatus = "okay";
};
"""

path.write_text(src.rstrip("\n") + "\n" + NODE)
print("qupv3_id_1 enabled")
