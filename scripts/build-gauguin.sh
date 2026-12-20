#!/usr/bin/env bash
# =============================================================
# Xiaomi Redmi Note 9 Pro 5G (gauguin / SM7225) 主线内核一键构建
#
# 用法:
#   bash build-gauguin.sh              # 默认构建 7.3.7
#   bash build-gauguin.sh 7.3.8        # 升级到新版本时只改这个参数
#
# 依赖: gcc-aarch64-linux-gnu bison flex bc libssl-dev libelf-dev \
#       cpio python3 curl
# 产物: out/Image  out/sm7225-xiaomi-gauguin.dtb  out/initramfs.cpio.gz  out/boot.img
# =============================================================
set -euo pipefail

VER="${1:-7.3.7}"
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
log "2/6 应用 gauguin 补丁"
DTS="arch/arm64/boot/dts/qcom/sm7225-xiaomi-gauguin.dts"
if [ ! -f "$DTS" ]; then
    cp "$PATCH/sm7225-xiaomi-gauguin.dts" "$DTS"
    printf "dtb-\$(CONFIG_ARCH_QCOM)\t+= sm7225-xiaomi-gauguin.dtb\n" >> arch/arm64/boot/dts/qcom/Makefile
fi
# GPU 与 WiFi/BT 节点（幂等，升级内核版本后自动重放）
python3 "$PATCH/patch_gpu_dts.py" "$DTS"
python3 "$PATCH/patch_wifi_bt_dts.py" "$DTS"
python3 "$PATCH/patch_modem_dts.py" "$DTS"
python3 "$PATCH/patch_alias_dts.py" "$DTS"
python3 "$PATCH/patch_uart_bias_dts.py" "$DTS"
python3 "$PATCH/patch_wifi_ldo_dts.py" "$DTS"
# 内存布局 + rmtfs（ADSP/modem 共享内存，缺失会让 WiFi/USB 等依赖 ADSP 的功能全挂）
python3 "$PATCH/patch_memory_dts.py" "$DTS"
grep -q "gauguin memory + rmtfs v1" "$DTS" || { echo "!! 内存/rmtfs DTS 补丁失败"; exit 1; }

PANEL="drivers/gpu/drm/panel/panel-csot-nt36672c.c"
if [ ! -f "$PANEL" ]; then
    cp "$PATCH/panel-csot-nt36672c.c" "$PANEL"
    printf "obj-\$(CONFIG_DRM_PANEL_CSOT_NT36672C) += panel-csot-nt36672c.o\n" >> drivers/gpu/drm/panel/Makefile
    python3 - <<'PY'
import pathlib
p = pathlib.Path("drivers/gpu/drm/panel/Kconfig")
s = p.read_text()
if "DRM_PANEL_CSOT_NT36672C" not in s:
    anchor = "config DRM_PANEL_NOVATEK_NT36672E"
    i = s.index(anchor)
    j = s.find("\nconfig ", i + len(anchor))
    block = (
        "config DRM_PANEL_CSOT_NT36672C\n"
        "\ttristate \"Novatek NT36672C (CSOT) DSI panel\"\n"
        "\tdepends on GPIOLIB\n"
        "\tdepends on OF\n"
        "\tdepends on DRM_MIPI_DSI\n"
        "\tdepends on BACKLIGHT_CLASS_DEVICE\n"
        "\thelp\n"
        "\t  Say Y here if you want to enable support for the Novatek NT36672C\n"
        "\t  panel as found in Xiaomi Redmi Note 9 Pro 5G (gauguin, CSOT variant).\n"
        "\t  The panel has a resolution of 1080x2400 and uses DSC compression.\n"
        "\n"
    )
    s = s[:j + 1] + block + s[j + 1:]
    p.write_text(s)
PY
fi

