#!/usr/bin/env python3
"""启用 modem (mpss) 与 adsp，并指定 qcom/ 下的固件路径（幂等）。

- ath10k WCN3990 的 QMI 走 QRTR，IPCRTR 通道由 modem 的 glink-edge 提供；
  mpss 的 auto_boot=false，需要用户空间 echo start > state（见 modem-start 服务）。
- adsp 的 auto_boot=true，但固件放在 rootfs（probe 时还读不到），
  由 modem-start 服务按 adsp → modem 的顺序 echo start 拉起。
- modem 的 DOG watchdog 崩溃疑似与 adsp 服务缺失有关，所以一并启用。

用法: python3 patch_modem_dts.py <dts> [...]
"""
import pathlib
import re
import sys

MPSS = '''&mpss {
\tstatus = "okay";
\tfirmware-name = "qcom/modem.mdt";
};'''

ADSP = '''&adsp {
\tstatus = "okay";
\tfirmware-name = "qcom/adsp.mdt";
};'''

for arg in sys.argv[1:]:
    p = pathlib.Path(arg)
    s = p.read_text()
    changed = []

    # --- mpss ---
    if 'firmware-name = "qcom/modem.mdt"' not in s:
        if re.search(r'&mpss \{\s*status = "okay";\s*\};', s):
            s = re.sub(r'&mpss \{\s*status = "okay";\s*\};', MPSS, s, count=1)
            changed.append("mpss firmware-name")
        elif "&mpss {" in s:
            print(f"{arg}: &mpss 块格式不符，请人工检查")
        else:
            s += "\n/* modem(mpss)：WiFi 的 QMI/QRTR 依赖 modem 的 glink-edge */\n" + MPSS + "\n"
            changed.append("mpss 启用")

    # --- adsp ---
    if 'firmware-name = "qcom/adsp.mdt"' not in s:
        if "&adsp {" in s:
            print(f"{arg}: &adsp 块已存在但无 firmware-name，请人工检查")
        else:
            s += "\n/* adsp：modem 依赖的 QMI 服务；固件在 rootfs，由 modem-start 拉起 */\n" + ADSP + "\n"
            changed.append("adsp 启用")

    if changed:
        p.write_text(s)
        print(f"{arg}: " + ", ".join(changed))
    else:
        print(f"{arg}: 已配置，跳过")
