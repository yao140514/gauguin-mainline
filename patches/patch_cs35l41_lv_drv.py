#!/usr/bin/env python3
"""gauguin: 主线 CS35L41 驱动兼容 CS35L41LV（DEVID 0x35A41）+ vendor class-H BST 配置（幂等 v1）

设备实测（#145 首次上机）：
  cs35l41 0-0040: CS35L41 Device ID (35A41). Expected ID 35A40
→ 该机芯片是 CS35L41LV（vendor techpack 驱动 CS35L41LV_CHIP_ID=0x35a41，probe 里额外接受它）。
vendor 处理（techpack/audio/asoc/codecs/cs35l41/cs35l41.c）：
  - probe 检查: if (regid != chipid_match && regid != CS35L41LV_CHIP_ID)
  - component probe 对芯片写 BSTCVRT_VCTRL2=0x5（BST_CTL_LIM_EN=1, BST_CTL_SEL=01 Class H tracking，
    注释 "Apply to B2 chip as well"）；restore 时若 DEVID_OTP==LV 也写 0x5
本补丁：
  1) include/sound/cs35l41.h 加 CS35L41LV_CHIP_ID 0x35a41
  2) cs35l41.c probe 接受 LV
  3) cs35l41.c component_probe 写 VCTRL2=0x5
  4) cs35l41-lib.c 未知 REVID 的 errata 不再致命（改 warn，返回 0）；打印 REVID 由 probe 的 dev_info 已有
用法: patch_cs35l41_lv_drv.py <内核源码根目录，默认 .>
"""
import pathlib
import shutil
import sys
import time

MARK = "gauguin cs35l41 lv"
root = pathlib.Path(sys.argv[1] if len(sys.argv) > 1 else ".")
hdr = root / "include/sound/cs35l41.h"
cod = root / "sound/soc/codecs/cs35l41.c"
lib = root / "sound/soc/codecs/cs35l41-lib.c"

s = cod.read_text()
if MARK in s:
    print("cs35l41 lv already applied")
    sys.exit(0)

ts = time.strftime("%m%d-%H%M%S")
for p in (hdr, cod, lib):
    shutil.copy2(p, p.with_name(p.name + ".bak-cs35l41-lv-" + ts))

# 1) header: LV chip id
h = hdr.read_text()
old = "#define CS35L41R_CHIP_ID\t\t0x35b40\n"
if old not in h:
    sys.exit("!! header: 找不到 CS35L41R_CHIP_ID 锚点")
h = h.replace(old, old + "#define CS35L41LV_CHIP_ID\t\t0x35a41 /* gauguin cs35l41 lv */\n", 1)
hdr.write_text(h)

# 2) probe: 接受 LV
old = "\tif (regid != chipid_match) {\n"
if old not in s:
    sys.exit("!! cs35l41.c: 找不到 device id 检查锚点")
s = s.replace(old,
              "\t/* gauguin cs35l41 lv: CS35L41LV (DEVID 0x35a41) 也接受 */\n"
              "\tif (regid != chipid_match && regid != CS35L41LV_CHIP_ID) {\n", 1)

# 3) component_probe: VCTRL2 = 0x5（vendor: Class H tracking + BST lim）
old = "\treturn wm_adsp2_component_probe(&cs35l41->dsp, component);\n}\n\nstatic void cs35l41_component_remove"
if old not in s:
    sys.exit("!! cs35l41.c: 找不到 component_probe 锚点")
s = s.replace(old,
              "\t/* gauguin cs35l41 lv: BST_CTL_LIM_EN=1, BST_CTL_SEL=01 (Class H tracking)，vendor 对所有芯片写 0x5 */\n"
              "\tregmap_write(cs35l41->regmap, CS35L41_BSTCVRT_VCTRL2, 0x5);\n"
              "\n"
              "\treturn wm_adsp2_component_probe(&cs35l41->dsp, component);\n"
              "}\n\nstatic void cs35l41_component_remove", 1)
cod.write_text(s)

# 4) lib: 未知 REVID errata 不致命
l = lib.read_text()
old = ("\tdefault:\n"
       "\t\tret = -EINVAL;\n"
       "\t\trev = \"XX\";\n"
       "\t\tbreak;\n"
       "\t}\n\n"
       "\tif (ret)\n"
       "\t\tdev_err(dev, \"Failed to apply %s errata patch: %d\\n\", rev, ret);\n")
if old not in l:
    sys.exit("!! cs35l41-lib.c: 找不到 errata default 锚点")
new = ("\tdefault:\n"
       "\t\t/* gauguin cs35l41 lv: 未知 REVID 不致命，仅提示 */\n"
       "\t\tdev_warn(dev, \"gauguin cs35l41 lv: no errata for REVID %02X\\n\", reg_revid);\n"
       "\t\tret = 0;\n"
       "\t\trev = \"XX\";\n"
       "\t\tbreak;\n"
       "\t}\n\n"
       "\tif (ret)\n"
       "\t\tdev_err(dev, \"Failed to apply %s errata patch: %d\\n\", rev, ret);\n")
l = l.replace(old, new, 1)
lib.write_text(l)
print("cs35l41 lv patch applied")
