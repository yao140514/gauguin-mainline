#!/usr/bin/env python3
"""gauguin DTS: PM7250B OTG 5V 输出（幂等，v4）

history:
  v1  include 整个 pm7250b.dtsi → 与 rmtfs 缺失叠加，WiFi 消失
  v2  手写 pmic@2 + vbus，但设了 regulator-min/max-microvolt
  v3  暫緩（误判为 SID 问题）
  v4  确认 SID 2 正确：日志是 regulator_register 返回 -22（regmap 缺失会是
      -ENOENT）。qcom_usb_vbus 的 pm8150b 资源是固定 5V（n_voltages=0），
      在 DTS 里设 min/max 反而让 regulator_register 校验失败。去掉即可。

用法:
    python3 patch_charger_dts.py <sm7225-xiaomi-gauguin.dts>
"""
import pathlib
import sys

MARK = "gauguin pm7250b otg v5"

path = pathlib.Path(sys.argv[1] if len(sys.argv) > 1
                    else "arch/arm64/boot/dts/qcom/sm7225-xiaomi-gauguin.dts")
src = path.read_text()

if MARK in src:
    print("otg dts already applied")
    sys.exit(0)

# 清理旧版（v2 的 pmic@2 节点 / v3 注释）——它们可能残留
NODE = """
/* """ + MARK + """: PM7250B (SPMI USID 2) 的 SMB5 OTG 升压，
 * 固定 5V 输出，不设 regulator-min/max（驱动 n_voltages=0）。
 * 只声明 vbus 一个子节点，不引入 adc/temp/gpio/typec。
 */
&spmi_bus {
\tpmic@2 {
\t\tcompatible = "qcom,pm7250b", "qcom,spmi-pmic";
\t\treg = <2 SPMI_USID>;
\t\t#address-cells = <1>;
\t\t#size-cells = <0>;

\t\tpm7250b_vbus: usb-vbus-regulator@1100 {
\t\t\tcompatible = "qcom,pm7250b-vbus-reg",
\t\t\t\t     "qcom,pm8150b-vbus-reg";
\t\t\treg = <0x1100>;
\t\t\tstatus = "okay";
\t\t};
\t};
};

/* userspace 可控的 OTG 5V 开关：
 * echo 1 > /sys/devices/platform/regulator-otg-vbus/state
 */
/ {
\totg_vbus_out: regulator-otg-vbus {
\t\tcompatible = "regulator-output";
\t\tvout-supply = <&pm7250b_vbus>;
\t};
};
"""

path.write_text(src.rstrip("\n") + "\n" + NODE)
print("pm7250b otg dts v4 applied")
