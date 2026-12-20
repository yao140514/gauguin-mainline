#!/usr/bin/env python3
"""把 AW8624 集成步骤插入 build-gauguin.sh（幂等）"""
import pathlib

p = pathlib.Path("/home/yao14/gauguin/scripts/build-gauguin.sh")
s = p.read_text()

if "2.8/6 AW8624" not in s:
    anchor = ('grep -q "gauguin touch resume" '
              'drivers/input/touchscreen/novatek-nt36672c-spi.c || '
              '{ echo "!! 触摸唤醒补丁失败"; exit 1; }\n')
    block = anchor + """
# ---------- 2.8 AW8624 触觉（i2c10@0x5a）----------
log "2.8/6 集成 AW8624 触觉"
python3 "$PATCH/patch_aw8624_dts.py" "$DTS"
grep -q "awinic,aw8624_haptic" "$DTS" || { echo "!! AW8624 DTS 补丁失败"; exit 1; }
python3 "$PATCH/patch_aw8624_port.py" .
grep -q "gauguin aw8624 port v2" drivers/input/misc/aw8624.c || { echo "!! AW8624 驱动补丁失败"; exit 1; }
"""
    assert anchor in s, "找不到触摸补丁锚点"
    s = s.replace(anchor, block, 1)

if "--enable INPUT_AW8624" not in s:
    anchor2 = "    --enable BT --enable BT_HCIUART --enable BT_HCIUART_QCA \\\n"
    assert anchor2 in s, "找不到 BT config 锚点"
    s = s.replace(anchor2, anchor2 + "    --enable INPUT_AW8624 \\\n", 1)

if "CONFIG_INPUT_AW8624=y" not in s:
    anchor3 = ('grep -q "^CONFIG_BT_HCIUART=y" .config || '
               '{ echo "!! BT_HCIUART 未内建（检查 POWER_SEQUENCING）"; exit 1; }\n')
    assert anchor3 in s, "找不到 BT 校验锚点"
    s = s.replace(anchor3, anchor3 +
                  'grep -q "^CONFIG_INPUT_AW8624=y" .config || '
                  '{ echo "!! AW8624 选项未生效"; exit 1; }\n', 1)

p.write_text(s)
print("build-gauguin.sh: AW8624 步骤已插入")
