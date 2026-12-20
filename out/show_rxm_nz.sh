#!/bin/sh
awk 'NR>=35 && NR<=1031 {if ($2 != "0" && $2 != "00" && $2 != "0x0" && $2 != "") print}' /tmp/regmaps_out.txt | head -200
