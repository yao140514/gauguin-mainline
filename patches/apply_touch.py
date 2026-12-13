# gauguin 触摸（Novatek NT36672C SPI）集成脚本
#
# 1. sm6350.dtsi: 增加 spi0（GENI SE0，0x880000）节点、qup00 引脚 pinctrl
#    以及触摸 INT/RESET 引脚 pinctrl（与 vendor 完全一致）
# 2. gauguin DTS: 增加触摸节点，启用 qupv3_id_0/spi0
# 3. drivers/input/touchscreen: 注册驱动
#
# 中断语义（来自 vendor gauguin-sm6350.dtsi）：
#   novatek,irq-gpio = <&tlmm 22 0x2001>   -> IRQF_TRIGGER_RISING | IRQF_ONESHOT
#   ts_int_active: gpio22, bias-pull-down   -> 空闲低电平，有报点时拉高
#   ts_reset_active: gpio21, bias-pull-up   -> 复位高有效
#
# 幂等：已存在则跳过/就地纠正。用法: python3 apply_touch.py <内核源码根目录>
import pathlib
import sys

ROOT = pathlib.Path(sys.argv[1] if len(sys.argv) > 1 else ".")
SMDTSI = ROOT / "arch/arm64/boot/dts/qcom/sm6350.dtsi"
GAUGUIN = ROOT / "arch/arm64/boot/dts/qcom/sm7225-xiaomi-gauguin.dts"
KCONFIG = ROOT / "drivers/input/touchscreen/Kconfig"
MAKEFILE = ROOT / "drivers/input/touchscreen/Makefile"

TOUCH_NODE = """	touchscreen@0 {
		compatible = "novatek,nt36672c-spi";
		reg = <0>;
		spi-max-frequency = <10000000>;
		pinctrl-names = "default";
		pinctrl-0 = <&ts_int_default &ts_reset_default>;
		reset-gpios = <&tlmm 21 GPIO_ACTIVE_HIGH>;
		irq-gpios = <&tlmm 22 GPIO_ACTIVE_HIGH>;
		interrupt-parent = <&tlmm>;
		interrupts-extended = <&tlmm 22 IRQ_TYPE_EDGE_RISING>;
	};"""

def patch_sm6350():
    s = SMDTSI.read_text()
    changed = False

    if "spi0: spi@880000" not in s:
        anchor = """			uart1: serial@884000 {"""
        node = """			spi0: spi@880000 {
					compatible = "qcom,geni-spi";
					reg = <0x0 0x00880000 0x0 0x4000>;
					clock-names = "se";
					clocks = <&gcc GCC_QUPV3_WRAP0_S0_CLK>;
					pinctrl-names = "default";
					pinctrl-0 = <&qup_spi0_default>;
					interrupts = <GIC_SPI 601 IRQ_TYPE_LEVEL_HIGH>;
					dmas = <&gpi_dma0 0 0 QCOM_GPI_SPI>,
					       <&gpi_dma0 1 0 QCOM_GPI_SPI>;
					dma-names = "tx", "rx";
					#address-cells = <1>;
					#size-cells = <0>;
					interconnects = <&clk_virt MASTER_QUP_CORE_0 0 &clk_virt SLAVE_QUP_CORE_0 0>,
							<&gem_noc MASTER_AMPSS_M0 0 &config_noc SLAVE_QUP_0 0>,
							<&aggre1_noc MASTER_QUP_0 0 &clk_virt SLAVE_EBI_CH0 0>;
					interconnect-names = "qup-core", "qup-config", "qup-memory";
					status = "disabled";
				};

"""
        assert s.count(anchor) == 1, "uart1 anchor != 1"
        s = s.replace(anchor, node + anchor, 1)
        changed = True
        print("sm6350.dtsi: spi0 节点已插入")
    else:
        print("sm6350.dtsi: spi0 已存在")

    if "qup_spi0_default:" not in s:
        pin_anchor = """			qup_i2c2_default: qup-i2c2-default-state {"""
        pin_node = """			qup_spi0_default: qup-spi0-default-state {
					pins = "gpio0", "gpio1", "gpio2", "gpio3";
					function = "qup00";
					drive-strength = <6>;
					bias-disable;
				};

"""
        assert s.count(pin_anchor) == 1, "i2c2 pinctrl anchor != 1"
        s = s.replace(pin_anchor, pin_node + pin_anchor, 1)
        changed = True
        print("sm6350.dtsi: qup_spi0_default 已插入")

    if "ts-int-default-state" not in s:
        ts_anchor = """			qup_spi0_default: qup-spi0-default-state {"""
        ts_node = """			ts_int_default: ts-int-default-state {
				pins = "gpio22";
				function = "gpio";
				drive-strength = <16>;
				bias-pull-down;	/* INT 空闲低电平，有效为高 */
			};

			ts_reset_default: ts-reset-default-state {
				pins = "gpio21";
				function = "gpio";
				drive-strength = <16>;
				bias-pull-up;
			};

"""
        assert s.count(ts_anchor) == 1, "qup_spi0_default anchor != 1"
        s = s.replace(ts_anchor, ts_node + ts_anchor, 1)
        changed = True
        print("sm6350.dtsi: ts_int_default / ts_reset_default 已插入")
    else:
        print("sm6350.dtsi: 触摸引脚 pinctrl 已存在")

    if changed:
        SMDTSI.write_text(s)


