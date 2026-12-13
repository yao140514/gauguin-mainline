#!/usr/bin/env python3
"""gauguin DTS: USB 双角色（OTG host / peripheral）（幂等）

改动：
  - usb_1_dwc3: dr_mode peripheral -> otg，加 usb-role-switch
  - 默认角色仍是 peripheral，保留 USB 串口/RNDIS 调试通道
  - 需要 U 盘时运行时切 host：
      echo host > /sys/class/usb_role/<switch>/role
      echo 1 > /sys/devices/platform/regulator-otg-vbus/state

用法:
    python3 patch_usb_host_dts.py <sm7225-xiaomi-gauguin.dts>
"""
import pathlib
import sys

MARK = "gauguin usb dual role v1"

path = pathlib.Path(sys.argv[1] if len(sys.argv) > 1
                    else "arch/arm64/boot/dts/qcom/sm7225-xiaomi-gauguin.dts")
src = path.read_text()

if MARK in src:
    print("usb dual role already applied")
    sys.exit(0)

old = """&usb_1_dwc3 {
\tmaximum-speed = "high-speed";
\tdr_mode = "peripheral";
};"""
new = """/* """ + MARK + """: 双角色，默认 peripheral（保留串口/RNDIS），
 * 需要 host 时把 /sys/class/usb_role/<switch>/role 写成 host
 */
&usb_1_dwc3 {
\tmaximum-speed = "high-speed";
\tdr_mode = "otg";
\tusb-role-switch;
\trole-switch-default-mode = "peripheral";
};"""

if old not in src:
    sys.exit("!! 找不到 usb_1_dwc3 的 peripheral 定义（可能已被改过）")

src = src.replace(old, new, 1)
path.write_text(src)
print("usb dual role patch applied")
