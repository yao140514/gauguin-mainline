#!/bin/bash
cd /home/yao14/gauguin
bash scripts/build-gauguin.sh 7.3.7 > /home/yao14/gauguin/tmp/build_cs35l41_lv.log 2>&1
echo "EXITCODE=$?" >> /home/yao14/gauguin/tmp/build_cs35l41_lv.log
