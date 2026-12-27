# 复现与编译指南 — Xiaomi Redmi Note 9 Pro 5G (gauguin / SM7225) mainline Linux 7.4

本仓库（`main` 分支）包含：`patches/`（7.4 统一补丁 + 配置 + dts）、`scripts/build-gauguin.sh`
一键构建脚本、`out/` 设备侧运维脚本、`rootfs-config/`、以及 `REPRODUCE.md`。

旧版本 **Linux 7.3.7 (#148)**（幂等 python 补丁脚本方式）见分支 `Linux-7.3.7-Final-#148`。

---

## 1. 仓库结构

| 路径 | 说明 |
|------|------|
| `patches/gauguin-7.4.patch` | **7.4 全部内核改动**（32 个文件，unified diff，对官方 linux-7.4.tar.xz `patch -p1` 即可） |
| `patches/config-7.4.aarch64` | 最终验证过的 `.config`（1860+ 项内建） |
| `patches/sm7225-xiaomi-gauguin.dts` | 最终 DTS（含 `rx_swr_active` 双数据引脚修复） |
| `patches/mkbootimg.py` `initramfs-init` `consolehub.c` | boot.img 打包、initramfs 启动脚本、串口 console |
| `patches/patch_*.py` 等 | 7.3.7 时代的幂等补丁脚本（保留作参考，7.4 流程不使用） |
| `scripts/build-gauguin.sh` | 一键构建脚本（下载 7.4 → 打补丁 → 配置 → 编译 → initramfs → boot.img） |
| `out/` | 设备侧运维/调试脚本（`flash_boot_dd.sh`、`spk-play`、`gauguin-hp-route.sh`、耳机/扬声器自动切换、GPS/MM 补丁等） |
| `rootfs-config/` | rootfs 网络/fstab 配置参考 |

大文件（rootfs 镜像与 7.3.7 源码包）在 **GitHub Releases**：

- `gauguin-rootfs-20261226.img.xz` — 设备 rootfs 镜像（ext4 6000 MiB，label=userdata；xz 压缩 1,698,876,188 字节，
  sha256 `4b7e4c842468b0915f4bf315dbc43db8d7bbd27457ed82709e0651dd8d11afe2`；Ubuntu 24.04 + Phosh）
  - **7.4 与 7.3.7 通用，rootfs 数据没有大变化，不需要重新提取/上传**
- `linux-7.3.7-gauguin-src.tar.gz` — 7.3.7 已打补丁源码（历史）
  - 7.4 无需源码包：`scripts/build-gauguin.sh` 会自动下载官方 linux-7.4.tar.xz 并打 `patches/gauguin-7.4.patch`

---

## 2. 编译内核（7.4）

### 2.1 依赖（Ubuntu 22.04/24.04，WSL2 或真机）

```bash
sudo apt-get install -y gcc-aarch64-linux-gnu bison flex bc libssl-dev libelf-dev \
                        cpio python3 curl xz-utils patch git
```

### 2.2 一键构建

```bash
git clone https://github.com/yao140514/gauguin-mainline.git gauguin
cd gauguin
bash scripts/build-gauguin.sh 7.4
# 产物：out/Image  out/sm7225-xiaomi-gauguin.dtb  out/initramfs.cpio.gz  out/boot.img
```

脚本流程：
1. 若无 `linux-7.4/`，从清华/阿里镜像下载 `linux-7.4.tar.xz` 并解压；
2. 对源码树应用 `patches/gauguin-7.4.patch`（`patch -p1`，幂等：已打过则跳过）；
3. `cp patches/config-7.4.aarch64 .config && make olddefconfig`；
4. `make ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- -j$(nproc) Image qcom/sm7225-xiaomi-gauguin.dtb`；
5. 组装 initramfs（busybox-static + consolehub + initramfs-init + 本地固件可选）；
6. `patches/mkbootimg.py` 打包 `out/boot.img`（Android boot header v2）。

> 首次构建约 5~10 分钟；增量重新打包 boot.img 只需几秒。
> 若缺少 `patches/firmware/gauguin/`（厂商固件，版权原因不入库），脚本会给出警告并继续；
> rootfs 里已有 `/lib/firmware` 时系统仍可正常启动（WiFi/BT 固件在 rootfs 中）。

---

## 3. 刷机

### 3.1 boot 分区

```bash
# 设备已有 Linux 时（推荐，out/flash_boot_dd.sh 内含备份+dd+回读校验）
bash out/flash_boot_dd.sh out/boot.img
# 或 fastboot
fastboot erase dtbo            # 首次或从 Android 回来时必须
fastboot flash boot out/boot.img
fastboot reboot
```

### 3.2 rootfs（userdata，7.4 沿用 snapshot-20261226 镜像）

```bash
xz -dc gauguin-rootfs-20261226.img.xz | sudo dd of=/dev/sda35 bs=4M      # /dev/disk/by-partlabel/userdata
sudo resize2fs /dev/sda35                                                # 首次开机后扩满分区
```

rootfs 镜像说明：
- 基于 Ubuntu 24.04 arm64 + Phosh；root/gauguin 空密码（sshd 需先 `passwd` 设置密码）；WiFi 配置已清空
- 已内置：扬声器 CS35L41 路由、ModemManager 补丁 + GNSS 守护、传感器/Phosh 配置、Thorium/Firefox 等

---

## 4. 设备状态（2026-12-27，内核 7.4.0）

| 模块 | 状态 |
|------|------|
| 显示/触摸、GPU、WiFi/BT、移动数据 5G、GNSS、传感器、震动、按键、SD、USB OTG、充电 | ✅ |
| 扬声器 CS35L41（TERT MI2S2） | ✅ 出声；开机自动路由；PipeWire 默认 sink `Gauguin Speaker`；`spk-play` 播放 |
| 耳机 WCD9370 + SWR1 | ✅ 440Hz/音乐播放正常（**"沙沙"根因已修复：rx_swr_active 需 gpio4+gpio5 双数据线**） |
| 麦克风 TX（WCD9370 ADC → SWR2） | 🚧 链路已通，录音待完善 |
| 摄像头 / 指纹 / NFC | ❌ 未开始 |

---

## 5. 7.4 相对 7.3.7 (#148) 的更改内容

- 内核升级 **Linux 7.4.0**；全部改动合并为单一补丁 `patches/gauguin-7.4.patch`（32 个文件）+ `config-7.4.aarch64`
- **修复耳机纯沙沙声/无声**：`sm7225-xiaomi-gauguin.dts` 的 `rx_swr_active` 补上第二根数据线
  `pins = "gpio4", "gpio5"`（drive-strength 10、slew-rate 3、bias-bus-hold），对齐 6.18 参考 dts；
  SWR1 RX 使用双数据线，只配一根会导致数字音频流损坏（纯噪声）
- `wcd937x.c` 修正 `RX HPH Mode` 枚举文本顺序（上游错位：`CLS_H_HIFI` 落在 index 2）
- `wcd937x-sdw.c`：ADC3 用 BIT(1)、channel mask 读取越界防护；`q6afe.c`：`active_channels_mask` else 分支
- `sm8250.c`：`xiaomi,gauguin-sndcard` 兼容项、1ch 捕获不强制、CS35L41 的 SCLK→PLL 参考
- 其余修复与 7.3.7 一致（DSI PLL init_val / DSI 保活 / 面板唤醒 / 触摸 / AW8624 / 充电 OTG / 电池 / IPA / CS35L41 等）

---

## 6. 关键修复备忘（出问题时排查）

```sh
# 耳机（WCD9370/SWR1，hw:0,1 = MultiMedia2）
amixer -c 0 cset name='RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia2' 1
amixer -c 0 cset name='RX_MACRO RX0 MUX' AIF1_PB
amixer -c 0 cset name='RX_MACRO RX1 MUX' AIF1_PB
amixer -c 0 cset name='RX INT0_1 MIX1 INP0' RX0
amixer -c 0 cset name='RX INT1_1 MIX1 INP0' RX1
amixer -c 0 cset name='RX INT0 DEM MUX' CLSH_DSM_OUT
amixer -c 0 cset name='RX INT1 DEM MUX' CLSH_DSM_OUT
amixer -c 0 cset name='RX_RX0 Digital Volume' 84
amixer -c 0 cset name='RX_RX1 Digital Volume' 84
amixer -c 0 cset name='HPHL Volume' 20
amixer -c 0 cset name='HPHR Volume' 20
amixer -c 0 cset name='RX_HPH PWR Mode' LOHIFI
amixer -c 0 cset name='RX HPH Mode' CLS_H_HIFI
amixer -c 0 cset name='HPHL_RDAC Switch' 1
amixer -c 0 cset name='HPHR_RDAC Switch' 1
amixer -c 0 cset name='HPHL Switch' 1
amixer -c 0 cset name='HPHR Switch' 1
aplay -D hw:0,1 test.wav
# 或使用 out/gauguin-hp-route.sh / out/gauguin-jack-watch.py（耳机插拔自动切换）

# 扬声器（开机已自动 spk-route.service）
amixer -c 0 cset name='TERT_MI2S_RX Audio Mixer MultiMedia1' 1
amixer -c 0 cset name='Digital PCM Volume' 817      # 0dB（raw 0 = 静音！）
spk-play /tmp/t440.wav

# 关键排查点：dmesg | grep -i wcd / swr / q6as
# 耳机无声先查 dts rx_swr_active 是否为 gpio4+gpio5 双数据线
```
