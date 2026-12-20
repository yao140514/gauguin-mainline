#!/bin/sh
L=/home/yao14/gauguin/linux-7.3.7
echo "############ stream.c flow_mode / port params 相关 ############"
grep -n "flow_mode\|data_mode\|sdw_program_port_params\|sdw_program_slave_port_params\|port_params" $L/drivers/soundwire/stream.c | head -40
echo
echo "############ bus.h 210-245 ############"
sed -n '205,245p' $L/drivers/soundwire/bus.h
echo
echo "############ sdw.h struct sdw_port_params ############"
grep -n "struct sdw_port_params" -A20 $L/include/linux/soundwire/sdw.h
echo
echo "############ sdw_registers.h 240-300 ############"
sed -n '240,300p' $L/include/linux/soundwire/sdw_registers.h
