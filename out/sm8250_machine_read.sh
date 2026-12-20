#!/bin/bash
F=/home/yao14/gauguin/linux-7.3.7/sound/soc/qcom/sm8250.c
echo "=== sm8250.c 关键解析 ==="
wc -l $F
grep -n "link-name\|dai-link\|of_get_child\|of_for_each\|dynamic\|no_pcm\|dpcm\|platform" $F | head -40
echo "=== sm8250 解析函数 ==="
grep -n "^static int\|^static struct\|^static const" $F | head -30
echo SM8250_MACHINE_READ_DONE
