# gauguin-mainline

小米 Redmi Note 9 Pro 5G（**gauguin** / Qualcomm **SM7225** "Bitra" / 骁龙 750G）的主线 Linux 移植。

当前 `main` 分支：**Linux 7.4.0**（全部内核改动合并为单个统一补丁 `patches/gauguin-7.4.patch`，
下载官方 `linux-7.4.tar.xz` 后 `bash scripts/build-gauguin.sh 7.4` 即可编译出 `out/boot.img`）。

历史版本：**Linux 7.3.7**（#148，幂等 python 补丁脚本方式）保存在分支
[`Linux-7.3.7-Final-#148`](../../tree/Linux-7.3.7-Final-#148)。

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
| 音频-耳机 | WCD9370 + LPASS SWR1（44.1k/48k 立体声播放正常；**修复了 7.3.7/7.4 的"纯沙沙"：dts `rx_swr_active` 必须同时配置 gpio4+gpio5 两根 SWR 数据线**） | ✅ |
| 音频-麦克风 | WCD9370 ADC → SWR2（DAPM 链路已通，录音待完善） | 🚧 |
| 移动网络 | modem remoteproc + IPA（5G 数据可用；补丁版 ModemManager） | ✅ |
| GNSS / GPS | modem QMI LOC + `qmi-loc-gan` 守护进程（`gpsfix` 查看） | ✅ |
| 传感器 | SSC（加速度/光感/磁力计）；距感失败 | ✅ |
| 指纹 / NFC / 摄像头 | — | ❌ |

## 目录结构

```
patches/      内核补丁：gauguin-7.4.patch（7.4 全部改动的统一补丁）
              config-7.4.aarch64（最终 .config）、sm7225-xiaomi-gauguin.dts（最终 DTS）
              mkbootimg.py / initramfs-init / consolehub.c（打包用）
              其余 patch_*.py 为 7.3.7 时代的幂等补丁脚本（保留作参考，7.4 流程不再使用）
scripts/      build-gauguin.sh 一键构建（下载 7.4 源码→打补丁→配置→编译→initramfs→boot.img）
boot/         历史可启动 boot 镜像（7.3.7 时期）
out/          设备侧运维脚本（flash_boot_dd.sh 刷机、spk-play、耳机/扬声器自动切换 hp-route、
              音频路由脚本、GPS 守护 qmi-loc-gan.py / 补丁版 ModemManager 脚本、调试脚本等）
rootfs-config/ rootfs 网络/fstab 等配置
REPRODUCE.md  完整复现/编译/刷机/rootfs 镜像说明
```

## 构建

```bash
# 依赖（Ubuntu 22.04/24.04 或 WSL2）:
sudo apt-get install -y gcc-aarch64-linux-gnu bison flex bc libssl-dev libelf-dev \
                        cpio python3 curl xz-utils patch git
# 一键构建（自动从清华/阿里镜像下载 linux-7.4.tar.xz 并打补丁）
bash scripts/build-gauguin.sh 7.4
```

产物：`out/boot.img`（Android boot header v2，含 kernel Image 49.3MB + dtb 76KB + initramfs）

## 刷机

**方式一：设备已有 Linux 时（推荐）**

```bash
# 设备上已装 sshd；WiFi 或 USB 网络可达（把 out/boot.img 拷到设备后）
bash out/flash_boot_dd.sh        # 内含：备份 boot 分区 → dd 写入 → 回读 sha256 校验
```

**方式二：fastboot**

```bash
# shell 执行 reboot bootloader，或手动 音量减+电源
fastboot erase dtbo              # 首次刷入或从 Android 回来时必须（否则 ABL 用 Android dtbo）
fastboot flash boot out/boot.img
fastboot reboot
```

## 7.4 更新内容（相对 7.3.7 #148）

1. **内核升级到 Linux 7.4.0**（清华官方 tar + 统一补丁 `patches/gauguin-7.4.patch`，32 个文件）。
2. **修复 WCD9370 耳机"纯沙沙声"/无声**（根因）：7.4 dts 的 `rx_swr_active`（LPASS pinctrl）
   只配置了 `gpio4` 一根数据线，而 SWR1 RX 实际使用两根数据线（gpio4+gpio5）。
   补齐 `pins = "gpio4", "gpio5"`（drive-strength 10 / slew-rate 3 / bias-bus-hold，对齐 6.18 参考 dts）后
   耳机 440Hz 与音乐均正常（与 6.18 参考内核听感一致）。
3. `wcd937x.c` 的 `RX HPH Mode` 枚举文本顺序修正（上游文本数组与 enum 错位：`CLS_H_HIFI` 实际落在 index 2=CLS_H_LP）。
4. 其余 7.3.7 已验证修复全部延续到 7.4：lagoon DSI PLL 初始化、DSI 保活、面板面板唤醒/触摸通知、
   触摸驱动（Novatek NT36672C SPI）、AW8624 触觉、PM7250B 充电/OTG、电池、IPA/Modem/GNSS、
   CS35L41 扬声器（LV 变体 + MI2S2）、q6routing 声音热切换、`q6afe` active_channels_mask、`wcd937x-sdw` ADC3/越界修复。

## 已解决的关键问题（完整列表）

1. **DSI 时钟锁不上 / 开屏黑屏**：移植下游 `dsi_pll_init_val()` 的 39 个模拟寄存器初始化，PLL recalc 零值回退改为 `min_pll_rate`
2. **息屏唤醒黑屏**：DSI host/PHY 常开，唤醒后面板 DCS 命令仍可用
3. **唤醒后触摸失效**：面板 vddio 保持（与触摸共用 vreg_l1e）+ 面板驱动通知触摸驱动重新初始化
4. **WiFi 消失 / ADSP 每 40s 崩溃**：`reserved-memory` 缺少 `rmtfs@efe01000`
5. **OTG 5V 不出**：`qcom_usb_vbus` 固定电压，DTS 设 min/max 会让 regulator_register 返回 -EINVAL
6. **文件系统不可用**：rootfs 没有 `/lib/modules`，文件系统/音频/USB 等驱动全部内建 `=y`
7. **GPS / ModemManager**：MM 的 QMI LOC 竞态 → 打补丁让 MM 不再占用 LOC，GPS 交给 `qmi-loc-gan.py`
8. **扬声器（CS35L41）**：芯片为 CS35L41LV（DEVID 放宽 + 写 `BSTCVRT_VCTRL2=0x5`）；无 MCLK 需 machine startup 用 SCLK 做 PLL 参考；
   `Digital PCM Volume` raw 817=0dB（raw 0=静音）；开机 `spk-route.service` 自动路由
9. **耳机（WCD9370/SWR1）**：dts `rx_swr_active` 需配置 **gpio4+gpio5 两根数据线**（否则输出纯噪声）；`q6routing` 播放中热切换 BE 需重下 ADM 矩阵；
   `wcd937x` HPH mode 枚举文本错位已修正；LPASS RX macro 需 `mclk/npl/macro/dcodec/fsgen` 五路时钟（pm_clk 来自 DT）

## 发布包（GitHub Releases）

大文件仍放在 [Releases · snapshot-20261226](https://github.com/yao140514/gauguin-mainline/releases/tag/snapshot-20261226)
（该 release 为 7.3.7 时期快照；**rootfs 镜像与 7.4 完全通用，无需重下**）：

- `gauguin-rootfs-20261226.img.xz` — 设备 rootfs 镜像（ext4 6000 MiB，label=userdata；xz 压缩 1,698,876,188 字节，
  sha256 `4b7e4c842468b0915f4bf315dbc43db8d7bbd27457ed82709e0651dd8d11afe2`；Ubuntu 24.04 + Phosh）；
  7.4 内核与 7.3.7 使用同一 rootfs，无需重新提取上传
- `linux-7.3.7-gauguin-src.tar.gz` — 7.3.7 完整已打补丁源码（7.4 源码请直接 `bash scripts/build-gauguin.sh` 自动下载+打补丁）
- boot 镜像：`boot/boot-148-txrouting.img` 为 7.3.7 时期；7.4 请本地构建（`out/boot.img`）
- 完整说明见 [REPRODUCE.md](REPRODUCE.md)

## 仓库内容说明

- `patches/aw8624/` 下的 AW8624 驱动源码来自 LineageOS/android_kernel_xiaomi_surya（GPL-2.0），本项目只做 7.x 内核 API 适配
- 未包含任何从设备提取的厂商固件（`aw8624_haptic.bin`、面板/触摸固件、ath10k/hci_qca 固件等，见 `.gitignore`）
- 仓库不包含开发对话记录、调研报告、第三方参考仓库等内容

## 许可证

补丁与自研驱动：GPL-2.0（与内核一致）；仓库根目录 `LICENSE`。
