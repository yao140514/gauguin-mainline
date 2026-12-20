import pathlib

p = pathlib.Path('/home/yao14/gauguin/scripts/build-gauguin.sh')
s = p.read_text()

old = '''python3 "$PATCH/patch_panel_wake.py" "$PANEL"
grep -q "gauguin panel wake debug" "$PANEL" || { echo "!! 面板唤醒补丁失败"; exit 1; }
'''
new = '''python3 "$PATCH/patch_panel_wake.py" "$PANEL"
grep -q "gauguin panel wake debug" "$PANEL" || { echo "!! 面板唤醒补丁失败"; exit 1; }
# DTS 实际 compatible 是 tianma,nt36672c，运行中的是这颗驱动
PANEL_TM="drivers/gpu/drm/panel/panel-tianma-nt36672c.c"
if [ -f "$PANEL_TM" ]; then
    python3 "$PATCH/patch_panel_wake.py" "$PANEL_TM"
    grep -q "gauguin panel wake debug" "$PANEL_TM" || { echo "!! 天马面板唤醒补丁失败"; exit 1; }
fi
'''
if 'PANEL_TM' not in s:
    s = s.replace(old, new, 1)
    p.write_text(s)
    print('build script updated for tianma panel')
else:
    print('already present')
