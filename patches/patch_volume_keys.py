#!/usr/bin/env python3
"""gauguin 音量键 v1：pm6350 gpio2 = 音量上（gpio-keys），pm6350 resin = 音量下。
参考下游 gauguin-sm6350.dtsi：
  vol_up: gpios = <&pm6350_gpios 2 GPIO_ACTIVE_LOW>; linux,code = <KEY_VOLUMEUP>;
          pinctrl key_vol_up_default: pins="gpio2"; function normal; input-enable;
          bias-pull-up; power-source = <0>;
  resin: 下游 PON_POWER_ON_TYPE_RESIN（音量下键）
幂等：已有 "gauguin volume keys v1" 标记则跳过。
"""
import pathlib
import sys

path = pathlib.Path(sys.argv[1])
text = path.read_text()

if 'gauguin volume keys v1' in text:
    print('volume keys patch: already applied')
    sys.exit(0)

# 需要 PMIC_GPIO_FUNC_NORMAL / KEY_VOLUMEUP / KEY_VOLUMEDOWN 宏
for header in ('dt-bindings/pinctrl/qcom,pmic-gpio.h', 'dt-bindings/input/input.h'):
    if header not in text:
        anchor = '#include <dt-bindings/gpio/gpio.h>'
        if anchor not in text:
            print('!! gpio.h include anchor not found')
            sys.exit(1)
        text = text.replace(anchor, anchor + '\n#include <' + header + '>', 1)

add = '''
/* gauguin volume keys v1: 音量上 = pm6350_gpios gpio2（下拉有效）, 音量下 = pm6350 resin
 * 下游参考 gauguin-sm6350.dtsi：vol_up gpios=<&pm6350_gpios 2 GPIO_ACTIVE_LOW>；
 * key_vol_up_default: gpio2/normal/input-enable/bias-pull-up/power-source <0>
 */
&pm6350_gpios {
	key_vol_up {
		key_vol_up_default: key_vol_up_default {
			pins = "gpio2";
			function = PMIC_GPIO_FUNC_NORMAL;
			input-enable;
			bias-pull-up;
			power-source = <0>;
		};
	};
};

&pm6350_resin {
	linux,code = <KEY_VOLUMEDOWN>;
	status = "okay";
};

/ {
	gpio-keys {
		compatible = "gpio-keys";
		pinctrl-names = "default";
		pinctrl-0 = <&key_vol_up_default>;

		vol-up {
			label = "Volume Up";
			linux,code = <KEY_VOLUMEUP>;
			gpios = <&pm6350_gpios 2 GPIO_ACTIVE_LOW>;
			debounce-interval = <15>;
			wakeup-source;
		};
	};
};
'''
text = text.rstrip() + '\n' + add
path.write_text(text)
print('volume keys patch applied')
