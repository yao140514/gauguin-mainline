#!/usr/bin/env python3
"""gauguin DTS: 内部音频（WCD9375 + LPASS 宏 + SoundWire）（幂等 v3）

下游 lagoon/gauguin 的音频寄存器地址与主线 sm8250 LPASS 一致，复用主线驱动：
  va_macro@3370000 / rx_macro@3200000 / tx_macro@3220000
  swr1@3210000(rx, GIC_SPI 297) / swr2@3230000(tx, GIC_SPI 296)
供电（下游 L11A/L14A/BOB -> 主线 vreg_l11a/vreg_l14a/vreg_bob），
wcd937x 复位脚 TLMM gpio83。
"""
import pathlib
import sys

MARK = "gauguin sound codec v3"

path = pathlib.Path(sys.argv[1] if len(sys.argv) > 1
                    else "arch/arm64/boot/dts/qcom/sm7225-xiaomi-gauguin.dts")
src = path.read_text()

if MARK in src:
    print("sound codec already applied")
    sys.exit(0)

NODE = """
/* """ + MARK + """: 内部音频——WCD9375 codec + LPASS va/rx/tx 宏 + SWR1/SWR2
 * 地址/中断来自下游 lagoon 配置，与主线 sm8250 布局一致。
 */
&lpass_tlmm {
\trx_swr_active: rx-swr-active-state {
\t\tclk-pins {
\t\t\tpins = "gpio3";
\t\t\tfunction = "swr_rx_clk";
\t\t\tdrive-strength = <8>;
\t\t\tbias-disable;
\t\t};
\t\tdata-pins {
\t\t\tpins = "gpio4";
\t\t\tfunction = "swr_rx_data";
\t\t\tdrive-strength = <8>;
\t\t\tbias-disable;
\t\t};
\t};

\ttx_swr_active: tx-swr-active-state {
\t\tclk-pins {
\t\t\tpins = "gpio0";
\t\t\tfunction = "swr_tx_clk";
\t\t\tdrive-strength = <8>;
\t\t\tbias-disable;
\t\t};
\t\tdata-pins {
\t\t\tpins = "gpio1";
\t\t\tfunction = "swr_tx_data";
\t\t\tdrive-strength = <8>;
\t\t\tbias-disable;
\t\t};
\t};
};

&tlmm {
\twcd_default: wcd-reset-state {
\t\tpins = "gpio83";
\t\tfunction = "gpio";
\t};
};

&soc {
\tvamacro: codec@3370000 {
\t\tcompatible = "qcom,sm8250-lpass-va-macro";
\t\treg = <0x0 0x03370000 0x0 0x1000>;
\t\tclocks = <&q6afecc LPASS_CLK_ID_TX_CORE_MCLK LPASS_CLK_ATTRIBUTE_COUPLE_NO>,
\t\t\t <&q6afecc LPASS_HW_MACRO_VOTE LPASS_CLK_ATTRIBUTE_COUPLE_NO>,
\t\t\t <&q6afecc LPASS_HW_DCODEC_VOTE LPASS_CLK_ATTRIBUTE_COUPLE_NO>;
\t\tclock-names = "mclk", "macro", "dcodec";
\t\t#clock-cells = <0>;
\t\tclock-output-names = "fsgen";
\t\t#sound-dai-cells = <1>;
\t};

\trxmacro: rxmacro@3200000 {
\t\tcompatible = "qcom,sm8250-lpass-rx-macro";
\t\treg = <0x0 0x03200000 0x0 0x1000>;
\t\tpinctrl-names = "default";
\t\tpinctrl-0 = <&rx_swr_active>;
\t\tclocks = <&q6afecc LPASS_CLK_ID_TX_CORE_MCLK LPASS_CLK_ATTRIBUTE_COUPLE_NO>,
\t\t\t <&q6afecc LPASS_CLK_ID_TX_CORE_NPL_MCLK LPASS_CLK_ATTRIBUTE_COUPLE_NO>,
\t\t\t <&q6afecc LPASS_HW_MACRO_VOTE LPASS_CLK_ATTRIBUTE_COUPLE_NO>,
\t\t\t <&q6afecc LPASS_HW_DCODEC_VOTE LPASS_CLK_ATTRIBUTE_COUPLE_NO>,
\t\t\t <&vamacro>;
\t\tclock-names = "mclk", "npl", "macro", "dcodec", "fsgen";
\t\t#clock-cells = <0>;
\t\tclock-output-names = "mclk";
\t\t#sound-dai-cells = <1>;
\t};

\ttxmacro: txmacro@3220000 {
\t\tcompatible = "qcom,sm8250-lpass-tx-macro";
\t\treg = <0x0 0x03220000 0x0 0x1000>;
\t\tpinctrl-names = "default";
\t\tpinctrl-0 = <&tx_swr_active>;
\t\tclocks = <&q6afecc LPASS_CLK_ID_TX_CORE_MCLK LPASS_CLK_ATTRIBUTE_COUPLE_NO>,
\t\t\t <&q6afecc LPASS_CLK_ID_TX_CORE_NPL_MCLK LPASS_CLK_ATTRIBUTE_COUPLE_NO>,
\t\t\t <&q6afecc LPASS_HW_MACRO_VOTE LPASS_CLK_ATTRIBUTE_COUPLE_NO>,
\t\t\t <&q6afecc LPASS_HW_DCODEC_VOTE LPASS_CLK_ATTRIBUTE_COUPLE_NO>,
\t\t\t <&vamacro>;
\t\tclock-names = "mclk", "npl", "macro", "dcodec", "fsgen";
\t\t#clock-cells = <0>;
\t\tclock-output-names = "mclk";
\t\t#sound-dai-cells = <1>;
\t};

\tswr1: soundwire@3210000 {
\t\tcompatible = "qcom,soundwire-v1.5.1";
\t\treg = <0x0 0x03210000 0x0 0x2000>;
\t\tinterrupts = <GIC_SPI 297 IRQ_TYPE_LEVEL_HIGH>;
\t\tclocks = <&rxmacro>;
\t\tclock-names = "iface";
\t\tlabel = "RX";
\t\tqcom,din-ports = <0>;
\t\tqcom,dout-ports = <5>;
\t\tqcom,ports-sinterval-low = /bits/ 8 <0x03 0x1f 0x1f 0x07 0x00>;
\t\tqcom,ports-offset1 = /bits/ 8 <0x00 0x00 0x0b 0x01 0x00>;
\t\tqcom,ports-offset2 = /bits/ 8 <0x00 0x00 0x0b 0x00 0x00>;
\t\tqcom,ports-hstart = /bits/ 8 <0xff 0x03 0xff 0xff 0xff>;
\t\tqcom,ports-hstop = /bits/ 8 <0xff 0x06 0xff 0xff 0xff>;
\t\tqcom,ports-word-length = /bits/ 8 <0x01 0x07 0x04 0xff 0xff>;
\t\tqcom,ports-block-pack-mode = /bits/ 8 <0xff 0x00 0x01 0xff 0xff>;
\t\tqcom,ports-lane-control = /bits/ 8 <0x01 0x00 0x00 0x00 0x00>;
\t\tqcom,ports-block-group-count = /bits/ 8 <0xff 0xff 0xff 0xff 0x00>;
\t\t#sound-dai-cells = <1>;
\t\t#address-cells = <2>;
\t\t#size-cells = <0>;
\t\tstatus = "okay";

\t\twcd937x_rx: codec@0,4 {
\t\t\tcompatible = "sdw20217010a00";
\t\t\treg = <0 4>;
\t\t\tqcom,rx-port-mapping = <1 2 3 4 5>;
\t\t\tqcom,rx-channel-mapping = /bits/ 8 <1 2 1 1 2 1 1 2>;
\t\t};
\t};

\tswr2: soundwire@3230000 {
\t\tcompatible = "qcom,soundwire-v1.5.1";
\t\treg = <0x0 0x03230000 0x0 0x2000>;
\t\tinterrupts = <GIC_SPI 296 IRQ_TYPE_LEVEL_HIGH>;
\t\tclocks = <&txmacro>;
\t\tclock-names = "iface";
\t\tlabel = "TX";
\t\tqcom,din-ports = <5>;
\t\tqcom,dout-ports = <0>;
\t\tqcom,ports-sinterval-low = /bits/ 8 <0xff 0x01 0x01 0x03 0x03>;
\t\tqcom,ports-offset1 = /bits/ 8 <0xff 0x01 0x00 0x02 0x00>;
\t\tqcom,ports-offset2 = /bits/ 8 <0xff 0x00 0x00 0x00 0x00>;
\t\tqcom,ports-block-pack-mode = /bits/ 8 <0xff 0xff 0xff 0xff 0xff>;
\t\tqcom,ports-hstart = /bits/ 8 <0xff 0xff 0xff 0xff 0xff>;
\t\tqcom,ports-hstop = /bits/ 8 <0xff 0xff 0xff 0xff 0xff>;
\t\tqcom,ports-word-length = /bits/ 8 <0xff 0xff 0xff 0xff 0xff>;
\t\tqcom,ports-block-group-count = /bits/ 8 <0xff 0xff 0xff 0xff 0xff>;
\t\tqcom,ports-lane-control = /bits/ 8 <0xff 0x00 0x01 0x00 0x01>;
\t\t#sound-dai-cells = <1>;
\t\t#address-cells = <2>;
\t\t#size-cells = <0>;
\t\tstatus = "okay";

\t\twcd937x_tx: codec@0,3 {
\t\t\tcompatible = "sdw20217010a00";
\t\t\treg = <0 3>;
\t\t\tqcom,tx-port-mapping = <1 1 2 3>;
\t\t\tqcom,tx-channel-mapping = /bits/ 8 <1 2 1 1 2 3 3 4 1 2 3 4>;
\t\t};
\t};
};

/ {
\twcd9370: audio-codec-0 {
\t\tcompatible = "qcom,wcd9375-codec";
\t\tpinctrl-names = "default";
\t\tpinctrl-0 = <&wcd_default>;
\t\treset-gpios = <&tlmm 83 GPIO_ACTIVE_LOW>;
\t\tvdd-buck-supply = <&vreg_l14a>;
\t\tvdd-rxtx-supply = <&vreg_l11a>;
\t\tvdd-px-supply = <&vreg_l11a>;
\t\tvdd-mic-bias-supply = <&vreg_bob>;
\t\tqcom,micbias1-microvolt = <2750000>;
\t\tqcom,micbias2-microvolt = <2750000>;
\t\tqcom,micbias3-microvolt = <2750000>;
\t\tqcom,micbias4-microvolt = <2750000>;
\t\tqcom,rx-device = <&wcd937x_rx>;
\t\tqcom,tx-device = <&wcd937x_tx>;
\t\t#sound-dai-cells = <1>;
\t};
};

&sound {
\twcd-playback-dai-link {
\t\tlink-name = "WCD Playback";

\t\tcodec {
\t\t\tsound-dai = <&wcd9370 0>, <&swr1 0>, <&rxmacro 0>;
\t\t};

\t\tcpu {
\t\t\tsound-dai = <&q6afedai RX_CODEC_DMA_RX_0>;
\t\t};

\t\tplatform {
\t\t\tsound-dai = <&q6routing>;
\t\t};
\t};

\twcd-capture-dai-link {
\t\tlink-name = "WCD Capture";

\t\tcodec {
\t\t\tsound-dai = <&wcd9370 1>, <&swr2 1>, <&txmacro 0>;
\t\t};

\t\tcpu {
\t\t\tsound-dai = <&q6afedai TX_CODEC_DMA_TX_3>;
\t\t};

\t\tplatform {
\t\t\tsound-dai = <&q6routing>;
\t\t};
\t};
};
"""

path.write_text(src.rstrip("\n") + "\n" + NODE)
print("sound codec patch applied")
