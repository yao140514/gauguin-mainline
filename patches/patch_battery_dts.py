#!/usr/bin/env python3
"""gauguin DTS: PM7250B ADC（电池电压/充电检测）+ battery power_supply 节点（幂等）

只声明 SPMI SID2 上的 adc@3100 与 VBAT_SNS/USB_IN_V_16 两个通道，
不 include 完整 pm7250b.dtsi（避免再次引入未知节点影响启动时序）。
另加 /battery 节点，供 gauguin-battery 驱动（drivers/power/supply）绑定。

用法:
    python3 patch_battery_dts.py <sm7225-xiaomi-gauguin.dts>

读取方式（设备上）:
    cat /sys/class/power_supply/battery/capacity
    cat /sys/class/power_supply/battery/voltage_now
"""
import pathlib
import sys

MARK = "gauguin battery psy v2"
OLD_MARK = "gauguin pm7250b adc vbat v1"

path = pathlib.Path(sys.argv[1] if len(sys.argv) > 1
                    else "arch/arm64/boot/dts/qcom/sm7225-xiaomi-gauguin.dts")
src = path.read_text()

if MARK in src:
    print("battery psy already applied")
    sys.exit(0)

# 需要 ADC5_VBAT_SNS / ADC5_USB_IN_V_16 宏
if "dt-bindings/iio/qcom,spmi-vadc.h" not in src:
    anchor = '#include <dt-bindings/regulator/qcom,rpmh-regulator.h>\n'
    if anchor not in src:
        sys.exit("!! 找不到 rpmh-regulator 头文件 include 锚点")
    src = src.replace(
        anchor,
        anchor + '#include <dt-bindings/iio/qcom,spmi-vadc.h>\n', 1)

# IRQ_TYPE_EDGE_RISING（adc5 probe 需要 EOC 中断）
if "interrupt-controller/irq.h" not in src:
    anchor2 = '#include <dt-bindings/gpio/gpio.h>\n'
    if anchor2 not in src:
        sys.exit("!! 找不到 gpio.h include 锚点")
    src = src.replace(
        anchor2,
        anchor2 + '#include <dt-bindings/interrupt-controller/irq.h>\n', 1)

ADC_NODE = """
/* """ + MARK + """: 电池电压采样 + USB 在线检测（PM7250B ADC），
 * 配合 gauguin-battery 驱动注册 /sys/class/power_supply/battery。
 */
&spmi_bus {
\tpmic@2 {
\t\tpm7250b_adc: adc@3100 {
\t\t\tcompatible = "qcom,spmi-adc5";
\t\t\treg = <0x3100>;
\t\t\t#address-cells = <1>;
\t\t\t#size-cells = <0>;
\t\t\t#io-channel-cells = <1>;
\t\t\tinterrupts = <2 0x31 0x0 IRQ_TYPE_EDGE_RISING>;
\t\t\tstatus = "okay";

\t\t\tchannel@84 {
\t\t\t\treg = <ADC5_VBAT_SNS>;
\t\t\t\tqcom,pre-scaling = <1 3>;
\t\t\t\tlabel = "vbat_sns";
\t\t\t};

\t\t\tchannel@8 {
\t\t\t\treg = <ADC5_USB_IN_V_16>;
\t\t\t\tqcom,pre-scaling = <1 16>;
\t\t\t\tlabel = "usb_in_v_div_16";
\t\t\t};
\t\t};
\t};
};

/* 电池 power_supply（驱动: drivers/power/supply/gauguin_battery.c） */
/ {
\tbattery {
\t\tcompatible = "xiaomi,gauguin-battery";
\t\tio-channels = <&pm7250b_adc ADC5_VBAT_SNS>,
\t\t\t      <&pm7250b_adc ADC5_USB_IN_V_16>;
\t\tio-channel-names = "vbat", "usb-in";
\t};
};
"""

if OLD_MARK in src:
    # 旧版（只声明 vbat）已在位：只补 USB_IN 通道，避免重复节点
    usb_chan = """
\t\t\tchannel@8 {
\t\t\t\treg = <ADC5_USB_IN_V_16>;
\t\t\t\tqcom,pre-scaling = <1 16>;
\t\t\t\tlabel = "usb_in_v_div_16";
\t\t\t};
"""
    anchor3 = "\t\t\t\tlabel = \"vbat_sns\";\n\t\t\t};\n"
    if anchor3 not in src:
        sys.exit("!! 找不到 channel@84 锚点，无法补 USB 通道")
    if "channel@8 {" not in src:
        src = src.replace(anchor3, anchor3 + usb_chan, 1)
    bat_node = """
/* """ + MARK + """: 电池 power_supply（驱动 gauguin_battery） */
/ {
\tbattery {
\t\tcompatible = "xiaomi,gauguin-battery";
\t\tio-channels = <&pm7250b_adc ADC5_VBAT_SNS>,
\t\t\t      <&pm7250b_adc ADC5_USB_IN_V_16>;
\t\tio-channel-names = "vbat", "usb-in";
\t};
};
"""
    path.write_text(src.rstrip("\n") + "\n" + bat_node)
    print("battery psy patch applied (upgrade from v1)")
    sys.exit(0)

path.write_text(src.rstrip("\n") + "\n" + ADC_NODE)
print("battery psy patch applied (fresh)")
