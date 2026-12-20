#!/usr/bin/env python3
"""启用 WCN3991 蓝牙 + WiFi（幂等）。

gauguin 的 BT 芯片实际是 WCN3991：QCA 版本响应 15 字节，而 wcn3990-bt
在 btqca.c 里期望 14 字节（edl_event_hdr 2 + qca_version 12），所以必须用
"qcom,wcn3991-bt"（rlen += 1），否则一直报
"QCA Version size mismatch len 15" / "Failed to get version (-84)"。

用法: python3 patch_wifi_bt_dts.py <dts> [...]
"""
import pathlib
import sys

NEW = '''
/* WCN3991 WiFi（ath10k_snoc）：供电来自 pm6350 LDO4A/7A 与 pm6150l LDO2E/10E/11E */
&wifi {
\tvdd-0.8-cx-mx-supply = <&vreg_l4a>;
\tvdd-1.8-xo-supply = <&vreg_l7a>;
\tvdd-1.3-rfa-supply = <&vreg_l2e>;
\tvdd-3.3-ch0-supply = <&vreg_l10e>;
\tvdd-3.3-ch1-supply = <&vreg_l11e>;

\tstatus = "okay";
};

/* WCN3991 蓝牙：QUPV3 SE1 四线 UART + hci_qca serdev 驱动 */
&uart1 {
\tstatus = "okay";

\tbluetooth {
\t\tcompatible = "qcom,wcn3991-bt";

\t\t/* WCN3991 的 NVM 未烧录有效 BD 地址，必须用本地管理地址，否则内核标记 HCI_UNCONFIGURED 无法启动 */
\t\tlocal-bd-address = [02 00 00 5a ad 01];

\t\tvddio-supply = <&vreg_l11a>;
\t\tvddxo-supply = <&vreg_l7a>;
\t\tvddrf-supply = <&vreg_l2e>;
\t\tvddch0-supply = <&vreg_l10e>;

\t\tmax-speed = <3200000>;
\t};
};
'''

MARK = 'qcom,wcn3991-bt'

for arg in sys.argv[1:]:
    p = pathlib.Path(arg)
    s = p.read_text()
    if MARK in s:
        if "local-bd-address" not in s:
            s = s.replace(
                '\t\tcompatible = "qcom,wcn3991-bt";',
                '\t\tcompatible = "qcom,wcn3991-bt";\n\n'
                '\t\t/* WCN3991 的 NVM 未烧录有效 BD 地址，必须用本地管理地址 */\n'
                '\t\tlocal-bd-address = [02 00 00 5a ad 01];',
                1)
            p.write_text(s)
            print(f"{arg}: 已补 local-bd-address")
        else:
            print(f"{arg}: wcn3991 已配置，跳过")
        continue
    if "qcom,wcn3990-bt" in s:
        s = s.replace("qcom,wcn3990-bt", "qcom,wcn3991-bt")
        p.write_text(s)
        print(f"{arg}: wcn3990-bt -> wcn3991-bt")
        continue
    if not s.endswith("\n"):
        s += "\n"
    p.write_text(s + NEW)
    print(f"{arg}: WiFi/BT(wcn3991) 已启用")
