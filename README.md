# gauguin-mainline

小米 Redmi Note 9 Pro 5G（**gauguin** / Qualcomm **SM7225** "Bitra" / 骁龙 750G）的主线 Linux 移植工作区。

所有内核改动以**幂等补丁脚本**形式维护，升级内核版本只需改一个版本号重新构建。

## 设备信息

| 部件 | 型号 | 状态 |
|---|---|---|
| SoC | Qualcomm SM7225 (SM6350 家族) | ✅ |
| 显示 | CSOT/Tianma NT36672C 1080x2400 MIPI-DSI (DSC) | ✅ |
| 触摸 | Novatek NT36672C (SPI) | ✅ |
| 触觉 | Awinic AW8624 (I2C 0x5a) | ✅ |
| GPU | Adreno 619 | ✅ |
| WiFi / BT | WCN3990 (ath10k_snoc / hci_qca) | ✅ |
| 存储 | UFS 128G | ✅ |
| microSD | sdhc_2 (exFAT/NTFS/ext4/Btrfs 全支持) | ✅ |
| 充电 / OTG | PM7250B SMB5（5V 输出） | ✅ |
| USB | dwc3 双角色（host / peripheral） | ✅ |
| 音频-扬声器 | Cirrus CS35L41 (i2c7@0x40) + LPASS TERTIARY MI2S2；开机自动路由，PipeWire 默认 sink `Gauguin Speaker`；`spk-play` 播放 | ✅ |
| 音频-耳机/麦克风 | WCD9370 + LPASS SWR（寄存器/DAPM 已对齐 LOS，仍无声） | 🚧 |
| 移动网络 | modem remoteproc + IPA（5G 数据可用；补丁版 ModemManager） | ✅ |
| GNSS / GPS | modem QMI LOC + `qmi-loc-gan` 守护进程（`gpsfix` 查看） | ✅ |
| 传感器 | SSC（加速度/光感/磁力计）；距感失败 | ✅ |
| 指纹 / NFC / 摄像头 | — | ❌ |

## 目录结构

```
patches/      内核补丁（幂等 python 脚本 + 面板/触摸驱动源码 + DTS 基线）
scripts/      build-gauguin.sh 一键构建（下载→补丁→编译→打包 boot.img）
boot/         可启动 boot 镜像（boot-148-txrouting.img）
out/          设备侧运维脚本（dd 刷机、USB 模式切换、调试）+ GPS 守护 qmi-loc-gan.py / 补丁版 MM 补丁脚本
REPRODUCE.md  完整复现/编译/刷机/rootfs 镜像说明
CONVERSATION_LOG.md  完整开发日志（含踩坑记录）
HW_AUDIT_LOG_*.md / TX_VOICE_RESEARCH_LOG.md / CAMERA_RESEARCH_LOG.md  专项调研报告
```

## 构建

```bash
# WSL / Linux 主机，依赖 aarch64-linux-gnu-gcc、bison、flex、bc、pahole
bash scripts/build-gauguin.sh 7.3.7     # 换版本只改这个参数
```

产物：`out/boot.img`（Android boot header v2，含 kernel + dtb + initramfs）

## 刷机

**方式一：设备已有 Linux 时（推荐）**

```bash
# 设备上已装 sshd；WiFi 或 USB 网络可达
bash out/flash_boot_dd.sh        # 内含：备份 boot 分区 → dd 写入 → 回读 sha256 校验
```

**方式二：fastboot**

```bash
# shell执行 reboot bootloader，或手动 音量减+电源
如果你是首次刷写则需要擦除dtbo：fastboot erase dtbo
fastboot flash boot out/boot-appsNN.img
fastboot reboot
```

> 首次刷入或从 Android 回来时，需要 `fastboot erase dtbo`，否则 ABL 会继续用 Android 的 dtbo。

## 已解决的关键问题

