# 硬件盘点子任务对话/操作记录（2026-12-19）

角色：Linux 内核硬件适配专家子代理（只读调研，不改内核源码，不刷机/reboot）
任务：对 Redmi Note 9 Pro 5G (gauguin/SM7225) 主线 Linux 做「还有哪些硬件未适配/未工作」全面盘点。

## 过程记录

1. 环境检查
   - 工作目录 PowerShell + WSL；根目录已有 CONVERSATION_LOG.md（父代理维护），out/ 大量脚本与日志。
   - `ls /home/yao14/gauguin/`：ack/（LineageOS 24.0 下游内核，含 gauguin vendor DTS）、linux-7.3.7/、tmp/（vendor-gauguin.img、vendor-extract、lagoon*.dtsi）、patches/、scripts/。
   - 复制 `linux-7.3.7/arch/arm64/boot/dts/qcom/sm7225-xiaomi-gauguin.dts` → `out/gauguin-audit.dts`（960 行），`sm7225.dtsi` → `out/sm7225-audit.dtsi`，便于阅读（未改源）。

2. 设备 SSH 探测（失败，网络问题）
   - `ssh root@192.168.0.56`：`Connection timed out` → `No route to host`；`ping`：`Destination Host Unreachable`；WSL `ip neigh`：192.168.0.56 FAILED。
   - 创建 `out/hw_audit_probe.sh`（只读枚举 i2c/spi/platform/class/device-tree/dmesg/ssc 等）并尝试 scp+ssh 执行多次（12:40–12:50），始终 No route to host。
   - 写 `out/hw_audit_sweep.sh` 扫描 192.168.0.0/24：存活 .3-.7/.11/.13/.16/.17/.18/.20-.26/.31-.34/.36/.37/.39/.60/.61/.63/.64/.111；无 192.168.0.56，且这些存活主机 22 端口均未开。判定设备当前不在网（可能离线/正被并行任务刷机重启）。
   - 备注：设备恢复后可直接 `scp out/hw_audit_probe.sh root@192.168.0.56:/tmp/ && ssh root@192.168.0.56 'sh /tmp/hw_audit_probe.sh'` 补采实时清单。

