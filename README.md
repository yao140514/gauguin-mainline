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
| 音频 | WCD938x + LPASS | 🚧 |
| 移动网络 | modem remoteproc + QMI | 🚧 |
| 传感器 / 指纹 / NFC / 摄像头 | — | ❌ |

## 目录结构

```
patches/      内核补丁（幂等 python 脚本 + 面板/触摸驱动源码 + DTS 基线）
scripts/      build-gauguin.sh 一键构建（下载→补丁→编译→打包 boot.img）
out/          设备侧运维脚本（dd 刷机、USB 模式切换、调试）
CONVERSATION_LOG.md  完整开发日志（含踩坑记录）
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
# 串口执行 reboot bootloader，或手动 音量减+电源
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

## 仓库内容说明

- `patches/aw8624/` 下的 AW8624 驱动源码来自
  [LineageOS/android_kernel_xiaomi_surya](https://github.com/LineageOS/android_kernel_xiaomi_surya)
  （GPL-2.0），本项目只做 7.x 内核 API 适配（见 `patch_aw8624_port.py`）
- 未包含任何从设备提取的厂商固件（`aw8624_haptic.bin`、面板/触摸固件等）

## 许可证

补丁脚本与自研驱动：GPL-2.0（与内核一致）