# ---------- 2.6 面板唤醒诊断/时序（DPMS 开屏后黑屏定位） ----------
log "2.6/6 面板唤醒补丁"
python3 "$PATCH/patch_panel_wake.py" "$PANEL"
grep -q "gauguin panel wake debug" "$PANEL" || { echo "!! 面板唤醒补丁失败"; exit 1; }
python3 "$PATCH/patch_panel_reset.py" "$PANEL"
grep -q "gauguin panel reset timing" "$PANEL" || { echo "!! 面板复位补丁失败"; exit 1; }
python3 "$PATCH/patch_panel_sleepout.py" "$PANEL"
grep -q "gauguin panel sleep-out first" "$PANEL" || { echo "!! 面板 sleep-out 补丁失败"; exit 1; }
python3 "$PATCH/patch_panel_gpio_log.py" "$PANEL"
grep -q "gauguin panel reset gpio log" "$PANEL" || { echo "!! 面板 GPIO 日志补丁失败"; exit 1; }
python3 "$PATCH/patch_panel_keep_vddio.py" "$PANEL"
grep -q "gauguin panel keep vddio" "$PANEL" || { echo "!! 面板保电补丁失败"; exit 1; }
python3 "$PATCH/patch_panel_touch_notify.py" "$PANEL"
grep -q "gauguin panel touch notify" "$PANEL" || { echo "!! 面板触摸通知补丁失败"; exit 1; }
# DTS 实际 compatible 是 tianma,nt36672c，运行中的是这颗驱动
PANEL_TM="drivers/gpu/drm/panel/panel-tianma-nt36672c.c"
if [ -f "$PANEL_TM" ]; then
    python3 "$PATCH/patch_panel_wake.py" "$PANEL_TM"
    grep -q "gauguin panel wake debug" "$PANEL_TM" || { echo "!! 天马面板唤醒补丁失败"; exit 1; }
    python3 "$PATCH/patch_panel_reset.py" "$PANEL_TM"
    grep -q "gauguin panel reset timing" "$PANEL_TM" || { echo "!! 天马面板复位补丁失败"; exit 1; }
    python3 "$PATCH/patch_panel_sleepout.py" "$PANEL_TM"
    grep -q "gauguin panel sleep-out first" "$PANEL_TM" || { echo "!! 天马面板 sleep-out 补丁失败"; exit 1; }
    python3 "$PATCH/patch_panel_gpio_log.py" "$PANEL_TM"
    grep -q "gauguin panel reset gpio log" "$PANEL_TM" || { echo "!! 天马面板 GPIO 日志补丁失败"; exit 1; }
    python3 "$PATCH/patch_panel_keep_vddio.py" "$PANEL_TM"
    grep -q "gauguin panel keep vddio" "$PANEL_TM" || { echo "!! 天马面板保电补丁失败"; exit 1; }
    python3 "$PATCH/patch_panel_touch_notify.py" "$PANEL_TM"
    grep -q "gauguin panel touch notify" "$PANEL_TM" || { echo "!! 天马面板触摸通知补丁失败"; exit 1; }
fi
DSI_MGR="drivers/gpu/drm/msm/dsi/dsi_manager.c"
python3 "$PATCH/patch_dsi_keep_on.py" "$DSI_MGR"
grep -q "gauguin dsi keep on" "$DSI_MGR" || { echo "!! DSI 保活补丁失败"; exit 1; }
DSI_PHY="drivers/gpu/drm/msm/dsi/phy/dsi_phy_10nm.c"
python3 "$PATCH/patch_dsi_clock_trace.py" "$DSI_PHY"
grep -q "gauguin dsi clock trace" "$DSI_PHY" || { echo "!! DSI 时钟日志补丁失败"; exit 1; }

# ---------- 3. lagoon DSI PLL 修复（内核 .c 补丁，升级版本后自动重放） ----------
log "2.5/6 lagoon DSI PLL 补丁"
PHY10NM="$SRC/drivers/gpu/drm/msm/dsi/phy/dsi_phy_10nm.c"
if ! grep -q "dsi_pll_lagoon_init_val" "$PHY10NM"; then
    cp "$PHY10NM" "$PHY10NM.bak"
    python3 "$PATCH/patch_lagoon_pll.py" "$PHY10NM"
    grep -q "dsi_pll_lagoon_init_val" "$PHY10NM" || { echo "!! lagoon PLL 补丁失败"; exit 1; }
else
    log "lagoon PLL 补丁已在位"
fi
python3 "$PATCH/patch_lagoon_pll_v2.py" "$PHY10NM"
grep -q "gauguin PLL reset-release rewrite" "$PHY10NM" || { echo "!! lagoon PLL v2 补丁失败"; exit 1; }

# ---------- 2.7 触摸（Novatek NT36672C SPI）----------
log "2.7/6 集成触摸驱动"
cp "$PATCH/novatek-nt36672c-spi.c" drivers/input/touchscreen/novatek-nt36672c-spi.c
FWBIN="${FWBIN:-$PATCH/firmware/novatek_nt36672c_j17_fw01.bin}"
log "触摸固件: $(basename "$FWBIN")"
python3 "$PATCH/gen_fw_header.py" "$FWBIN" \
    drivers/input/touchscreen/nvt-fw-gauguin.h || { echo "!! 固件头生成失败"; exit 1; }