3. 静态证据采集（命令与结果要点）
   - 主线 DTS：mdss/dsi0/panel（tianma,nt36672c）、pm6150l_wled、gpu、spi0 touchscreen(novatek,nt36672c-spi)、usb_1(dr_mode=otg)、ufs、i2c10 aw8624、wifi wcn3991、uart1 BT、mpss/adsp、rmtfs/memory、pm7250b(usb-vbus)、otg regulator-output、sdhc_2、ipa、pm7250b adc(2 通道)、battery(xiaomi,gauguin-battery)、sound(q6+USB+WCD9370+swr1/2+va/rx/tx macro)、音量键。
   - 主线 `sm6350.dtsi`：cci0(2176,status disabled 2206)、cci1(2223,disabled 2300)、camcc(2265，无 status 默认启用，驱动 camcc-sm6350 存在)；无 camss 节点；qupv3_id_0/1 默认 disabled；i2c6/7/8/10、spi0、uart1/9 等 SE 节点齐但默认 disabled。
   - 下游 `ack/.../arch/arm64/boot/dts/vendor/qcom/gauguin-sm6350.dtsi` 与 `gauguin-audio-overlay.dtsi`、`gauguin-pinctrl.dtsi` 枚举到全部外设：
     - 触控 NT36672C SPI0 (gpio21 rst/22 irq)
     - AW8624 i2c10 0x5a；BQ25970 0x66 同 i2c10
     - 扬声器 CS35L41@0x40、听筒 CS35L41@0x41 在 i2c7，reset gpio47、irq gpio12/48；tertiary MI2S2 (gpio72/74/73/60)
     - NFC NXP NQ-NCI (SN100 系列) i2c8 0x28，gpio6/7/8/9
     - 红外 ir-spi-led 在 spi9，dummy irda-regulator
     - 指纹 Goodix(gpio17 irq/18 rst, pm6350_l8) 与 FPC 两个候选节点
     - PM7250B charger/qg、smb1396 电荷泵、gauge QG 配置 qg-gauguin-4820mah.dtsi
     - onewire ds28e16 (gpio11, 小米电池认证)
     - SD：sdhc_2（主线已有）；USB：qusb_phy0，usb_qmp_dp_phy disabled
     - 面板 msm_notifier 两个候选（tianma j17_36_02_0a / CSOT j17_42_02_0b；ABL cmdline 实测 tianma，日志 147 行）
   - 下游内核驱动：drivers/nfc/nq-nci.c（qcom,nq-nci，SN100，字符设备）；drivers/input/fingerprint/goodix/gf_spi.c（platform_driver 字符设备）；drivers/misc/fpr_FingerprintCard/fpc1020_platform_tee.c（platform+TEE）；drivers/media/rc/ir-spi.c。
   - 主线 .config 关键项：NFC 未设置(1613)；RC_CORE 未设置(3575)；MEDIA_SUPPORT=m(3584)；VIDEO_QCOM_CAMSS=m(3702)；SND_SOC_CS35L41_I2C/SPI 未设置(4578/4579)；WSA883X 未设置(4767)；TYPEC_QCOM_PMIC=y(5256)；LEDS_QCOM_FLASH=y(5392)；BATTERY_GAUGUIN=y(3085)；CHARGER_QCOM_SMB2=y(3096)；QCOM_FASTRPC=y；QCOM_IPA=y；RMNET=y；PANEL_TIANMA/CSOT=y(4100/4101)。
   - 主线源码：drivers/power/supply/gauguin_battery.c（电压查表估算电量、USB_IN 判充电近似）；qcom_smbx 只支持 pmi8998/pm660；无 pm7250b charger/QG 驱动；无主线指纹驱动；CAMSS 有 sm6350 resources (camss.c:5650/5761)；camcc-sm6350.c 存在；drivers/media/i2c 有 ov8856/ov8865/ov02c10/ov02a10/gc05a2/gc08a3/hi846/imx471 等，无 s5khm2(108MP) 等。
   - 主线 pm6150l.dtsi：pm6150l_flash/led-controller@d300 默认 disabled、pm6150l_lpg disabled、wled 默认 disabled（gauguin 启用）；pm6150_rtc 仅在 pm6150.dtsi（本机不用 pm6150）；pm6350/6150l/7250b dtsi 无 rtc 节点。
   - vendor sensors 配置（tmp/vendor-extract/etc/sensors/config/）：icm4x6xx_0.json（6 轴 accel+gyro）、ak991x_dri_0.json（磁力计）、bu27030_0.json/bu27030_rear_0.json（光感）、adux1050_castor/pollux.json（距感）；无霍尔/FM 配置。
   - 阅读 CONVERSATION_LOG.md 历史实测：显示/触摸/GPU/WiFi/BT/USB/SD/modems(5G 数据)/音量键/AW8624/传感器(accel/light/compass，proximity 失败)/音频排查（WCD9370 仍无声）、通话（QMI dial InvalidArgument，VoLTE/IMS 缺位）、面板 tianma 确认。

4. 产出
   - `out/gauguin-audit.dts`、`out/sm7225-audit.dtsi`、`out/hw_audit_probe.sh`、`out/hw_audit_sweep.sh`、`out/hw_audit_probe.log`（失败输出）
   - 根目录本记录文件；最终报告在回复中给出。

## 结果摘要（关键发现）
- 设备 SSH 不可达（网络异常），实时枚举未完成；静态+历史日志足以盘点，但实时状态需恢复后补采。
- 音频硬件真实拓扑：WCD9370（耳机/麦克风/3.5mm）+ 2×CS35L41（@0x40 扬声器、@0x41 听筒，I2C7，I2S/TDM MI2S2）；主线当前只配了 WCD9370+SWR，CS35L41 驱动未编入、DTS 无节点、无 MI2S2。
- 充电类实际只有 PM7250B OTG 5V 开关 + ADC 电压查表电量；无 BQ25970/SMB1396/PM7250B charger/QG 驱动与节点。
- 摄像头/指纹/NFC/红外/距感均未适配（DTS/config 均无或 disabled）；Type-C(PM7250B TCPM 驱动已在树内但节点 disabled)、LED flash 驱动已在树内但节点 disabled，是低成本项。
- 陀螺仪(ICM4x6xx) SSC 配置存在但未验证；距感 ADUX1050 SSC 初始化失败；霍尔/FM 在下游 DTS/内核/传感器配置中无线索（未确认）。
