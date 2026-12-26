#!/bin/sh
echo "=== arecA log ==="; cat /tmp/arecA.log 2>/dev/null
echo "=== pcm0p status ==="; cat /proc/asound/card0/pcm0p/sub0/status 2>/dev/null | head -6
echo "=== pcm0c status ==="; cat /proc/asound/card0/pcm0c/sub0/status 2>/dev/null | head -6
echo "=== who has /dev/snd ==="; fuser -v /dev/snd/pcmC0D0p /dev/snd/pcmC0D0c 2>&1 | head -8
echo CHKPCM_DONE
