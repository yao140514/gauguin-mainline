import pathlib, sys

# ---------- 1) build-gauguin.sh: 开 NFC 配置 ----------
p = pathlib.Path('/home/yao14/gauguin/scripts/build-gauguin.sh')
s = p.read_text()
mark = 'NFC_NXP_NCI_I2C'
if mark in s:
    print('build script: already patched')
else:
    old = "    --enable BT_HCIUART_SERDEV\n"
    new = ("    --enable BT_HCIUART_SERDEV \\\n"
           "    --enable NFC --enable NFC_NCI --enable NFC_NXP_NCI --enable NFC_NXP_NCI_I2C\n")
    if old not in s:
        print('build script: anchor NOT FOUND')
        sys.exit(1)
    s = s.replace(old, new, 1)
    p.write_text(s)
    print('build script: patched')

# ---------- 2) DTS: i2c8 + nfc@28 ----------
p2 = pathlib.Path('/home/yao14/gauguin/linux-7.3.7/arch/arm64/boot/dts/qcom/sm7225-xiaomi-gauguin.dts')
s2 = p2.read_text()
mark2 = 'gauguin NFC v1'
if mark2 in s2:
    print('dts: already patched')
else:
    addition = """

/* gauguin NFC v1: NXP SN100U on i2c8 (qupv3_se8_i2c @988000), addr 0x28
 * GPIO: irq=gpio9(level high), ven(en)=gpio6, firm=gpio8; clkreq=gpio7 未接
 */
&i2c8 {
	status = "okay";
	clock-frequency = <400000>;

	nfc@28 {
		compatible = "nxp,nxp-nci-i2c";
		reg = <0x28>;
		interrupt-parent = <&tlmm>;
		interrupts = <9 IRQ_TYPE_LEVEL_HIGH>;
		enable-gpios = <&tlmm 6 GPIO_ACTIVE_HIGH>;
		firmware-gpios = <&tlmm 8 GPIO_ACTIVE_HIGH>;
	};
};
"""
    s2 = s2 + addition
    p2.write_text(s2)
    print('dts: patched')

print('ALL_OK')
