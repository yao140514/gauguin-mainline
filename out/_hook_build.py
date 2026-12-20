import pathlib

p = pathlib.Path('/home/yao14/gauguin/scripts/build-gauguin.sh')
s = p.read_text()
anchor = '# ---------- 3. lagoon DSI PLL'
block = (
    '# ---------- 2.6 面板唤醒诊断/时序（DPMS 开屏后黑屏定位） ----------\n'
    'log "2.6/6 面板唤醒补丁"\n'
    'python3 "$PATCH/patch_panel_wake.py" "$PANEL"\n'
    'grep -q "gauguin panel wake debug" "$PANEL" || { echo "!! 面板唤醒补丁失败"; exit 1; }\n\n'
)
if 'patch_panel_wake.py' not in s:
    i = s.index(anchor)
    s = s[:i] + block + s[i:]
    p.write_text(s)
    print('build script updated')
else:
    print('already present')
