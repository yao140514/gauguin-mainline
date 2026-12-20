

---

## 续14（2026-12-19 12:4x）指纹 / NFC 只读调研（子任务）

**任务**：只读调研 gauguin 指纹与 NFC 的型号/总线/mainline 支持/适配方案，不改代码、不刷机。

**设备探测**：多次尝试 `192.168.0.56`（ping/ssh）均 `Destination Host Unreachable / PING_DOWN`（最后一次日志显示 12:13 刷 #113 后在线，随后失联），故本轮未能拿到设备实时 `/proc/device-tree`、`dmesg`、`i2c/spi` 枚举。
→ 改为「vendor 分区镜像 + 厂商内核源码」交叉取证；探测脚本已备好：`out/probe_fp_nfc.sh`（恢复在线后 `scp` 到 `/tmp` 执行即可）。

**关键证据（均为只读）**
- vendor 镜像 `/home/yao14/gauguin/tmp/vendor-gauguin.img`（ext4，`debugfs` 读取）：
  - `/build.prop`：`persist.vendor.fingerprint.type=side`、`persist.vendor.fingerprint.sensor_modules=fpc,goodix`（双供应商）、`ro.vendor.build.fingerprint ... V14.0.2.0.SJSMIXM`。
  - `/lib64/hw/fingerprint.fpc.default.so` + `fingerprint.goodix.default.so` 共存；`/lib64/libgf_hal.so`（打开 `/dev/goodix_fp`）、`libgf_ca.so`、`libgoodixhwfingerprint.so`。
  - `/bin/hw/android.hardware.biometrics.fingerprint-service.xiaomi` 读 `persist.vendor.sys.fp.vendor` 选择 HAL。
  - `/libnfc-nxp.conf`：`NXP_NFC_DEV_NODE="/dev/nq-nci"`，`NXP_FW_NAME="libsn100u_fw.so"`；`/lib64/nfc_nci_nxp_snxxx.so`、`libsn100u_fw.so`（ELF 含 `gphDnldNfc_DlSequence`）。
- 厂商内核源码 `/home/yao14/gauguin/los24`（LineageOS 24 for gauguin）`arch/arm64/boot/dts/vendor/qcom/gauguin-sm6350.dtsi`：
  - L760-766 `fingerprint_goodix`：`goodix,gpio-reset=<&tlmm 18>`、`goodix,gpio-irq=<&tlmm 17>`、`fp_vdd_vreg-supply=<&pm6350_l8>`。
  - L768-781 `fingerprint_fpc`：`fpc,fpc1020`，`fpc,gpio_rst=18`、`fpc,gpio_irq=17`。
  - L932-952 `&qupv3_se8_i2c { nq@28 }`：`compatible="qcom,nq-nci"`、`reg=<0x28>`、`qcom,nq-irq=<&tlmm 9>`、`qcom,nq-ven=<&tlmm 6>`、`qcom,nq-firm=<&tlmm 8>`、`qcom,nq-clkreq=<&tlmm 7>`。
  - L830-832 `&pm6350_l8 { qcom,init-voltage=<3000000>; }`。
- 驱动：`los24/drivers/nfc/nq-nci.c`（`qcom,nq-nci`，char dev `/dev/nq-nci`，含 `NFCC_SN100_A=0xa3/SN100_B=0xa4`，IRQ `IRQF_TRIGGER_HIGH`，`firm_gpio` 控制 SN100 FW 下载，`clk_get(...,"ref_clk")`）；`los24/drivers/input/fingerprint/goodix/gf_spi.c`（platform 驱动，仅 GPIO/IRQ/netlink）；`los24/drivers/misc/fpr_FingerprintCard/fpc1020_platform_tee.c`（platform + sysfs `hw_reset/irq/request_vreg/...`，TEE 走 QSEE）。
- mainline `/home/yao14/gauguin/linux-7.3.7`：
  - gauguin dts 无任何 fingerprint/nfc 节点（grep 0 命中）。
  - 无任何指纹驱动（整树仅 `ti_fpc202.c` 为 USB 端口控制器，与指纹无关）；无 goodix/fpc fingerprint 驱动、无 `drivers/input/fingerprint`。
  - NFC：有 `drivers/nfc/nxp-nci`（`nxp,nxp-nci-i2c`，NCI 3 字节头，`enable-gpios`/`firmware-gpios`，fw 下载走 `request_firmware`）；`sm6350.dtsi` L1061 `i2c8: i2c@988000`（disabled，pinctrl `qup_i2c8_default` = gpio19/20 qup12，与 vendor se8 完全一致）；当前 `.config`：`# CONFIG_NFC is not set`。
  - mainline PM6350 `vreg_l8a: ldo8`（2.5-3.544V）即 vendor `pm6350_l8`，未被其他节点占用。

**结论/方案**（详见给主 agent 的报告）：NFC = NXP SN100U（I2C 0x28，i2c8）；mainline 有 nxp-nci 框架可用但需验证 SN100U 兼容性与固件格式，难度中。指纹 = 侧边电容，双源 Goodix/FPC（GPIO RST=18/IRQ=17/VDD=LDO8 3.0V），实际在机模块需设备在线读 persist (`persist.vendor.sys.fp.vendor`) 或探测；mainline 无驱动，且 vendor 方案依赖 QSEE TEE，难度高。

**脚本/产物**：`out/probe_fp_nfc.sh`、`out/survey_src*.sh`、`out/survey_vendor*.sh`（均为只读调研脚本）；未改任何内核/设备文件。
