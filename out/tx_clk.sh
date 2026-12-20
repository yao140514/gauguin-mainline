#!/bin/sh
CS=/sys/kernel/debug/clk/clk_summary
grep -iE 'tx|rx|mclk|macro|swr|dcodec|lpass' "$CS" > /tmp/clk_idle.txt 2>/dev/null
arecord -D hw:0,0 -f S16_LE -r 48000 -c 2 --buffer-size=96000 -d 1 /tmp/rec_c.wav >/tmp/arec_c.log 2>&1 &
P=$!
sleep 0.12 2>/dev/null || true
grep -iE 'tx|rx|mclk|macro|swr|dcodec|lpass' "$CS" > /tmp/clk_rec.txt 2>/dev/null
wait $P
echo "=== clk diff (idle vs rec) ==="
diff /tmp/clk_idle.txt /tmp/clk_rec.txt | head -50
echo "=== clk_rec lines with enable_count>0 (col1-3) ==="
awk 'NR==1 || $5+0 > 0 {print}' /tmp/clk_rec.txt | head -40
echo "=== arecord ==="
cat /tmp/arec_c.log
echo DONE
