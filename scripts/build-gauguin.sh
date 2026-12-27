#!/usr/bin/env bash
# =============================================================
# Xiaomi Redmi Note 9 Pro 5G (gauguin / SM7225) 主线内核一键构建
#   Linux 7.4.0 + gauguin 补丁（显示/触摸/触觉/电池/音频/网络/...）
#
# 用法:
#   bash scripts/build-gauguin.sh          # 默认 7.4
#   bash scripts/build-gauguin.sh 7.4
#
# 依赖（Ubuntu 22.04/24.04，WSL2 或真机）:
#   sudo apt-get install -y gcc-aarch64-linux-gnu bison flex bc libssl-dev libelf-dev \
#                           cpio python3 curl xz-utils patch git
#
# 产物: out/Image  out/sm7225-xiaomi-gauguin.dtb  out/initramfs.cpio.gz  out/boot.img
#
# 说明:
#   - 7.4 的全部内核改动打包成单个统一补丁 patches/gauguin-7.4.patch，
#     对官方 linux-7.4.tar.xz（清华/阿里镜像）自动打补丁；
#   - 历史 7.3.7 版本（幂等 python 补丁脚本方式）见分支 Linux-7.3.7-Final-#148。
# =============================================================
set -euo pipefail

VER="${1:-7.4}"
BASE="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SRC="$BASE/linux-$VER"
DL="$BASE/dl"
OUT="$BASE/out"
PATCH="$BASE/patches"
CROSS="aarch64-linux-gnu-"
JOBS="$(nproc)"
CMDLINE="arm-smmu.disable_bypass=0 ignore_loglevel clk_ignore_unused pd_ignore_unused regulator_ignore_unused console=tty0 panic=0"

log() { printf '\n\033[1;36m==> %s\033[0m\n' "$*"; }

# ---------- 1. 源码 ----------
log "1/6 源码 linux-$VER"
if [ ! -d "$SRC" ]; then
    mkdir -p "$DL"
    MAJOR="${VER%%.*}"
    URL1="https://mirrors.tuna.tsinghua.edu.cn/kernel/v${MAJOR}.x/linux-$VER.tar.xz"
    URL2="https://mirrors.aliyun.com/linux-kernel/v${MAJOR}.x/linux-$VER.tar.xz"
    if ! curl -fsS --retry 3 -o "$DL/linux-$VER.tar.xz" "$URL1"; then
        log "清华源失败，改阿里云"
        curl -fsS --retry 5 -o "$DL/linux-$VER.tar.xz" "$URL2"
    fi
    xz -t "$DL/linux-$VER.tar.xz"
    tar -xf "$DL/linux-$VER.tar.xz" -C "$BASE"
fi
cd "$SRC"

# ---------- 2. 补丁 ----------
log "2/6 应用 gauguin 7.4 补丁"
DTS="arch/arm64/boot/dts/qcom/sm7225-xiaomi-gauguin.dts"
P74="$PATCH/gauguin-7.4.patch"
if [ ! -f "$DTS" ]; then
    if [ "$VER" != "7.4" ] || [ ! -f "$P74" ]; then
        echo "!! 只有 7.4 提供完整统一补丁；7.3.7 请使用分支 Linux-7.3.7-Final-#148"
        exit 1
    fi
    patch -p1 --batch --forward < "$P74"
    log "补丁应用完成（32 个文件）"
else
    log "内核树已打过补丁，跳过"
fi

log "2.5/6 校验关键补丁"
grep -q '"gpio4", "gpio5"' "$DTS" || { echo "!! DTS 缺少 rx_swr_active 双数据引脚修复（WCD9370 耳机无声/沙沙）"; exit 1; }
grep -q "xiaomi,gauguin-sndcard" sound/soc/qcom/sm8250.c || { echo "!! 缺少 gauguin 声卡机器驱动补丁"; exit 1; }
grep -q "routing_close_session_copps" sound/soc/qcom/qdsp6/q6routing.c || { echo "!! 缺少 q6routing 热切换补丁"; exit 1; }
grep -q "dsi_pll_lagoon_init_val" drivers/gpu/drm/msm/dsi/phy/dsi_phy_10nm.c || { echo "!! 缺少 lagoon DSI PLL 补丁"; exit 1; }
grep -q "gauguin cs35l41 lv" sound/soc/codecs/cs35l41.c || { echo "!! 缺少 CS35L41 LV 补丁"; exit 1; }

# ---------- 3. 配置 ----------
log "3/6 应用 gauguin .config（patches/config-7.4.aarch64）"
cp "$PATCH/config-7.4.aarch64" .config
make ARCH=arm64 CROSS_COMPILE="$CROSS" olddefconfig >/dev/null
for opt in DRM_PANEL_CSOT_NT36672C TOUCHSCREEN_NOVATEK_NT36672C_SPI INPUT_AW8624 \
           BATTERY_GAUGUIN SND_SOC_WCD937X_SDW SND_SOC_SM8250 \
           SOUNDWIRE SOUNDWIRE_QCOM SND_SOC_CS35L41_I2C SND_SOC_WM_ADSP \
           ATH10K_SNOC BT_HCIUART F2FS_FS USB_CONFIGFS \
           QCOM_IPA QCOM_PD_MAPPER QCOM_APR QCOM_FASTRPC \
           USB_F_RNDIS USB_F_ECM SND_USB_AUDIO EXFAT_FS NTFS3_FS BTRFS_FS; do
    grep -q "^CONFIG_${opt}=y" .config || { echo "!! CONFIG_$opt 未内建（rootfs 无 /lib/modules）"; exit 1; }
