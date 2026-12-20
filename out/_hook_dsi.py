import pathlib

p = pathlib.Path('/home/yao14/gauguin/scripts/build-gauguin.sh')
s = p.read_text()

anchor = '''    grep -q "gauguin panel wake debug" "$PANEL_TM" || { echo "!! 天马面板唤醒补丁失败"; exit 1; }
fi
'''
block = '''    grep -q "gauguin panel wake debug" "$PANEL_TM" || { echo "!! 天马面板唤醒补丁失败"; exit 1; }
fi
DSI_MGR="drivers/gpu/drm/msm/dsi/dsi_manager.c"
python3 "$PATCH/patch_dsi_trace.py" "$DSI_MGR"
grep -q "gauguin dsi trace" "$DSI_MGR" || { echo "!! DSI 时序日志补丁失败"; exit 1; }
'''
if 'patch_dsi_trace.py' not in s:
    s = s.replace(anchor, block, 1)
    p.write_text(s)
    print('build script updated with dsi trace')
else:
    print('already present')
