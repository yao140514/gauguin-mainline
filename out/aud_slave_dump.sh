#!/bin/sh
echo "=== sdw2 play: SCP section (lines 40-90) ==="
sed -n '38,95p' /tmp/sdw2_play.txt
echo "=== sdw2 idle: SCP section ==="
sed -n '38,95p' /tmp/sdw2_idle.txt
echo "=== DONE ==="