1. **DSI 时钟锁不上 / 开屏黑屏**：移植下游 `dsi_pll_init_val()` 的 39 个模拟寄存器初始化，PLR 的 recalc 零值回退改为 `min_pll_rate`
2. **息屏唤醒黑屏**：DSI host/PHY 常开（`patch_dsi_keep_on.py`），唤醒后面板 DCS 命令仍可用
3. **唤醒后触摸失效**：面板 vddio 保持（与触摸共用 vreg_l1e）+ 面板驱动通知触摸驱动重新初始化（v3：300ms 快路径探测，必要时才重传固件）
4. **WiFi 消失 / ADSP 每 40s 崩溃**：`reserved-memory` 缺 `rmtfs@efe01000`，ADSP 无法通过共享内存通信 → sensor PD watchdog 崩溃 → wlan PD 起不来
5. **OTG 5V 不出**：`qcom_usb_vbus` 是固定电压（`n_voltages=0`），DTS 里设 min/max 会让 `regulator_register` 返回 -EINVAL
6. **文件系统不可用**：rootfs 没有 `/lib/modules`，所有 `=m` 的文件系统（exFAT/NTFS3/Btrfs…）必须改成 `=y`
7. **GPS 不可用 / ModemManager 启用 GPS 报 QMI GeneralError(46)**：modem 的 QMI LOC `get-nmea-types` 指示先于 response 到达，MM 1.23.4 在响应回调里才 connect 信号导致丢失→超时→Start 被拒；最终方案：给 MM 打补丁不再分配 LOC 客户端（`QMI_SERVICE_LOC` 从服务表移除），GPS 交给独立守护 `qmi-loc-gan.py` 独占 LOC（`out/patch_mm_nmea_race.py`、`out/patch_mm_no_loc.py`、`out/qmi-loc-gan.py`）
8. **扬声器（CS35L41）已出声**：i2c7@0x40（DEVID 0x35a41 = CS35L41LV，REVID B2）经 TERTIARY MI2S2（gpio72 clk / gpio74 ws / gpio73 dout，`qcom,sd-lines=<0>`）接收播放数据；播放前设 `amixer -c 0 cset name='TERT_MI2S_RX Audio Mixer MultiMedia1' 1`（或直接 `spk-play file.wav`）。关键点：芯片是 LV 变体需放宽 DEVID 检查并写 `BSTCVRT_VCTRL2=0x5`（class-H BST，vendor 做法）；无 MCLK，需在 machine startup 用 `snd_soc_component_set_sysclk(comp, 0, 0, 1536000, ...)` 给 CS35L41 配 PLL 参考（SCLK），否则 AMP 上电 `Enable(1) failed: -110`；补丁 `patches/patch_cs35l41_dts.py`、`patch_cs35l41_lv_drv.py`、`patch_cs35l41_machine.py`；详见 `CONVERSATION_LOG.md` 续 44、续 45。另一个坑（续52/53）：CS35L41 的 `Digital PCM Volume` 控件 raw 0 = 静音（mute），0dB = raw 817（`amixer -c 0 cset name='Digital PCM Volume' 817`），asound.state 与 `spk-route.service` 已固化；rootfs 无 sink 时用 `/etc/pipewire/pipewire.conf.d/70-gauguin-alsa-sink.conf` 直连 hw:0,0（见 REPRODUCE.md）
9. **音频（耳机/麦克风，进行中）**：ASM 数据消费 / ADM 矩阵 / AFE prepare / SWR 端口使能均正常，寄存器与 DAPM 与 LOS golden 对齐，但 WCD9370 耳机/麦克风仍无声（TX 见 `TX_VOICE_RESEARCH_LOG.md`）；详见 `CONVERSATION_LOG.md` 续 9~34、续 42

## 发布包（GitHub Releases）

大文件放在 [Releases · snapshot-20261226](https://github.com/yao140514/gauguin-mainline/releases/tag/snapshot-20261226)：
- `linux-7.3.7-gauguin-src.tar.gz` — 完整已打补丁内核源码（含 `.config`，可直接 `bash scripts/build-gauguin.sh 7.3.7` 编译）
- `gauguin-rootfs-20261226.img.xz` — 设备 rootfs 镜像（ext4 6000 MiB，xz 压缩 1,698,876,188 字节，sha256 `4b7e4c842468b0915f4bf315dbc43db8d7bbd27457ed82709e0651dd8d11afe2`；Ubuntu 24.04 + Phosh + 设备现有数据，空密码、无 WiFi 配置，刷写与说明见 REPRODUCE.md）
- boot 镜像见 `boot/boot-148-txrouting.img`；完整复现/编译/刷机步骤见 [REPRODUCE.md](REPRODUCE.md)

## 仓库内容说明

- `patches/aw8624/` 下的 AW8624 驱动源码来自
  [LineageOS/android_kernel_xiaomi_surya](https://github.com/LineageOS/android_kernel_xiaomi_surya)
  （GPL-2.0），本项目只做 7.x 内核 API 适配（见 `patch_aw8624_port.py`）
- 未包含任何从设备提取的厂商固件（`aw8624_haptic.bin`、面板/触摸固件等）

## 许可证

补丁脚本与自研驱动：GPL-2.0（与内核一致）
