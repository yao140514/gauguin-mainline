
### 续24：#139 SSP=6 结果与回滚（2026-12-19 16:40~16:45）

- #139 boot-apps75-ssp6：qcom_swrm_ssp_period() 改为 vendor 公式 → FRAME_CTRL val=0x5000f（row=50 col=16 ssp=6，dmesg SWR-FRAME 确认），slave 枚举成功，但开机时 sdw:3:0(TX slave) 报 Bus clash/Parity。
- hp139.sh 播放 30s 440Hz：用户反馈「没声音」；播放中 346f 仍 =0x60（PDM watchdog）；dmesg 显示 30 秒期间正常 0x1009？实际 dmesg 记录显示 218.479 启动成功（Q6PREP rc=0）→ 219.085 Q6TRIG 0（0.6s 就 STOP）。
- rx_testC（干净状态 + NORMAL_DSM_OUT + CLS_H_NORMAL 组合）：aplay 报 pcm_write EIO（0.6 秒内），Q6EV 0x1009 只 4 次 → **#139(ssp=6) 让 RX 播放也退化成 TX 一样的 EIO**；因此 testB/testC 的 EIO 是 #139 导致，NORMAL 组合在 #138 配置下还没真正测过。
- DTS 寄存器观察：#138 起用户态设置了 ULP/CLSH_DSM_OUT；rxmacro 0x408=0x67(bit1 HPH_L_EAR_SEL + CLSH_DSM_OUT)、0x488=0x65(CLSH_DSM_OUT)、0x440/0x4c0=0x09(DSM enable)、0x400/0x480=0x24(CLK_EN+PCM_RATE48k)、0x404/0x484=0x48、0x418/0x498=4、0x41c/0x49c=0x7e、0x108=1；regulator L11A/L14A=1800mV、BOB=3000mV；346f=0x60 仅在播放（PA 上电）期间出现，停播后 0x00。
- #140：回滚 qcom_swrm_ssp_period() 回 return 1（即 #138 的 SWR 配置），验证 NORMAL_DSM_OUT + CLS_H_NORMAL 组合（ULP 组合在 #138 上已确认能持续 RUNNING 30s 但无声）。