python3 "$PATCH/apply_touch.py" . || { echo "!! 触摸集成失败"; exit 1; }
python3 "$PATCH/patch_touch_resume.py" drivers/input/touchscreen/novatek-nt36672c-spi.c
grep -q "gauguin touch resume" drivers/input/touchscreen/novatek-nt36672c-spi.c || { echo "!! 触摸唤醒补丁失败"; exit 1; }

# ---------- 2.8 AW8624 触觉（i2c10@0x5a）----------
log "2.8/6 集成 AW8624 触觉"
python3 "$PATCH/patch_aw8624_dts.py" "$DTS"
grep -q "awinic,aw8624_haptic" "$DTS" || { echo "!! AW8624 DTS 补丁失败"; exit 1; }
python3 "$PATCH/patch_qupv3_i2c_dts.py" "$DTS"
grep -q "&qupv3_id_1 {" "$DTS" || { echo "!! qupv3_id_1 启用失败"; exit 1; }

# ---------- 2.9 PM7250B 充电 / OTG（i2c10 之外的 SPMI 器件）----------
log "2.9/6 集成 PM7250B 充电/OTG"
python3 "$PATCH/patch_charger_dts.py" "$DTS"
grep -q "gauguin pm7250b otg v5" "$DTS" || { echo "!! PM7250B OTG DTS 补丁失败"; exit 1; }

# ---------- 2.10 microSD 卡槽 ----------
log "2.10/6 启用 microSD（sdhc_2）"
python3 "$PATCH/patch_sdcard_dts.py" "$DTS"
grep -q "gauguin sdhc2 microsd v1" "$DTS" || { echo "!! SD 卡 DTS 补丁失败"; exit 1; }

# ---------- 2.11 USB 双角色（host/peripheral 运行时切换）----------
log "2.11/6 USB 双角色"
python3 "$PATCH/patch_usb_host_dts.py" "$DTS"
grep -q "gauguin usb dual role v1" "$DTS" || { echo "!! USB 双角色 DTS 补丁失败"; exit 1; }

# ---------- 2.12 IPA（移动网络数据通路）----------
log "2.12/6 启用 IPA"
python3 "$PATCH/patch_ipa_dts.py" "$DTS"
grep -q "gauguin ipa modem v1" "$DTS" || { echo "!! IPA DTS 补丁失败"; exit 1; }

# ---------- 2.13 电池（PM7250B ADC VBAT + power_supply）----------
log "2.13/6 电池电压采样 + 电量上报"
python3 "$PATCH/patch_battery_dts.py" "$DTS"
grep -q "gauguin battery psy v2" "$DTS" || { echo "!! 电池 DTS 补丁失败"; exit 1; }
cp "$PATCH/gauguin_battery.c" drivers/power/supply/gauguin_battery.c
python3 - <<'PY'
import pathlib
p = pathlib.Path("drivers/power/supply/Kconfig")
s = p.read_text()
if "BATTERY_GAUGUIN" not in s:
    anchor = "config BATTERY_GOLDFISH"
    i = s.index(anchor)
    block = (
        "config BATTERY_GAUGUIN\n"
        "\ttristate \"Xiaomi gauguin (SM7225) battery via PM7250B ADC\"\n"
        "\tdepends on IIO\n"
        "\thelp\n"
        "\t  Say Y to expose battery voltage/capacity from the PM7250B\n"
        "\t  VBAT_SNS ADC channel on Xiaomi Redmi Note 9 Pro 5G (gauguin).\n"
        "\n"
    )
    s = s[:i] + block + s[i:]
    p.write_text(s)
m = pathlib.Path("drivers/power/supply/Makefile")
ms = m.read_text()
if "gauguin_battery" not in ms:
    m.write_text(ms.rstrip("\n") + "\nobj-$(CONFIG_BATTERY_GAUGUIN) += gauguin_battery.o\n")
PY
grep -q "BATTERY_GAUGUIN" drivers/power/supply/Kconfig || { echo "!! 电池驱动 Kconfig 注入失败"; exit 1; }
python3 "$PATCH/patch_aw8624_port.py" .
grep -q "gauguin aw8624 port v2" drivers/input/misc/aw8624.c || { echo "!! AW8624 驱动补丁失败"; exit 1; }

