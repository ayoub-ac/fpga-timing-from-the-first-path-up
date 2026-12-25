#!/bin/bash
# power.sh - the power of the monitor with three estimates of its activity (Chapter 23): bash tools/power.sh      result: results/power/
export BOOK=$(pwd) LC_ALL=${LC_ALL:-en_US.UTF-8} PATH=${VIVADO:-$HOME/Xilinx/2025.2/Vivado}/bin:$PATH
o=$BOOK/results/power; mkdir -p "$o"; w=$(mktemp -d); cd "$w" || exit 1
run() { nice -n 19 vivado -mode batch -nojournal -log "$1$2.log" -source "$BOOK/tools/power.tcl" -tclargs "$@" > "$1$2.out" 2>&1; grep "^@@\|^ERROR\|nets matched" "$1$2.out"; }
for step in 4 5; do
run build $step
# [saif
xvhdl -2008 net.vhd "$BOOK/tests/monitor_net_tb.vhd" > a.txt 2>&1 || tail -5 a.txt
for size in 0 1000 60000; do
  xelab -L unisim monitor_net_tb -debug typical -generic_top "SIZE=$size" -s "s$size" > b.txt 2>&1 || tail -20 b.txt
  printf 'run 1 us\nopen_saif %s.saif\nlog_saif [get_objects -r /monitor_net_tb/dut/*]\nrun 20 us\nclose_saif\nquit\n' "$size" > run.tcl
  xsim "s$size" -tclbatch run.tcl > c.txt 2>&1 || tail -20 c.txt
done
# ]saif
run estimate $step
done
cd /; rm -r "$w"
