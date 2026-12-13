# 从 Novatek fw bin 生成内核 C 头文件（固件数据 + 分区表）
#
# 解析规则与 vendor nt36xxx_fw_update.c 的 nvt_bin_header_parser() 完全一致：
#   头部 [0:3]  = header 结束偏移
#   [0x00 + n*12]  BIN_addr   （ILM/DLM 两个分区）
#   [0x04 + n*12]  SRAM_addr
#   [0x08 + n*12]  size
#   [0x18 + n*4]   crc        （hw_crc 模式直接用 bin 里的 golden crc）
#   [0x28] bit4 = 是否有 overlay 段，低 4 位 = overlay 段数
#   0x30 起每 16 字节一个 info 段：SRAM_addr, size, BIN_addr, crc
#
# 用法: python3 gen_fw_header.py <fw.bin> <输出头文件>
import pathlib
import sys

src = pathlib.Path(sys.argv[1])
dst = pathlib.Path(sys.argv[2])
blob = src.read_bytes()


def word(off):
    return (blob[off] | (blob[off + 1] << 8) |
            (blob[off + 2] << 16) | (blob[off + 3] << 24))


end = word(0)
pos = 0x30
info_sec_num = 0
while pos < end:
    info_sec_num += 1
    pos += 0x10

ovly_sec_num = ((blob[0x28] & 0x10) >> 4) and (blob[0x28] & 0x0F) or 0
partition = 2 + ovly_sec_num + info_sec_num

parts = []
for idx in range(partition):
    if idx < 2:                      # ILM / DLM
        bin_addr = word(0 + idx * 12)
        sram = word(4 + idx * 12)
        size = word(8 + idx * 12)
        crc = word(0x18 + idx * 4)
    elif idx < 2 + info_sec_num:     # info 段
        p = 0x30 + 0x10 * (idx - 2)
        sram, size, bin_addr, crc = word(p), word(p + 4), word(p + 8), word(p + 12)
    else:                            # overlay 段，位于 DLM 数据开头
        p = parts[1][0] + 0x10 * (idx - 2 - info_sec_num)
        sram, size, bin_addr, crc = word(p), word(p + 4), word(p + 8), word(p + 12)
    parts.append((bin_addr, sram, size, crc))

for i, (b, s, z, c) in enumerate(parts):
    print("part%d bin=0x%06X sram=0x%06X size=0x%06X crc=0x%08X"
          % (i, b, s, z, c))
    assert b + z <= len(blob), "分区越界"

lines = ["/* 由 gen_fw_header.py 从 %s 生成，请勿手改 */" % src.name,
         "#define NVT_FW_BLOB_SIZE %d" % len(blob),
         "",
         "static const u8 nvt_fw_blob[NVT_FW_BLOB_SIZE] = {"]
for i in range(0, len(blob), 16):
    chunk = blob[i:i + 16]
    lines.append("\t" + " ".join("0x%02x," % b for b in chunk))
lines.append("};")
lines.append("")
lines.append("#define NVT_FW_NPARTS %d" % partition)
lines.append("static const struct nvt_fw_partition nvt_fw_parts[NVT_FW_NPARTS] = {")
for b, s, z, c in parts:
    lines.append("\t{ %d, %d, %d, 0x%08x }," % (b, s, z, c))
lines.append("};")
lines.append("")

dst.write_text("\n".join(lines))
print("wrote %s (%d partitions, %d bytes blob)" % (dst, partition, len(blob)))
