#!/bin/bash
# onebuf.sh - simulation of rtl/onebuf.vhd with GHDL; result: results/onebuf.txt
b=$(pwd); w=$(mktemp -d); cd "$w" || exit 1; g=ghdl
$g -a --std=08 "$b/rtl/onebuf.vhd" "$b/tests/onebuf_tb.vhd" && $g -e --std=08 onebuf_tb && $g -r --std=08 onebuf_tb 2>&1 | sed "s#$b/##" | tee "$b/results/onebuf.txt"
cd /; rm -r "$w"
