import pathlib

p = pathlib.Path('/home/yao14/gauguin/scripts/build-gauguin.sh')
s = p.read_text()

old1 = '''python3 "$PATCH/patch_panel_keepalive.py" "$PANEL"
grep -q "gauguin panel keepalive" "$PANEL" || { echo "!! 面板保活补丁失败"; exit 1; }
'''
new1 = '''python3 "$PATCH/patch_panel_keepalive.py" "$PANEL"
grep -q "gauguin panel keepalive" "$PANEL" || { echo "!! 面板保活补丁失败"; exit 1; }
python3 "$PATCH/patch_panel_noop_dpms.py" "$PANEL"
grep -q "gauguin panel noop dpms" "$PANEL" || { echo "!! 面板 noop DPMS 补丁失败"; exit 1; }
'''

old2 = '''    python3 "$PATCH/patch_panel_keepalive.py" "$PANEL_TM"
    grep -q "gauguin panel keepalive" "$PANEL_TM" || { echo "!! 天马面板保活补丁失败"; exit 1; }
'''
new2 = '''    python3 "$PATCH/patch_panel_keepalive.py" "$PANEL_TM"
    grep -q "gauguin panel keepalive" "$PANEL_TM" || { echo "!! 天马面板保活补丁失败"; exit 1; }
    python3 "$PATCH/patch_panel_noop_dpms.py" "$PANEL_TM"
    grep -q "gauguin panel noop dpms" "$PANEL_TM" || { echo "!! 天马面板 noop DPMS 补丁失败"; exit 1; }
'''

if 'patch_panel_noop_dpms.py' not in s:
    s = s.replace(old1, new1, 1)
    s = s.replace(old2, new2, 1)
    p.write_text(s)
    print('build script updated with noop dpms')
else:
    print('already present')
