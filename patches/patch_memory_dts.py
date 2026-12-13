#!/usr/bin/env python3
"""gauguin DTS: 补回内存布局与 rmtfs 共享内存（幂等）

这两个节点是早期调试 ADSP/modem 时手工加进内核树 DTS 的，没同步到
patches 基线。重建 DTS 后缺失会导致：
  - /memory 只有 size 0（依赖 bootloader 填，实际未填）
  - reserved-memory 缺 rmtfs@efe01000 → ADSP/modem 无法通过 rmtfs
    共享内存通信 → sensor_process PD watchdog 崩溃 → wlan PD 起不来
    → ath10k 无 wlan0（实测表现就是 WiFi 消失）

用法:
    python3 patch_memory_dts.py <sm7225-xiaomi-gauguin.dts>
"""
import pathlib
import sys

MARK = "gauguin memory + rmtfs v1"

path = pathlib.Path(sys.argv[1] if len(sys.argv) > 1
                    else "arch/arm64/boot/dts/qcom/sm7225-xiaomi-gauguin.dts")
src = path.read_text()

if MARK in src:
    print("memory/rmtfs already applied")
    sys.exit(0)

NODE = """
/* """ + MARK + """: 6GB 机型的实际内存布局（sm6350.dtsi 默认让 bootloader 填，
 * 但 ABL 没填，内核拿到的 size 是 0） */
&{/memory@80000000} {
\tddr_device_type = <0x07>;
\treg = <0x0 0x80000000 0x0 0x3cc00000>,
\t      <0x1 0x0 0x1 0x0>,
\t      <0x0 0xc0000000 0x0 0x40000000>;
};

/* ADSP / modem 的共享内存通道（缺了会导致 sensor PD 崩溃、WiFi 起不来） */
&reserved_memory {
\trmtfs@efe01000 {
\t\tcompatible = "qcom,rmtfs-mem";
\t\treg = <0x0 0xefe01000 0x0 0x600000>;
\t\tno-map;
\t\tqcom,client-id = <1>;
\t\tqcom,vmid = <15>;
\t};
};
"""

path.write_text(src.rstrip("\n") + "\n" + NODE)
print("memory + rmtfs patch applied")