# ---------- 2.13b 音量键（pm6350 gpio2=音量上, resin=音量下）----------
log "2.13b/6 音量键"
python3 "$PATCH/patch_volume_keys.py" "$DTS"
grep -q "gauguin volume keys v1" "$DTS" || { echo "!! 音量键 DTS 补丁失败"; exit 1; }

# ---------- 2.14 声音（q6dsp sound 卡骨架：MM1 + USB offload）----------
log "2.14/6 声音 sound 卡"
python3 "$PATCH/patch_sound_dts.py" "$DTS"
grep -q "gauguin sound card v2" "$DTS" || { echo "!! 声音 DTS 补丁失败"; exit 1; }
python3 "$PATCH/patch_sound_machine.py" sound/soc/qcom/sm8250.c
grep -q "xiaomi,gauguin-sndcard" sound/soc/qcom/sm8250.c || { echo "!! 声音机器驱动补丁失败"; exit 1; }
# 内部音频 codec v3/v4 暂时禁用：apps34/35 完整 codec 栈会 ~43s 硬复位，
# apps36/37 宏/swr 会高负载（见 CONVERSATION_LOG 续6-续8），等根因解决后再生效。
# python3 "$PATCH/patch_sound_codec_dts.py" "$DTS"
# grep -q "gauguin sound codec v3" "$DTS" || { echo "!! 内部音频 codec DTS 补丁失败"; exit 1; }
# python3 "$PATCH/patch_sound_codec_fix.py" "$DTS"
# grep -q "gauguin sound codec v4" "$DTS" || { echo "!! 内部音频 codec 修复补丁失败"; exit 1; }

# ---------- 2.15 CS35L41 扬声器（i2c7@0x40）+ TERTIARY MI2S2 ----------
log "2.15/6 CS35L41 扬声器（i2c7@0x40 + MI2S2）"
python3 "$PATCH/patch_cs35l41_dts.py" "$DTS"
grep -q "gauguin cs35l41 + mi2s2 v1" "$DTS" || { echo "!! CS35L41 DTS 补丁失败"; exit 1; }
python3 "$PATCH/patch_cs35l41_lv_drv.py" .
grep -q "gauguin cs35l41 lv" sound/soc/codecs/cs35l41.c || { echo "!! CS35L41 LV 驱动补丁失败"; exit 1; }
python3 "$PATCH/patch_cs35l41_machine.py" sound/soc/qcom/sm8250.c
grep -q "gauguin cs35l41 sclk pll" sound/soc/qcom/sm8250.c || { echo "!! CS35L41 machine 补丁失败"; exit 1; }

# ---------- 3. 配置 ----------
log "3/6 生成 .config（pmOS 基线 + gauguin 选项）"
cp "$PATCH/config-postmarketos-qcom-sm6350.aarch64" .config
make ARCH=arm64 CROSS_COMPILE="$CROSS" olddefconfig >/dev/null
./scripts/config --enable DRM_PANEL_CSOT_NT36672C \
    --enable TOUCHSCREEN_NOVATEK_NT36672C_SPI \
    --enable INPUT_EVDEV \
    --enable SPI --enable SPI_GENI_QCOM --enable SPI_QCOM_GENI \
    --enable F2FS_FS --enable F2FS_FS_XATTR \
    --enable USB_CONFIGFS --enable USB_LIBCOMPOSITE \
    --enable USB_F_RNDIS --enable USB_CONFIGFS_RNDIS \
    --enable USB_CONFIGFS_ACM \
    --enable USB_F_ECM --enable USB_CONFIGFS_ECM \
    --enable ATH_COMMON --enable ATH10K --enable ATH10K_SNOC \
    --enable CFG80211 --enable MAC80211 --enable RFKILL \
    --enable QCOM_QMI_HELPERS \
    --enable QCOM_PD_MAPPER \
    --enable QCOM_Q6V5_PAS \
    --enable QRTR --enable QRTR_SMD \
    --enable POWER_SEQUENCING --enable POWER_SEQUENCING_QCOM_WCN \
    --enable BT --enable BT_HCIUART --enable BT_HCIUART_QCA \
    --enable INPUT_AW8624 \
    --enable REGULATOR_USERSPACE_CONSUMER \
    --enable EXFAT_FS --enable NTFS3_FS --disable NTFS_FS \
    --enable BTRFS_FS --enable ISO9660_FS --enable UDF_FS \
    --enable USB_STORAGE --enable USB_UAS \
    --enable SND_USB_AUDIO \
    --enable SOUND --enable SND --enable SND_SOC \
    --enable QCOM_SPMI_ADC5 \
    --enable BATTERY_GAUGUIN \
    --enable IIO \
    --enable QCOM_IPA --enable RMNET \
    --enable QCOM_APR \
    --enable QCOM_FASTRPC \
    --enable SOUNDWIRE --enable SOUNDWIRE_QCOM \
    --enable SND_SOC_QCOM --enable SND_SOC_QDSP6 \
    --enable SND_SOC_SM8250 \
    --enable SND_SOC_USB --enable SND_SOC_QDSP6_USB \
    --enable SND_SOC_WCD937X_SDW \
    --enable SND_SOC_LPASS_VA_MACRO --enable SND_SOC_LPASS_RX_MACRO \
    --enable SND_SOC_LPASS_TX_MACRO \
    --enable SND_SOC_CS35L41_I2C \
    --enable PINCTRL_LPASS_LPI \
    --enable PINCTRL_SM6350_LPASS_LPI \
    --enable PSTORE_RAM --enable PSTORE_CONSOLE \
    --enable BT_HCIUART_SERDEV \
    --enable NFC --enable NFC_NCI --enable NFC_NXP_NCI --enable NFC_NXP_NCI_I2C
