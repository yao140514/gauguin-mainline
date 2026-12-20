import pathlib

p = pathlib.Path('/home/yao14/gauguin/scripts/build-gauguin.sh')
s = p.read_text()

# 1) 面板侧：调用触摸通知
old1 = '''python3 "$PATCH/patch_panel_keep_vddio.py" "$PANEL"
grep -q "gauguin panel keep vddio" "$PANEL" || { echo "!! 面板保电补丁失败"; exit 1; }
'''
new1 = '''python3 "$PATCH/patch_panel_keep_vddio.py" "$PANEL"
grep -q "gauguin panel keep vddio" "$PANEL" || { echo "!! 面板保电补丁失败"; exit 1; }
python3 "$PATCH/patch_panel_touch_notify.py" "$PANEL"
grep -q "gauguin panel touch notify" "$PANEL" || { echo "!! 面板触摸通知补丁失败"; exit 1; }
'''

old2 = '''    python3 "$PATCH/patch_panel_keep_vddio.py" "$PANEL_TM"
    grep -q "gauguin panel keep vddio" "$PANEL_TM" || { echo "!! 天马面板保电补丁失败"; exit 1; }
'''
new2 = '''    python3 "$PATCH/patch_panel_keep_vddio.py" "$PANEL_TM"
    grep -q "gauguin panel keep vddio" "$PANEL_TM" || { echo "!! 天马面板保电补丁失败"; exit 1; }
    python3 "$PATCH/patch_panel_touch_notify.py" "$PANEL_TM"
    grep -q "gauguin panel touch notify" "$PANEL_TM" || { echo "!! 天马面板触摸通知补丁失败"; exit 1; }
'''

# 2) 触摸侧：显示事件驱动的重新初始化
old3 = '''python3 "$PATCH/apply_touch.py" . || { echo "!! 触摸集成失败"; exit 1; }
'''
new3 = '''python3 "$PATCH/apply_touch.py" . || { echo "!! 触摸集成失败"; exit 1; }
python3 "$PATCH/patch_touch_resume.py" drivers/input/touchscreen/novatek-nt36672c-spi.c
grep -q "gauguin touch resume" drivers/input/touchscreen/novatek-nt36672c-spi.c || { echo "!! 触摸唤醒补丁失败"; exit 1; }
'''

changed = False
if 'patch_panel_touch_notify.py' not in s:
    s = s.replace(old1, new1, 1)
    s = s.replace(old2, new2, 1)
    changed = True
if 'patch_touch_resume.py' not in s:
    s = s.replace(old3, new3, 1)
    changed = True

if changed:
    p.write_text(s)
    print('build script updated with touch notify + touch resume')
else:
    print('already present')
