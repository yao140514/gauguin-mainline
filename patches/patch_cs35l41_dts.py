#!/usr/bin/env python3
"""gauguin DTS: CS35L41 扬声器（i2c7@0x40）+ LPASS TERTIARY MI2S2 播放通路（幂等 v1）

下游参考：
- ack gauguin-sm6350.dtsi L598-640: cs35l41@40（IRQ gpio12、reset gpio47 共享、
  boost-peak 4000mA / ind 1000nH / cap 15uF、right-channel-amp、gpio-config2 src=4 output）
- ack gauguin-pinctrl.dtsi: gpio12 pull-up input；gpio72=clk / gpio74=ws / gpio73=dout /
  gpio60=din 功能 mi2s_2（8mA，bias-disable）
- ack gauguin-audio-overlay.dtsi: dai_mi2s2 rx-lines=1 / tert-mi2s gpios

主线接入（playback: aplay -D plughw:0,0 -> q6asm MM1 -> ADM -> AFE TERTIARY_MI2S_RX
  -> LPASS MI2S2 引脚 -> CS35L41 SDIN -> 扬声器）：
- &i2c7 启用 + cirrus,cs35l41（VA/VP 用 regulator-fixed 占位，硬件供电由 bootloader 常开）
- &tlmm 新 pinctrl：cs35l41_rst_default / cs35l41_int_default / tert_mi2s2_default
- &q6afe pinctrl-0 = tert_mi2s2_default（q6afe 驱动 probe 时即切 mi2s_2）
- &q6afedai dai@14（0x14=20=TERTIARY_MI2S_RX）qcom,sd-lines=<0>（SD0 单线）
- &sound 加 mi2s2-playback-dai-link（cpu=q6afedai TERTIARY_MI2S_RX、codec=cs35l41_spk 0、
  platform=q6routing）
"""
import pathlib
import sys

MARK = "gauguin cs35l41 + mi2s2 v1"

path = pathlib.Path(sys.argv[1] if len(sys.argv) > 1
                    else "arch/arm64/boot/dts/qcom/sm7225-xiaomi-gauguin.dts")
src = path.read_text()

if MARK in src:
    print("cs35l41 dts v1 already applied")
    sys.exit(0)

BLOCK = r'''
/* gauguin cs35l41 + mi2s2 v1: 扬声器 CS35L41@i2c7 0x40 + LPASS TERTIARY MI2S2
 * 引脚/参数取自下游 gauguin-sm6350.dtsi / gauguin-pinctrl.dtsi（详见
 * patches/patch_cs35l41_dts.py 注释）。听筒(@0x41, IRQ gpio48)后续再加。
 */
/ {
	cs35l41_va: regulator-cs35l41-va {
		compatible = "regulator-fixed";
		regulator-name = "cs35l41_va";
		regulator-min-microvolt = <1800000>;
		regulator-max-microvolt = <1800000>;
	};

	cs35l41_vp: regulator-cs35l41-vp {
		compatible = "regulator-fixed";
		regulator-name = "cs35l41_vp";
		regulator-min-microvolt = <3300000>;
		regulator-max-microvolt = <3300000>;
	};
};

&tlmm {
	cs35l41_rst_default: cs35l41-rst-default {
		pins = "gpio47";
		function = "gpio";
		drive-strength = <2>;
		bias-pull-down;
	};

	cs35l41_int_default: cs35l41-int-default {
		pins = "gpio12";
		function = "gpio";
		drive-strength = <8>;
		bias-pull-up;
		input-enable;
	};

	tert_mi2s2_default: tert-mi2s2-default {
		pins = "gpio72", "gpio74", "gpio73", "gpio60";
		function = "mi2s_2";
		drive-strength = <8>;
		bias-disable;
	};
};

&q6afe {
	pinctrl-names = "default";
	pinctrl-0 = <&tert_mi2s2_default>;
};

&q6afedai {
	dai@14 {
		reg = <TERTIARY_MI2S_RX>;
		qcom,sd-lines = <0>;
	};
};

&i2c7 {
	status = "okay";
	clock-frequency = <400000>;

	cs35l41_spk: audio-codec@40 {
		compatible = "cirrus,cs35l41";
		reg = <0x40>;
		#sound-dai-cells = <1>;

		reset-gpios = <&tlmm 47 GPIO_ACTIVE_HIGH>;
		interrupt-parent = <&tlmm>;
		interrupts = <12 IRQ_TYPE_LEVEL_LOW>;
		pinctrl-names = "default";
		pinctrl-0 = <&cs35l41_rst_default &cs35l41_int_default>;

		VA-supply = <&cs35l41_va>;
		VP-supply = <&cs35l41_vp>;

		cirrus,boost-type = <0>;
		cirrus,boost-peak-milliamp = <4000>;
		cirrus,boost-ind-nanohenry = <1000>;
		cirrus,boost-cap-microfarad = <15>;
		cirrus,asp-sdout-hiz = <1>;
		cirrus,right-channel-amp;
		cirrus,gpio2-src-select = <4>;
		cirrus,gpio2-output-enable;
	};
};

&sound {
	mi2s2-playback-dai-link {
		link-name = "MI2S2 Playback";

		codec {
			sound-dai = <&cs35l41_spk 0>;
		};

		cpu {
			sound-dai = <&q6afedai TERTIARY_MI2S_RX>;
		};

		platform {
			sound-dai = <&q6routing>;
		};
	};
};
'''

src = src.rstrip("\n") + "\n" + BLOCK
path.write_text(src)
print("cs35l41 dts v1 applied")
