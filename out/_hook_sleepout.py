import pathlib

p = pathlib.Path('/home/yao14/gauguin/scripts/build-gauguin.sh')
s = p.read_text()

old1 = '''python3 "$PATCH/patch_panel_reset.py" "$PANEL"
grep -q "gauguin panel reset timing" "$PANEL" || { echo "!! 面板复位补丁失败"; exit 1; }
'''
new1 = '''python3 "$PATCH/patch_panel_reset.py" "$PANEL"
grep -q "gauguin panel reset timing" "$PANEL" || { echo "!! 面板复位补丁失败"; exit 1; }
python3 "$PATCH/patch_panel_sleepout.py" "$PANEL"
grep -q "gauguin panel sleep-out first" "$PANEL" || { echo "!! 面板 sleep-out 补丁失败"; exit 1; }
'''

old2 = '''    python3 "$PATCH/patch_panel_reset.py" "$PANEL_TM"
    grep -q "gauguin panel reset timing" "$PANEL_TM" || { echo "!! 天马面板复位补丁失败"; exit 1; }
'''
new2 = '''    python3 "$PATCH/patch_panel_reset.py" "$PANEL_TM"
    grep -q "gauguin panel reset timing" "$PANEL_TM" || { echo "!! 天马面板复位补丁失败"; exit 1; }
    python3 "$PATCH/patch_panel_sleepout.py" "$PANEL_TM"
    grep -q "gauguin panel sleep-out first" "$PANEL_TM" || { echo "!! 天马面板 sleep-out 补丁失败"; exit 1; }
'''

if 'patch_panel_sleepout.py' not in s:
    s = s.replace(old1, new1, 1)
    s = s.replace(old2, new2, 1)
    p.write_text(s)
    print('build script updated with sleepout patch')
else:
    print('already present')
