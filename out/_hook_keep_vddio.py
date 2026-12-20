import pathlib

p = pathlib.Path('/home/yao14/gauguin/scripts/build-gauguin.sh')
s = p.read_text()

old1 = '''python3 "$PATCH/patch_panel_gpio_log.py" "$PANEL"
grep -q "gauguin panel reset gpio log" "$PANEL" || { echo "!! 面板 GPIO 日志补丁失败"; exit 1; }
'''
new1 = '''python3 "$PATCH/patch_panel_gpio_log.py" "$PANEL"
grep -q "gauguin panel reset gpio log" "$PANEL" || { echo "!! 面板 GPIO 日志补丁失败"; exit 1; }
python3 "$PATCH/patch_panel_keep_vddio.py" "$PANEL"
grep -q "gauguin panel keep vddio" "$PANEL" || { echo "!! 面板保电补丁失败"; exit 1; }
'''

old2 = '''    python3 "$PATCH/patch_panel_gpio_log.py" "$PANEL_TM"
    grep -q "gauguin panel reset gpio log" "$PANEL_TM" || { echo "!! 天马面板 GPIO 日志补丁失败"; exit 1; }
'''
new2 = '''    python3 "$PATCH/patch_panel_gpio_log.py" "$PANEL_TM"
    grep -q "gauguin panel reset gpio log" "$PANEL_TM" || { echo "!! 天马面板 GPIO 日志补丁失败"; exit 1; }
    python3 "$PATCH/patch_panel_keep_vddio.py" "$PANEL_TM"
    grep -q "gauguin panel keep vddio" "$PANEL_TM" || { echo "!! 天马面板保电补丁失败"; exit 1; }
'''

if 'patch_panel_keep_vddio.py' not in s:
    s = s.replace(old1, new1, 1)
    s = s.replace(old2, new2, 1)
    p.write_text(s)
    print('build script updated with keep-vddio')
else:
    print('already present')
