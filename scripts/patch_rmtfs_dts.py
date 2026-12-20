#!/usr/bin/env python3
"""添加 rmtfs 共享内存节点（幂等）。

modem 固件通过 rmtfs 共享内存读写 EFS 文件（校准/配置），需要 host 侧
rmtfs 用户空间服务响应。缺少该节点时 modem 会在初始化中途被自己的
watchdog 判定停滞（dog_hal_common.c:180 DOG detects stalled initialization），
进而导致 WCN3991 的 wcnss 服务无法注册到 QRTR、ath10k 收不到 FW_READY。

地址沿用同平台 FP4（sm7225-fairphone-fp4.dts）的固定位置：XBL 每次分配的
物理地址相同。

用法: python3 patch_rmtfs_dts.py <dts> [...]
"""
import pathlib
import sys

NEW = '''
/*
 * rmtfs 共享内存：modem 通过它读写 EFS 文件，需要 host 侧 rmtfs 服务。
 * 地址与同平台 FP4 相同（XBL 固定分配）。
 */
&reserved_memory {
\trmtfs_mem: rmtfs@efe01000 {
\t\tcompatible = "qcom,rmtfs-mem";
\t\treg = <0x0 0xefe01000 0x0 0x600000>;
\t\tno-map;

\t\tqcom,client-id = <1>;
\t\tqcom,vmid = <QCOM_SCM_VMID_MSS_MSA>;
\t};
};
'''

MARK = "qcom,rmtfs-mem"

for arg in sys.argv[1:]:
    p = pathlib.Path(arg)
    s = p.read_text()
    if MARK in s:
        print(f"{arg}: rmtfs-mem 已存在，跳过")
        continue
    if not s.endswith("\n"):
        s += "\n"
    p.write_text(s + NEW)
    print(f"{arg}: 已添加 rmtfs-mem 节点")
