#!/usr/bin/env python3
"""gauguin DTS: 启用 IPA（移动网络数据通路）（幂等）

sm6350.dtsi 已定义 ipa@1e40000（qcom,sm6350-ipa）及其
pil_ipa_fw_mem / ipa_smp2p / ipa_modem_tables 依赖，这里只需打开。

用法:
    python3 patch_ipa_dts.py <sm7225-xiaomi-gauguin.dts>
"""
import pathlib
import sys

MARK = "gauguin ipa modem v1"

path = pathlib.Path(sys.argv[1] if len(sys.argv) > 1
                    else "arch/arm64/boot/dts/qcom/sm7225-xiaomi-gauguin.dts")
src = path.read_text()

if MARK in src:
    print("ipa already applied")
    sys.exit(0)

NODE = """
/* """ + MARK + """: 移动网络数据通路（IPA + rmnet）
 * 固件取自设备 vendor 分区 lagoon_ipa_fws（放在 initramfs /lib/firmware/qcom）
 */
&ipa {
\tstatus = "okay";
\tfirmware-name = "qcom/lagoon_ipa_fws.mdt";
};
"""

path.write_text(src.rstrip("\n") + "\n" + NODE)
print("ipa patch applied")