done

# ---------- 4. 编译 ----------
log "4/6 编译 Image + dtb（$JOBS 线程）"
make ARCH=arm64 CROSS_COMPILE="$CROSS" -j"$JOBS" Image qcom/sm7225-xiaomi-gauguin.dtb

# ---------- 5. initramfs ----------
log "5/6 打包 initramfs"
BB="$DL/busybox-x/bin/busybox.static"
if [ ! -f "$BB" ]; then
    mkdir -p "$DL/busybox-x"
    curl -fsS -o "$DL/busybox.apk" \
        "https://mirrors.tuna.tsinghua.edu.cn/alpine/latest-stable/main/aarch64/busybox-static-1.38.0-r9.apk"
    tar -xzf "$DL/busybox.apk" -C "$DL/busybox-x" 2>/dev/null
fi
IR="$BASE/initramfs-build"
rm -rf "$IR"
mkdir -p "$IR"/{bin,sbin,etc,proc,sys,dev,tmp}
cp "$BB" "$IR/bin/busybox"
chmod +x "$IR/bin/busybox"
# consolehub：pty + 多客户端 telnet console
aarch64-linux-gnu-gcc -static -O2 -o "$IR/bin/consolehub" "$PATCH/consolehub.c" \
    || { echo "!! consolehub 编译失败"; exit 1; }
chmod +x "$IR/bin/consolehub"
cp "$PATCH/initramfs-init" "$IR/init"
chmod +x "$IR/init"
# GPU / WiFi / 蓝牙固件：仓库出于版权原因不包含厂商固件；
# 若本地有 patches/firmware/gauguin/（说明见 REPRODUCE.md），会自动打进 initramfs
FWDIR="$PATCH/firmware/gauguin"
if [ -d "$FWDIR" ]; then
    mkdir -p "$IR/lib/firmware/qcom/sm7225/gauguin" "$IR/lib/firmware/qca"
    cp "$FWDIR/a630_sqe.fw" "$FWDIR/a619_gmu.bin" "$IR/lib/firmware/qcom/" 2>/dev/null || true
    cp "$FWDIR"/a615_zap.mdt "$FWDIR"/a615_zap.b0? "$IR/lib/firmware/qcom/sm7225/gauguin/" 2>/dev/null || true
    if [ -d "$FWDIR/qca" ]; then
        cp "$FWDIR"/qca/* "$IR/lib/firmware/qca/"
    fi
    if [ -d "$FWDIR/ath10k" ]; then
        mkdir -p "$IR/lib/firmware/ath10k"
        cp -a "$FWDIR/ath10k/." "$IR/lib/firmware/ath10k/"
    fi
    if ls "$FWDIR"/lagoon_ipa_fws.* >/dev/null 2>&1; then
        mkdir -p "$IR/lib/firmware/qcom"
        cp "$FWDIR"/lagoon_ipa_fws.* "$IR/lib/firmware/qcom/"
    fi
    log "固件已打包: $(cd "$IR/lib/firmware" && find . -type f | tr '\n' ' ')"
else
    log "!! 未提供 $FWDIR（厂商固件不入库），initramfs 不含固件（rootfs 中 /lib/firmware 仍可用）"
fi
if [ -f "$PATCH/firmware/aw8624_haptic.bin" ]; then
    cp "$PATCH/firmware/aw8624_haptic.bin" "$IR/lib/firmware/"
    if [ -f "$PATCH/firmware/aw8624_rtp.bin" ]; then
        cp "$PATCH/firmware/aw8624_rtp.bin" "$IR/lib/firmware/"
    fi
fi
mkdir -p "$OUT"
(cd "$IR" && find . -print0 | cpio --null -o -H newc 2>/dev/null | gzip -9 > "$OUT/initramfs.cpio.gz")

# ---------- 6. boot.img ----------
log "6/6 打包 boot.img"
cp arch/arm64/boot/Image "$OUT/Image"
cp arch/arm64/boot/dts/qcom/sm7225-xiaomi-gauguin.dtb "$OUT/"
python3 "$PATCH/mkbootimg.py" \
    --kernel "$OUT/Image" \
    --ramdisk "$OUT/initramfs.cpio.gz" \
    --dtb "$OUT/sm7225-xiaomi-gauguin.dtb" \
    --cmdline "$CMDLINE" \
    -o "$OUT/boot.img"

log "完成"
ls -l "$OUT/Image" "$OUT/sm7225-xiaomi-gauguin.dtb" "$OUT/initramfs.cpio.gz" "$OUT/boot.img"
