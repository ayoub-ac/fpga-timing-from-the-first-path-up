#!/bin/bash
# sins.sh - the design with six mistakes simulates without a complaint (GHDL): bash tests/sins.sh
set -e
B=$(cd "$(dirname "$0")/.." && pwd); W=$(mktemp -d); cd "$W"
ghdl -a --std=08 "$B/rtl/sins.vhd" "$B/tests/sins_tb.vhd"; ghdl -e --std=08 sins_tb; ghdl -r --std=08 sins_tb --ieee-asserts=disable
rm -r "$W"
