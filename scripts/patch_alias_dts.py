#!/usr/bin/env python3
"""给 gauguin DTS 加 serial0/serial1 aliases（幂等）。

qcom_geni_serial 用 of_alias_get_id(node, "serial") 取端口号，
缺少 alias 时返回 -ENODEV(-19)，probe 直接失败并打印 "Invalid line -19"，
导致 uart1（WCN3990 蓝牙）从来没有被拉起过。

用法: python3 patch_alias_dts.py <dts> [...]
"""
import pathlib
import sys

NEW = '''
/* geni-uart 需要 serialN alias 才能 probe（蓝牙 uart1 依赖它） */
/ {
\taliases {
\t\tserial0 = &uart9;
\t\tserial1 = &uart1;
\t};
};
'''

MARK = "serial1 = &uart1"

for arg in sys.argv[1:]:
    p = pathlib.Path(arg)
    s = p.read_text()
    if MARK in s:
        print(f"{arg}: serial alias 已存在，跳过")
        continue
    if not s.endswith("\n"):
        s += "\n"
    p.write_text(s + NEW)
    print(f"{arg}: 已添加 serial0/serial1 alias")
