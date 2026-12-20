#!/usr/bin/env python3
# 修复 wcd_clsh_ctrl_set_state：恢复 vendor 的位掩码状态机语义
import pathlib
p = pathlib.Path('/home/yao14/gauguin/linux-7.3.7/sound/soc/codecs/wcd-clsh-v2.c')
s = p.read_text()

old = '''	switch (clsh_event) {
	case WCD_CLSH_EVENT_PRE_DAC:
		_wcd_clsh_ctrl_set_state(ctrl, nstate, CLSH_REQ_ENABLE, mode);
		break;
	case WCD_CLSH_EVENT_POST_PA:
		_wcd_clsh_ctrl_set_state(ctrl, nstate, CLSH_REQ_DISABLE, mode);
		break;
	}

	ctrl->state = nstate;
	ctrl->mode = mode;

	return 0;
}'''

new = '''	switch (clsh_event) {
	case WCD_CLSH_EVENT_PRE_DAC:
		/* already in requested state (vendor wcd_cls_h_fsm) */
		if (ctrl->state & nstate)
			return 0;
		/*
		 * Match vendor wcd_cls_h_fsm: Class-H analog resources are
		 * configured once when the first PA is enabled; combined states
		 * (e.g. HPHL+HPHR) are no-ops, so a second PA must not re-run
		 * force_iq_ctl and clobber the configured state.
		 */
		if (ctrl->state == WCD_CLSH_STATE_IDLE)
			_wcd_clsh_ctrl_set_state(ctrl, nstate, CLSH_REQ_ENABLE,
						 mode);
		ctrl->state |= nstate;
		break;
	case WCD_CLSH_EVENT_POST_PA:
		if (!(ctrl->state & nstate))
			return 0;
		ctrl->state &= ~nstate;
		/* tear down Class-H only when the last PA is disabled */
		if (ctrl->state == WCD_CLSH_STATE_IDLE)
			_wcd_clsh_ctrl_set_state(ctrl, nstate, CLSH_REQ_DISABLE,
						 mode);
		break;
	}

	ctrl->mode = mode;

	return 0;
}'''

if 'combined states' in s:
    print("FSM_ALREADY_PATCHED")
elif old in s:
    s = s.replace(old, new, 1)
    p.write_text(s)
    print("FSM_PATCHED")
else:
    raise SystemExit("FSM anchor not found")
