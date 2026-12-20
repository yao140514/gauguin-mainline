#!/usr/bin/env python3
"""gauguin: sm8250 machine driver — TERTIARY_MI2S_RX 启动时给 CS35L41 设 PLL 参考时钟（幂等 v1）

#146 实测：MI2S2 AFE 端口 0x1004 prepare 成功、ADM 映射成功，但 CS35L41 Main AMP 上电时
  cs35l41 0-0040: Enable(1) failed: -110   （global_enable 等 PUP_DONE 超时）
原因：CS35L41 无 MCLK 走线，需配置 PLL（参考 = ASP SCLK = 48k*32 = 1.536MHz）。
参考主线 AMD acp5x 机器驱动（sound/soc/amd/vangogh/acp5x-mach.c）：
  snd_soc_component_set_sysclk(comp, 0 /* CS35L41_CLKID_SCLK */, 0, bclk=1536000, SND_SOC_CLOCK_IN);
本补丁在 sm8250_snd_startup 的 TERTIARY_MI2S_RX 分支加同一调用（MI2S_BCLK_RATE=1536000）。
"""
import pathlib
import shutil
import sys
import time

MARK = "gauguin cs35l41 sclk pll"
path = pathlib.Path(sys.argv[1] if len(sys.argv) > 1 else "sound/soc/qcom/sm8250.c")
src = path.read_text()

if MARK in src:
    print("cs35l41 machine patch already applied")
    sys.exit(0)

old = (
    "\tcase TERTIARY_MI2S_RX:\n"
    "\t\tcodec_dai_fmt |= SND_SOC_DAIFMT_NB_NF | SND_SOC_DAIFMT_I2S;\n"
    "\t\tsnd_soc_dai_set_sysclk(cpu_dai,\n"
    "\t\t\tQ6AFE_LPASS_CLK_ID_TER_MI2S_IBIT,\n"
    "\t\t\tMI2S_BCLK_RATE, SNDRV_PCM_STREAM_PLAYBACK);\n"
    "\t\tsnd_soc_dai_set_fmt(cpu_dai, fmt);\n"
    "\t\tsnd_soc_dai_set_fmt(codec_dai, codec_dai_fmt);\n"
    "\t\tbreak;\n"
)
if old not in src:
    sys.exit("!! sm8250.c: 找不到 TERTIARY_MI2S_RX 分支锚点")

new = (
    "\tcase TERTIARY_MI2S_RX:\n"
    "\t\tcodec_dai_fmt |= SND_SOC_DAIFMT_NB_NF | SND_SOC_DAIFMT_I2S;\n"
    "\t\tsnd_soc_dai_set_sysclk(cpu_dai,\n"
    "\t\t\tQ6AFE_LPASS_CLK_ID_TER_MI2S_IBIT,\n"
    "\t\t\tMI2S_BCLK_RATE, SNDRV_PCM_STREAM_PLAYBACK);\n"
    "\t\tsnd_soc_dai_set_fmt(cpu_dai, fmt);\n"
    "\t\tsnd_soc_dai_set_fmt(codec_dai, codec_dai_fmt);\n"
    "\t\t/* gauguin cs35l41 sclk pll: 无 MCLK，PLL 参考 = SCLK(1.536MHz)，同 amd acp5x 机器驱动 */\n"
    "\t\tsnd_soc_component_set_sysclk(codec_dai->component, 0, 0,\n"
    "\t\t\t\t\t     MI2S_BCLK_RATE, SNDRV_PCM_STREAM_PLAYBACK);\n"
    "\t\tbreak;\n"
)
src = src.replace(old, new, 1)
bak = path.with_name(path.name + ".bak-cs35l41m-" + time.strftime("%m%d-%H%M%S"))
shutil.copy2(path, bak)
path.write_text(src)
print("cs35l41 machine patch applied, backup:", bak)