# 应用安装支持：squashfs/overlay/fuse/AppArmor 全部内建（rootfs 无 /lib/modules）
./scripts/config --enable SQUASHFS --enable SQUASHFS_ZLIB --enable SQUASHFS_XZ \
    --enable SQUASHFS_ZSTD --enable SQUASHFS_LZO --enable SQUASHFS_LZ4 \
    --enable OVERLAY_FS --enable FUSE_FS \
    --enable SECURITY_APPARMOR
./scripts/config --set-str LSM "landlock,lockdown,yama,loadpin,safesetid,apparmor,selinux,smack,tomoyo,ipe,bpf"
# 天马 NT36672C 面板驱动在 7.3.8 被上游移除，仅在符号存在时启用（gauguin 用 CSOT）
if grep -q "config DRM_PANEL_TIANMA_NT36672C" drivers/gpu/drm/panel/Kconfig; then
    ./scripts/config --enable DRM_PANEL_TIANMA_NT36672C
fi
make ARCH=arm64 CROSS_COMPILE="$CROSS" olddefconfig >/dev/null
grep -q "^CONFIG_F2FS_FS=y" .config || { echo "!! F2FS 未内置（initramfs 需要）"; exit 1; }
grep -q "^CONFIG_DRM_PANEL_CSOT_NT36672C=y" .config || { echo "!! CSOT 面板选项未生效"; exit 1; }
if grep -q "config DRM_PANEL_TIANMA_NT36672C" drivers/gpu/drm/panel/Kconfig; then
    grep -q "^CONFIG_DRM_PANEL_TIANMA_NT36672C=y" .config || { echo "!! 天马面板选项未生效"; exit 1; }
fi
grep -q "^CONFIG_TOUCHSCREEN_NOVATEK_NT36672C_SPI=y" .config || { echo "!! 触摸驱动选项未生效"; exit 1; }
grep -q "^CONFIG_SPI_QCOM_GENI=y" .config || { echo "!! GENI SPI 选项未生效"; exit 1; }
# WiFi/BT 必须内建：ATH10K_SNOC 依赖 QCOM_RPROC_COMMON=y，BT_HCIUART 依赖 POWER_SEQUENCING=y
grep -q "^CONFIG_ATH10K_SNOC=y" .config || { echo "!! ATH10K_SNOC 未内建（检查 QCOM_RPROC_COMMON）"; exit 1; }
grep -q "^CONFIG_BT_HCIUART=y" .config || { echo "!! BT_HCIUART 未内建（检查 POWER_SEQUENCING）"; exit 1; }
grep -q "^CONFIG_INPUT_AW8624=y" .config || { echo "!! AW8624 选项未生效"; exit 1; }
grep -q "^CONFIG_REGULATOR_USERSPACE_CONSUMER=y" .config || { echo "!! userspace consumer 未生效"; exit 1; }
# 文件系统必须内建：rootfs 没有 /lib/modules，=m 等于不可用
./scripts/config --set-str FAT_DEFAULT_IOCHARSET "utf8"
make ARCH=arm64 CROSS_COMPILE="$CROSS" olddefconfig >/dev/null
for fs in EXFAT_FS NTFS3_FS BTRFS_FS ISO9660_FS UDF_FS USB_STORAGE USB_UAS SND_USB_AUDIO QCOM_IPA RMNET BATTERY_GAUGUIN QCOM_APR QCOM_FASTRPC SND_SOC_QDSP6 SND_SOC_SM8250 SND_SOC_QDSP6_USB SOUNDWIRE SND_SOC_WCD937X_SDW SND_SOC_LPASS_RX_MACRO SND_SOC_CS35L41_I2C PINCTRL_SM6350_LPASS_LPI; do
    grep -q "^CONFIG_$fs=y" .config || { echo "!! $fs 未内建（rootfs 无模块）"; exit 1; }
