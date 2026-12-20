import pathlib

p = pathlib.Path('/home/yao14/gauguin/scripts/build-gauguin.sh')
s = p.read_text()

# 1) 去掉 keepalive / noop DPMS 两步（csot + tianma）
rm_blocks = [
'''python3 "$PATCH/patch_panel_keepalive.py" "$PANEL"
grep -q "gauguin panel keepalive" "$PANEL" || { echo "!! 面板保活补丁失败"; exit 1; }
python3 "$PATCH/patch_panel_noop_dpms.py" "$PANEL"
grep -q "gauguin panel noop dpms" "$PANEL" || { echo "!! 面板 noop DPMS 补丁失败"; exit 1; }
''',
'''    python3 "$PATCH/patch_panel_keepalive.py" "$PANEL_TM"
    grep -q "gauguin panel keepalive" "$PANEL_TM" || { echo "!! 天马面板保活补丁失败"; exit 1; }
    python3 "$PATCH/patch_panel_noop_dpms.py" "$PANEL_TM"
    grep -q "gauguin panel noop dpms" "$PANEL_TM" || { echo "!! 天马面板 noop DPMS 补丁失败"; exit 1; }
''',
]
for b in rm_blocks:
    s = s.replace(b, '', 1)

# 2) DSI trace -> DSI keep-on
old = '''DSI_MGR="drivers/gpu/drm/msm/dsi/dsi_manager.c"
python3 "$PATCH/patch_dsi_trace.py" "$DSI_MGR"
grep -q "gauguin dsi trace" "$DSI_MGR" || { echo "!! DSI 时序日志补丁失败"; exit 1; }
'''
new = '''DSI_MGR="drivers/gpu/drm/msm/dsi/dsi_manager.c"
python3 "$PATCH/patch_dsi_keep_on.py" "$DSI_MGR"
grep -q "gauguin dsi keep on" "$DSI_MGR" || { echo "!! DSI 保活补丁失败"; exit 1; }
'''
if 'patch_dsi_keep_on.py' not in s:
    s = s.replace(old, new, 1)

p.write_text(s)
print('build script updated: keepalive/noop removed, dsi keep-on added')
