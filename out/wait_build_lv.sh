#!/bin/bash
for i in $(seq 1 70); do
  if grep -q "^EXITCODE=" /home/yao14/gauguin/tmp/build_cs35l41_lv.log 2>/dev/null; then
    break
  fi
  sleep 5
done
grep -nE "cs35l41 lv|error|Error|FAIL|失败|完成|EXITCODE" /home/yao14/gauguin/tmp/build_cs35l41_lv.log | tail -n 15
ls -la /home/yao14/gauguin/out/boot.img
