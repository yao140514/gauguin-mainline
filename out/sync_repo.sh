#!/bin/bash
W=/mnt/c/Users/yao14/Documents/Trae-CN/temp_20261204_01
M=/mnt/c/Users/yao14/Documents/Trae-CN/gauguin-mainline-sha256
cd "$M" || exit 1
mkdir -p "$M/out"
cp -a "$W/README.md" "$W/REPRODUCE.md" "$W/CONVERSATION_LOG.md" "$M/"
n=0
while read -r f; do
  case "$f" in
    repo_diff.sh|repo_diff2.sh|mirror_candidates.sh|check_env.sh) continue;;
  esac
  cp -a "$W/out/$f" "$M/out/$f" && n=$((n+1))
done < <(comm -23 <(ls "$W/out" | sort) <(ls "$M/out" | sort) | while read -r f; do
  case "$f" in
    *.img|*.dtb|*.gz|*.wav|*.tar|Image|*.o|*.ko) continue;;
  esac
  if git check-ignore -q "out/$f"; then :; else echo "$f"; fi
done)
echo "copied extra files: $n"
echo "=== git status (first 40) ==="
git status --short | head -40
echo "=== count untracked/modified ==="
git status --short | wc -l
