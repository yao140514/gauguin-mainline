#!/usr/bin/env python3
"""让 WCN3991 WiFi/BT 的 LDO 常开并设置正确电压（幂等）。

问题：ath10k 要等 WiFi 芯片通过 QMI 发出 FW_READY 才调用 hif_power_up 打开
LDO，但芯片没电就不会发 FW_READY —— 死锁。实测五路 LDO 的 enable count
全是 0，L4A（vdd-0.8-cx-mx）甚至停在 352mV。

做法：给 L4A/L7A/L2E/L10E/L11E 加 regulator-boot-on + regulator-always-on，
并把 L4A/L7A/L2E 的最小电压抬到实际工作电压（0.8V / 1.8V / 1.304V）。

用法: python3 patch_wifi_ldo_dts.py <dts> [...]
"""
import pathlib
import re
import sys

# 目标最小电压（只为需要抬压的三路）
MIN_VOLT = {
    "l4a": 800000,
    "l7a": 1800000,
    "l2e": 1304000,
}
TARGETS = ["l4a", "l7a", "l2e", "l10e", "l11e"]


def patch_ldo(s, name):
    pat = re.compile(r"(vreg_%s: ldo\d+ \{)(.*?)(\n\t\t\};)" % name, re.S)
    m = pat.search(s)
    if not m:
        return s, False
    body = m.group(2)
    if "regulator-always-on" in body:
        return s, False
    new_body = body
    if name in MIN_VOLT:
        new_body = re.sub(r"regulator-min-microvolt = <\d+>;",
                          "regulator-min-microvolt = <%d>;" % MIN_VOLT[name],
                          new_body, count=1)
    new_body = new_body.replace(
        "\t\t\tregulator-initial-mode",
        "\t\t\tregulator-boot-on;\n\t\t\tregulator-always-on;\n\t\t\tregulator-initial-mode",
        1)
    return s[:m.start(2)] + new_body + s[m.end(2):], True


for arg in sys.argv[1:]:
    p = pathlib.Path(arg)
    s = p.read_text()
    changed = []
    for name in TARGETS:
        s, ok = patch_ldo(s, name)
        if ok:
            changed.append(name)
    if changed:
        p.write_text(s)
        print(f"{arg}: 已设置常开 -> {', '.join(changed)}")
    else:
        print(f"{arg}: 已配置，跳过")
