#!/bin/sh
echo "=== matched voice-like kallsyms ==="
grep -iE 'q6voice|voc_|msm_pcm_voice|q6cvp|q6cvs|voice_mhi' /proc/kallsyms | head -10
echo "=== voc substring ==="
grep -iE 'voc' /proc/kallsyms | head -10
echo "=== remoteproc ==="
for r in /sys/class/remoteproc/*; do echo "$(cat $r/name): $(cat $r/state)"; done
