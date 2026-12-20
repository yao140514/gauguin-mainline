#!/bin/sh
echo "=== WCDHWP / SPA / SWR from dmesg ==="
dmesg | grep -E "WCDHWP|SPA |SWRPE|SWRTP|SWRCMP|Q6TRIG|Q6PREP|WCDFX|TXMDEC" | tail -40
echo "=== done ==="
