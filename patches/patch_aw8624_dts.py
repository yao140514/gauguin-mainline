#!/usr/bin/env python3
"""给 gauguin DTS 追加 AW8624 触觉节点（幂等）

用法:
    python3 patch_aw8624_dts.py <sm7225-xiaomi-gauguin.dts>

参数取自下游 gauguin-sm6350.dtsi（仅驱动实际解析的标量）。
i2c10 = 下游 qupv3_se10_i2c (i2c@990000, gpio4/5)。
"""
import pathlib
import sys

MARK = "awinic,aw8624_haptic"

path = pathlib.Path(sys.argv[1] if len(sys.argv) > 1
                    else "arch/arm64/boot/dts/qcom/sm7225-xiaomi-gauguin.dts")
src = path.read_text()

if MARK in src:
    print("aw8624 dts already applied")
    sys.exit(0)

NODE = """
/* AW8624 触觉：i2c10@0x5a，reset=gpio49，irq=gpio53
 * 参数取自下游 gauguin-sm6350.dtsi（仅驱动实际解析的标量）
 */
&i2c10 {
\tstatus = "okay";
\tclock-frequency = <400000>;

\thaptics@5a {
\t\tcompatible = "awinic,aw8624_haptic";
\t\treg = <0x5a>;

\t\treset-gpios = <&tlmm 49 GPIO_ACTIVE_HIGH>;
\t\tirq-gpios = <&tlmm 53 GPIO_ACTIVE_HIGH>;

\t\tvib_f0_pre = <2050>;
\t\tvib_f0_cali_percen = <7>;
\t\tvib_cont_drv_lev = <106>;
\t\tvib_cont_drv_lvl_ov = <155>;
\t\tvib_cont_td = <0xf06c>;
\t\tvib_cont_zc_thr = <0x08f8>;
\t\tvib_cont_num_brk = <3>;
\t\tvib_f0_coeff = <260>;
\t\tvib_f0_trace_parameter = <9 5 1 15>;
\t\tvib_bemf_config = <0 8 3 0xf8>;
\t\tvib_tset = <0x11>;
\t\tvib_r_spare = <0x68>;
\t\tvib_effect_id_boundary = <10>;
\t\tvib_gain_flag = <1>;
\t\tvib_effect_max = <170>;
\t\tvib_func_parameter1 = <1>;
\t};
};
"""

path.write_text(src.rstrip("\n") + "\n" + NODE)
print("aw8624 dts node appended")
