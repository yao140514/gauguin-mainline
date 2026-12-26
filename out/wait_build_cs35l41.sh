#!/bin/bash
for i in $(seq 1 50); do
  if grep -q "^EXIT=" /home/yao14/gauguin/tmp/build_cs35l41.log 2>/dev/null; then
    break
  fi
  sleep 5
done
tail -n 25 /home/yao14/gauguin/tmp/build_cs35l41.log
