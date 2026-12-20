#!/usr/bin/env python3
"""修正 uart1(BT) 的引脚偏置（幂等）。

sm6350.dtsi 把 qup_uart1_rx 配成 bias-disable（浮空）。WCN3990 未上电或
未驱动 TX 时该线处于三态，浮空 RX 会收到垃圾数据，hci_h4 报
"Frame reassembly failed (-84)"，随后 QCA 版本读取全部失败。
主线 msm8998 的 wcn3990 设备对此的标准做法：RX 上拉、CTS 下拉。

用法: python3 patch_uart_bias_dts.py <dts> [...]
"""
import pathlib
import sys

NEW = '''
/* WCN3990 未驱动 TX 时 RX 线三态，必须上拉，否则收到垃圾数据 */
&qup_uart1_rx {
\t/delete-property/ bias-disable;
\tbias-pull-up;
};

/* CTS 下拉，匹配模块驱动能力（与主线其它 wcn3990 设备一致） */
&qup_uart1_cts {
\t/delete-property/ bias-disable;
\tbias-pull-down;
};
'''

MARK = "bias-pull-up;\n\t};\n};\n\n/* CTS"

for arg in sys.argv[1:]:
    p = pathlib.Path(arg)
    s = p.read_text()
    if "&qup_uart1_rx" in s:
        print(f"{arg}: uart1 偏置已修正，跳过")
        continue
    if not s.endswith("\n"):
        s += "\n"
    p.write_text(s + NEW)
    print(f"{arg}: uart1 RX 上拉 / CTS 下拉 已应用")
