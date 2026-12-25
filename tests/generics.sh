#!/bin/bash
# generics.sh - runs tests/generics.tcl; Vivado reads it from its input, so that it goes on after an error
export BOOK=$(pwd) LC_ALL=${LC_ALL:-en_US.UTF-8} PATH=${VIVADO:-$HOME/Xilinx/2025.2/Vivado}/bin:$PATH
w=$(mktemp -d); cd "$w" || exit 1
nice -n 19 vivado -mode tcl -nojournal -log v.log < "$BOOK/tests/generics.tcl" > out.txt 2>&1
grep "^@@\|Parameter\|ERROR\|WARNING\|Assert\|assert\|larger" out.txt | sed "s#$BOOK/##" > "$BOOK/results/generics.txt"
cd /; rm -r "$w"
