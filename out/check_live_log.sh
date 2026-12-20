#!/bin/sh
# 在 kmsg_live.log（上一轮崩溃前）里找 adsp/q6/audio 时间线
echo "=== adsp/remoteproc/ipa 行 ==="
grep -aE 'remoteproc|adsp|ipa |q6afe|q6asm|q6core' /root/kmsg_live.log | head -30
echo "=== 崩溃相关 ==="
grep -aiE 'crash|fatal|watchdog|Oops|panic' /root/kmsg_live.log | head -20
echo "=== 文件行数/最后 5 行 ==="
wc -l /root/kmsg_live.log; tail -5 /root/kmsg_live.log
