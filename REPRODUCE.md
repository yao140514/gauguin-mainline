# 复现与编译指南 — Xiaomi Redmi Note 9 Pro 5G (gauguin / SM7225) mainline Linux 7.3.7

本仓库包含：内核补丁（`patches/`）、一键构建脚本（`scripts/build-gauguin.sh`）、
可启动 boot 镜像（`boot/`）、设备 rootfs 镜像与完整内核源码（GitHub Releases 大文件）、
以及全部调试脚本与日志（`out/`、`*.md`）。

---

## 1. 仓库结构

| 路径 | 说明 |
|------|------|
| `patches/` | 全部幂等补丁脚本（DTS/驱动，按内核版本自动重放）+ `sm7225-xiaomi-gauguin.dts` 源 + `mkbootimg.py` |
| `scripts/build-gauguin.sh` | 一键构建脚本（下载源码→打补丁→编译→打包 boot.img） |
| `boot/boot-148-txrouting.img` | 最近可启动 boot（内核 7.3.7 #148） |
| `README.md` | 硬件支持状态表 |
| `CONVERSATION_LOG.md` / `HW_AUDIT_LOG_*.md` / `TX_VOICE_RESEARCH_LOG.md` / `CAMERA_RESEARCH_LOG.md` | 完整研发日志与调研记录（已脱敏） |
| `out/` | 调试脚本、取证输出、历史 boot 镜像清单（UEFI 相关按 .gitignore 不公开） |

大文件在 **GitHub Releases**（见页面底部链接）：
- `linux-7.3.7-gauguin-src.tar.gz` — 完整内核源码树（已打全部补丁、含 `.config`）
- `gauguin-rootfs-20261226.img.gz` — 设备 rootfs 镜像（Ubuntu 24.04 + Phosh + 已装驱动/服务/浏览器）

---

## 2. 编译内核（从 Release 源码）

### 2.1 依赖（Ubuntu 22.04/24.04，WSL2 或真机）

```bash
sudo apt-get install -y gcc-aarch64-linux-gnu bison flex bc libssl-dev libelf-dev \
                        cpio python3 curl xz-utils
```

### 2.2 准备目录

```bash
git clone https://github.com/yao140514/gauguin-mainline.git gauguin
cd gauguin
# 从 Release 下载源码包并解压到仓库根目录（与 scripts/ patches/ 同级）
curl -L -O https://github.com/yao140514/gauguin-mainline/releases/download/snapshot-20261226/linux-7.3.7-gauguin-src.tar.gz
tar -xzf linux-7.3.7-gauguin-src.tar.gz     # 解出 linux-7.3.7/
```

### 2.3 构建

```bash
bash scripts/build-gauguin.sh 7.3.7
# 产物：out/Image  out/sm7225-xiaomi-gauguin.dtb  out/initramfs.cpio.gz  out/boot.img
```

脚本流程：`1)` 若无 `linux-7.3.7/` 自动从清华/阿里镜像下载 → `2)` 应用 `patches/patch_*.py`（幂等）→
`3)` 合并 config（`aarch64-linux-gnu-` gcc）→ `4)` 编译 Image + dtbs + initramfs →
`5)` `patches/mkbootimg.py` 打包 `out/boot.img`。

> 也可不下载 Release 源码：只要有 `scripts/` + `patches/`，直接执行
> `bash scripts/build-gauguin.sh 7.3.7`，脚本会自行下载 linux-7.3.7 并打全套补丁。

---

## 3. 刷机

### 3.1 boot 分区

```bash
# Windows / fastbootd
fastboot flash boot boot/boot-148-txrouting.img
# 或设备 Linux 下
dd if=boot.img of=/dev/disk/by-partlabel/boot bs=4M   # /dev/sde55
```

### 3.2 rootfs（userdata）

```bash
# 解压 release 的 rootfs 镜像（约 5 GiB 文件系统）
gzip -dc gauguin-rootfs-20261226.img.gz | sudo dd of=/dev/sda35 bs=4M      # /dev/disk/by-partlabel/userdata
# 首次开机后建议（本镜像已扩到 106G 则无需）：
resize2fs /dev/sda35
```

rootfs 镜像说明：
- 基于 Ubuntu 24.04 arm64 + Phosh（gauguin 用户自动登录图形界面）
- **密码已清除**：`root` 与 `gauguin` 为空密码，WiFi 配置 / SSH authorized_keys / shell 历史已清空；
  首次启动后请尽快 `passwd` 设置自己的密码
- 已内置：扬声器 CS35L41 路由（systemd + PipeWire sink）、ModemManager 补丁 + GNSS 守护、
  传感器与 Phosh 启动防呆、wdt-feed 常开喂狗、Thorium 浏览器（/opt/thorium）

---

## 4. 设备当前状态（2026-12-26，内核 7.3.7 #148）

| 模块 | 状态 |
|------|------|
| 显示/触摸、GPU、WiFi/BT、移动数据 5G、GNSS、传感器、震动、按键、SD、USB OTG、充电 | ✅ |
| 扬声器 CS35L41（TERT MI2S2） | ✅ 出声（`amixer` 路由 + `Digital PCM Volume=817`；开机自动；PipeWire 默认 sink `Gauguin Speaker`） |
| 耳机/WCD9370 SWR 路径 | 🚧 无声（SWR 主控数据通路问题） |
| 麦克风 TX（WCD9370 ADC2 → SWR2） | 🚧 DAPM 链路已通，SWR 报 `READ_EN_RD_VALID_MISMATCH`，录音 EIO；待补 vendor 的 CLK_DIV/PCM 口配置 |
| 摄像头（camss + OV8856 等） | 🚧 未开始（camss DTS 节点待加） |
| 指纹（Goodix/FPC） | 🚧 未开始 |
| UEFI | 不进公开仓库（.gitignore 排除） |

---

## 5. 关键修复备忘（出问题时排查）

```sh
# 扬声器路由（开机已自动 spk-route.service）
amixer -c 0 cset name='TERT_MI2S_RX Audio Mixer MultiMedia1' 1
amixer -c 0 cset name='RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1' 0
amixer -c 0 cset name='Digital PCM Volume' 817      # 0dB（该控件 raw 0 = 静音！）
# PipeWire 输出（无 sink 时）
wpctl status | sed -n '10,25p'                        # 应有 Gauguin Speaker (ALSA hw:0,0)
# 测音
spk-play /tmp/t440.wav  （或 aplay -D plughw:0,0 xxx.wav）
```

---

## 6. 日志/取证

- `CONVERSATION_LOG.md`：完整工作过程（续1 … 续53，含每步命令与结果）
- `TX_VOICE_RESEARCH_LOG.md`：麦克风/通话调研；`CAMERA_RESEARCH_LOG.md`：摄像头调研
- `out/*_out.txt`：各次内核调试的原始 dmesg/寄存器快照