def patch_gauguin():
    s = GAUGUIN.read_text()

    if "&spi0 {" not in s:
        old_tlmm = """&tlmm {
	gpio-reserved-ranges = <13 4>, <45 2>, <56 2>;
};"""
        new_tlmm = """&tlmm {
	gpio-reserved-ranges = <13 4>, <45 2>, <56 2>;
};

&qupv3_id_0 {
	status = "okay";
};

/*
 * Novatek NT36672C on GENI SE0.  The INT pin idles LOW (bias-pull-down)
 * and is pulsed HIGH for every pending report, hence edge-rising; reading
 * the event buffer acknowledges the report.
 */
&spi0 {
	status = "okay";
};"""
        assert s.count(old_tlmm) == 1, "tlmm anchor != 1"
        s = s.replace(old_tlmm, new_tlmm, 1)
        print("gauguin DTS: qupv3_id_0 / spi0 已启用")
    else:
        print("gauguin DTS: spi0 已启用")

    if "touchscreen@0" not in s:
        anchor = """&spi0 {
	status = "okay";
};"""
        assert s.count(anchor) == 1, "&spi0 anchor != 1"
        s = s.replace(anchor,
                      "&spi0 {\n\tstatus = \"okay\";\n\n" + TOUCH_NODE + "\n};",
                      1)
        print("gauguin DTS: 触摸节点已插入")
    else:
        # 就地纠正历史版本写下的低有效/电平触发配置
        before = s
        s = s.replace("irq-gpios = <&tlmm 22 GPIO_ACTIVE_LOW>;",
                      "irq-gpios = <&tlmm 22 GPIO_ACTIVE_HIGH>;")
        for old in ("IRQ_TYPE_EDGE_FALLING", "IRQ_TYPE_LEVEL_LOW"):
            s = s.replace(
                "interrupts-extended = <&tlmm 22 %s>;" % old,
                "interrupts-extended = <&tlmm 22 IRQ_TYPE_EDGE_RISING>;")
        if "pinctrl-0 = <&ts_int_default &ts_reset_default>;" not in s:
            s = s.replace(
                "\t\tspi-max-frequency = <10000000>;\n\t\treset-gpios",
                "\t\tspi-max-frequency = <10000000>;\n"
                "\t\tpinctrl-names = \"default\";\n"
                "\t\tpinctrl-0 = <&ts_int_default &ts_reset_default>;\n"
                "\t\treset-gpios", 1)
        print("gauguin DTS: 触摸节点%s" %
              ("已纠正（上升沿/高有效）" if s != before else "配置已是最新"))

    GAUGUIN.write_text(s)


def patch_build():
    k = KCONFIG.read_text()
    if "TOUCHSCREEN_NOVATEK_NT36672C_SPI" not in k:
        k += """
config TOUCHSCREEN_NOVATEK_NT36672C_SPI
	tristate "Novatek NT36672C SPI touchscreen (gauguin bring-up)"
	depends on SPI
	help
	  Say Y here to enable the Novatek NT36672C SPI touch controller
	  found on the Xiaomi gauguin (SM7225).
"""
        KCONFIG.write_text(k)
        print("Kconfig: 已注册")
    else:
        print("Kconfig: 已存在")

    m = MAKEFILE.read_text()
    entry = "obj-$(CONFIG_TOUCHSCREEN_NOVATEK_NT36672C_SPI)\t+= novatek-nt36672c-spi.o\n"
    if "novatek-nt36672c-spi.o" not in m:
        MAKEFILE.write_text(m + entry)
        print("Makefile: 已注册")
    else:
        print("Makefile: 已存在")


patch_sm6350()
patch_gauguin()
patch_build()
print("DONE")
