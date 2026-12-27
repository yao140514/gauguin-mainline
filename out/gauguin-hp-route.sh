#!/bin/sh
# gauguin-hp-route.sh {hp|spk}
# 在 WCD9370 耳机 (HPH) 与 CS35L41 扬声器 (TERT MI2S2) 之间切换输出通路。
# 由 gauguin-jack-watch.py (hp-route.service) 在耳机插拔时自动调用，也可手工执行。
# 只切换 MultiMedia1 -> BE 的两个路由开关；耳机链路参数在切到 hp 时预先配好，
# 切到 spk 后 BE 停止 DAPM 自动断电，不会在播放中途拆 DAPM 链路（避免 EIO）。

AMIXER=/usr/bin/amixer

C() {
	# $1 = control name, $2 = value
	$AMIXER -c 0 cset name="$1" "$2" >/dev/null 2>&1
}

wait_card() {
	i=0
	while [ $i -lt 30 ]; do
		$AMIXER -c 0 cget name='RX HPH Mode' >/dev/null 2>&1 && return 0
		sleep 1
		i=$((i + 1))
	done
	return 1
}

case "$1" in
hp)
	wait_card || exit 1
	# 先停扬声器，再配耳机参数，最后接通 WCD9370 RX BE
	C 'TERT_MI2S_RX Audio Mixer MultiMedia1' 0
	C 'RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1' 0
	C 'RX HPH Mode' 'CLS_H_HIFI'
	# 参考 eryuemu/gauguin-pmos-setup 可用 UCM：耳机用 LOHIFI（清 COMPANDER1_HPH_LOW_PWR_MODE）
	C 'RX_HPH PWR Mode' 'LOHIFI'
	C 'HPHL_COMP Switch' 0
	C 'HPHR_COMP Switch' 0
	C 'RX_COMP1 Switch' 0
	C 'RX_COMP2 Switch' 0
	C 'RX_MACRO RX0 MUX' 'AIF1_PB'
	C 'RX_MACRO RX1 MUX' 'AIF1_PB'
	C 'RX INT0_1 MIX1 INP0' 'RX0'
	C 'RX INT1_1 MIX1 INP0' 'RX1'
	C 'RX INT0 DEM MUX' 'CLSH_DSM_OUT'
	C 'RX INT1 DEM MUX' 'CLSH_DSM_OUT'
	C 'HPHL Volume' 20
	C 'HPHR Volume' 20
	C 'RX_RX0 Digital Volume' 84
	C 'RX_RX1 Digital Volume' 84
	C 'HPHL_RDAC Switch' 1
	C 'HPHR_RDAC Switch' 1
	C 'HPHL Switch' 1
	C 'HPHR Switch' 1
	C 'RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1' 1
	;;
spk)
	wait_card || exit 1
	# 先停耳机 BE，再关耳机链路开关，最后接通 CS35L41 扬声器
	C 'RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1' 0
	C 'HPHL Switch' 0
	C 'HPHR Switch' 0
	C 'HPHL_RDAC Switch' 0
	C 'HPHR_RDAC Switch' 0
	C 'Digital PCM Volume' 817
	C 'Analog PCM Volume' '0.5dB'
	C 'TERT_MI2S_RX Audio Mixer MultiMedia1' 1
	;;
*)
	echo "usage: $0 {hp|spk}" >&2
	exit 2
	;;
esac
exit 0