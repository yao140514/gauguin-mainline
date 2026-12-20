#!/usr/bin/env python3
# 给 wcd-clsh-v2.c 加 CLSH3 调试日志（临时）
import pathlib
p = pathlib.Path('/home/yao14/gauguin/linux-7.3.7/sound/soc/codecs/wcd-clsh-v2.c')
s = p.read_text()
if 'CLSH3' in s:
    print("ALREADY_PATCHED")
    raise SystemExit(0)

def insert(fn, code):
    global s
    i = s.index(fn)
    j = s.index('{', i)
    k = s.index('\n', j) + 1
    s = s[:k] + code + '\n' + s[k:]

insert('static void wcd_clsh_v3_state_hph_l(',
       '\tdev_info(ctrl->comp->dev, "CLSH3 hph_l req=%d en=%d mode=%d users b=%d f=%d\\n", req_state, is_enable, mode, ctrl->buck_users, ctrl->flyback_users);')
insert('static void wcd_clsh_v3_flyback_ctrl(',
       '\tdev_info(component->dev, "CLSH3 fb_ctrl en=%d mode=%d users=%d\\n", enable, mode, ctrl->flyback_users);')
insert('static void wcd_clsh_v3_buck_ctrl(',
       '\tdev_info(component->dev, "CLSH3 buck_ctrl en=%d mode=%d users=%d\\n", enable, mode, ctrl->buck_users);')
insert('static void wcd_clsh_v3_force_iq_ctl(',
       '\tdev_info(component->dev, "CLSH3 force_iq en=%d mode=%d\\n", enable, mode);')
insert('static int _wcd_clsh_ctrl_set_state(',
       '\tdev_info(ctrl->comp->dev, "CLSH3 set_state req=%d en=%d mode=%d\\n", req_state, is_enable, mode);')

p.write_text(s)
print("CLSH_LOG_PATCHED")
