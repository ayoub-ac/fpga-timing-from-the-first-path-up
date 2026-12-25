#!/bin/bash
# monitor.sh - the six versions of the monitor keep the same samples (GHDL): bash tests/monitor.sh
set -e
B=$(cd "$(dirname "$0")/.." && pwd); W=$(mktemp -d); cd "$W"
ghdl -a --std=08 "$B/rtl/monitor.vhd" "$B/rtl/monitor_ring.vhd" "$B/tests/monitor_tb.vhd"
ghdl -e --std=08 monitor_tb
for s in 0 1 2 3 4 5; do for seed in 1 2 3 4 5; do ghdl -r --std=08 monitor_tb -gSTEP=$s -gSEED=$seed --ieee-asserts=disable; done; done
rm -r "$W"
