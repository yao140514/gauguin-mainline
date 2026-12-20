#!/usr/bin/env python3
"""gauguin DTS: sound 卡（q6dsp MultiMedia1 + USB offload，参考 FP4/sm7225）（幂等 v2）

v2: 补 &q6asmdai 子节点 dai@N（sm6350.dtsi 缺省没有，q6asm-dai 驱动要求）。
只搭最小 sound 卡骨架；内部 codec（WCD9375/bolero 宏）后续再补。
"""
import pathlib
import sys

MARK = "gauguin sound card v2"

path = pathlib.Path(sys.argv[1] if len(sys.argv) > 1
                    else "arch/arm64/boot/dts/qcom/sm7225-xiaomi-gauguin.dts")
src = path.read_text()

if MARK in src:
    print("sound card v2 already applied")
    sys.exit(0)

# MSM_FRONTEND_DAI_MULTIMEDIA1 等宏
if "dt-bindings/sound/qcom,q6asm.h" not in src:
    anchor = '#include <dt-bindings/regulator/qcom,rpmh-regulator.h>\n'
    if anchor not in src:
        sys.exit("!! 找不到 rpmh-regulator include 锚点")
    src = src.replace(
        anchor,
        anchor + '#include <dt-bindings/sound/qcom,q6asm.h>\n', 1)

# v1 的 sound 节点（若还没有才加）
if "xiaomi,gauguin-sndcard" not in src:
    SOUND_NODE = """
/* gauguin sound card v1: q6dsp 声音卡（MultiMedia1 + USB offload），
 * 内部 codec（WCD9375/bolero 宏）后续再补。
 */
&sound {
\tcompatible = "xiaomi,gauguin-sndcard";
\tmodel = "Xiaomi Redmi Note 9 Pro 5G";

\tmm1-dai-link {
\t\tlink-name = "MultiMedia1";

\t\tcpu {
\t\t\tsound-dai = <&q6asmdai MSM_FRONTEND_DAI_MULTIMEDIA1>;
\t\t};
\t};

\tusb-dai-link {
\t\tlink-name = "USB Playback";

\t\tcodec {
\t\t\tsound-dai = <&q6usbdai USB_RX>;
\t\t};

\t\tcpu {
\t\t\tsound-dai = <&q6afedai USB_RX>;
\t\t};

\t\tplatform {
\t\t\tsound-dai = <&q6routing>;
\t\t};
\t};
};
"""
    src = src.rstrip("\n") + "\n" + SOUND_NODE

# q6asm 前端 DAI 子节点（v2 新增）
if "&q6asmdai {" not in src:
    Q6ASM_NODE = """
/* """ + MARK + """: q6asm 前端 DAI 子节点（MultiMedia1-3） */
&q6asmdai {
\tdai@0 {
\t\treg = <MSM_FRONTEND_DAI_MULTIMEDIA1>;
\t};
\tdai@1 {
\t\treg = <MSM_FRONTEND_DAI_MULTIMEDIA2>;
\t};
\tdai@2 {
\t\treg = <MSM_FRONTEND_DAI_MULTIMEDIA3>;
\t};
};
"""
    src = src.rstrip("\n") + "\n" + Q6ASM_NODE

path.write_text(src)
print("sound card v2 patch applied")
