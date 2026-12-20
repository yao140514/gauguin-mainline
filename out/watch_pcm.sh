#!/bin/sh
i=1
while [ $i -le 40 ]; do
	for p in /proc/[0-9]*; do
		pid=${p#/proc/}
		for fd in "$p"/fd/*; do
			t=$(readlink "$fd" 2>/dev/null)
			case "$t" in
			*/snd/*)
				echo "$(cut -d' ' -f1 /proc/uptime) pid=$pid comm=$(cat "$p/comm" 2>/dev/null) fd=${fd##*/} -> $t"
				;;
			esac
		done
	done
	i=$((i+1))
	sleep 0.2
done
echo DONE
