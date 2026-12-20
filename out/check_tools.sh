#!/bin/sh
which strace
which ltrace
which gdb
ls /usr/bin | grep -iE 'strace|gdb|trace'
python3 -c 'import alsaaudio' 2>&1 | head -2
