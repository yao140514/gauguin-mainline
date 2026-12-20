#!/bin/sh
dmesg | grep -iE 'asoc|dapm|wcd|sound|route|snd' | head -80
echo DONE
