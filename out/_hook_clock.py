import pathlib

p = pathlib.Path('/home/yao14/gauguin/scripts/build-gauguin.sh')
s = p.read_text()

# csot 面板：保电补丁 -> gpio 日志补丁
old1 = '''python3 "$PATCH/patch_panel_keep_power.py" "$PANEL"
grep -q "gauguin panel keep power" "$PANEL" || { echo "!! 面板保电补丁失败"; exit 1; }
'''
new1 = '''python3 "$PATCH/patch_panel_gpio_log.py" "$PANEL"
grep -q "gauguin panel reset gpio log" "$PANEL" || { echo "!! 面板 GPIO 日志补丁失败"; exit 1; }
'''

# tianma 面板：同上
old2 = '''    python3 "$PATCH/patch_panel_keep_power.py" "$PANEL_TM"
    grep -q "gauguin panel keep power" "$PANEL_TM" || { echo "!! 天马面板保电补丁失败"; exit 1; }
'''
new2 = '''    python3 "$PATCH/patch_panel_gpio_log.py" "$PANEL_TM"
    grep -q "gauguin panel reset gpio log" "$PANEL_TM" || { echo "!! 天马面板 GPIO 日志补丁失败"; exit 1; }
'''

# DSI 时钟日志
old3 = '''DSI_MGR="drivers/gpu/drm/msm/dsi/dsi_manager.c"
python3 "$PATCH/patch_dsi_trace.py" "$DSI_MGR"
grep -q "gauguin dsi trace" "$DSI_MGR" || { echo "!! DSI 时序日志补丁失败"; exit 1; }
'''
new3 = '''DSI_MGR="drivers/gpu/drm/msm/dsi/dsi_manager.c"
python3 "$PATCH/patch_dsi_trace.py" "$DSI_MGR"
grep -q "gauguin dsi trace" "$DSI_MGR" || { echo "!! DSI 时序日志补丁失败"; exit 1; }
DSI_PHY="drivers/gpu/drm/msm/dsi/phy/dsi_phy_10nm.c"
python3 "$PATCH/patch_dsi_clock_trace.py" "$DSI_PHY"
grep -q "gauguin dsi clock trace" "$DSI_PHY" || { echo "!! DSI 时钟日志补丁失败"; exit 1; }
'''

changed = False
if 'patch_panel_gpio_log.py' not in s:
    s = s.replace(old1, new1, 1)
    s = s.replace(old2, new2, 1)
    changed = True
if 'patch_dsi_clock_trace.py' not in s:
    s = s.replace(old3, new3, 1)
    changed = True

if changed:
    p.write_text(s)
    print('build script updated (gpio log + dsi clock trace)')
else:
    print('already present')