done
grep -q "^CONFIG_MMC_SDHCI_MSM=y" .config || { echo "!! SDHCI MSM 未内建"; exit 1; }
# pd-mapper 必须内建：modem 的 wlan_pd（WLFW/QMI 宿主）要靠 servreg 定位 wlan/fw 才能启动
grep -q "^CONFIG_QCOM_PD_MAPPER=y" .config || { echo "!! PD Mapper 未内建（WiFi wlan_pd 需要）"; exit 1; }
grep -q "^CONFIG_SND_SOC_CS35L41_I2C=y" .config || { echo "!! CS35L41 I2C 未内建"; exit 1; }
grep -q "^CONFIG_SND_SOC_WM_ADSP=y" .config || { echo "!! WM_ADSP 未内建（CS35L41 依赖）"; exit 1; }

# ---------- 4. 编译 ----------
log "4/6 编译 Image + dtb（$JOBS 线程）"
make ARCH=arm64 CROSS_COMPILE="$CROSS" -j"$JOBS" Image dtbs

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
# GPU / WiFi / 蓝牙固件
# msm、ath10k、hci_qca 都是内建驱动，在 rootfs 挂载前就 probe，固件必须放 initramfs。
FWDIR="$PATCH/firmware/gauguin"
if [ -d "$FWDIR" ]; then
    mkdir -p "$IR/lib/firmware/qcom/sm7225/gauguin" "$IR/lib/firmware/qca"
    cp "$FWDIR/a630_sqe.fw" "$FWDIR/a619_gmu.bin" "$IR/lib/firmware/qcom/"
    cp "$FWDIR"/a615_zap.mdt "$FWDIR"/a615_zap.b0? "$IR/lib/firmware/qcom/sm7225/gauguin/"
    # 蓝牙（WCN3990: hci_qca 使用 crbtfw21.tlv + crnv21.bin）
    if [ -d "$FWDIR/qca" ]; then
        cp "$FWDIR"/qca/* "$IR/lib/firmware/qca/"
    fi
    # WiFi（ath10k_snoc：firmware-5.bin + board-2.bin，linux-firmware WCN3990/hw1.0）
    if [ -d "$FWDIR/ath10k" ]; then
        mkdir -p "$IR/lib/firmware/ath10k"
        cp -a "$FWDIR/ath10k/." "$IR/lib/firmware/ath10k/"
    fi
    # IPA（移动网络）：设备 vendor 分区提取的 lagoon_ipa_fws
    if ls "$FWDIR"/lagoon_ipa_fws.* >/dev/null 2>&1; then
        mkdir -p "$IR/lib/firmware/qcom"
        cp "$FWDIR"/lagoon_ipa_fws.* "$IR/lib/firmware/qcom/"
    fi
    log "固件已打包: $(cd "$IR/lib/firmware" && find . -type f | tr '\n' ' ')"
else
    log "!! 缺少 $FWDIR，GPU/WiFi/BT 将不可用"
fi
# AW8624 触觉 RAM 固件（驱动内建，probe 早于 rootfs 挂载）
if [ -f "$PATCH/firmware/aw8624_haptic.bin" ]; then
    cp "$PATCH/firmware/aw8624_haptic.bin" "$IR/lib/firmware/"
    if [ -f "$PATCH/firmware/aw8624_rtp.bin" ]; then
        cp "$PATCH/firmware/aw8624_rtp.bin" "$IR/lib/firmware/"
    fi
    log "AW8624 固件已打包"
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
ls -l "$OUT"
