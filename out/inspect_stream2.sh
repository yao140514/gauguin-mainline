#!/bin/sh
L=/home/yao14/gauguin/linux-7.3.7
echo "############ sdw_fill_port_params 的调用者 ############"
grep -rn "sdw_fill_port_params" $L/drivers/ $L/sound/ --include=*.c --include=*.h
echo
echo "############ stream.c 131-252 (sdw_program_slave_port_params 全文) ############"
sed -n '125,255p' $L/drivers/soundwire/stream.c
echo
echo "############ stream.c 60-125 (_sdw_program_slave_port_params) ############"
sed -n '60,125p' $L/drivers/soundwire/stream.c
