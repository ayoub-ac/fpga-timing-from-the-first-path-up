#!/bin/bash
# experiments.sh - repeats the experiments of the book, one or several: bash tools/experiments.sh NAME ...      without a name: the list
# They write into results/, over our files. Afterwards "git diff --stat results" shows what is different on your computer.
cd "$(dirname "$0")/.." || exit 1
B=$(pwd); R=$B/rtl; O=$B/results; LA=$B/out/la/route.dcp; A35=xc7a35tcsg324-1; AU10=xcau10p-sbvb484-1-e
D="Default Default Default Default"; FIVE="5.8 5.9 6.0 6.1 6.2"
v() { bash tools/viv.sh "tools/$1.tcl" "${@:2}"; }
ask() { local n; for n; do v ask "$B/tests/ask/$n.txt" "$O/ask/$n.txt" "$LA"; done; }

# name | what
list() { grep -E '^  [0-9a-z-]+\) *#' "$B/tools/experiments.sh" | sed -E 's/^  ([0-9a-z-]+)\) *# (.*)$/\1|\2/' | awk -F'|' '{printf "  %-14s %s\n", $1, $2}'; }

run() {
  case $1 in
  la) # the logic analyzer of volume 1, complete; the experiments with "needs la" open its checkpoint
    mkdir -p out/la/rtl; cp rtl/volume1/* out/la/rtl/; cp tools/flow.tcl out/la/; bash tools/viv.sh out/la/flow.tcl "$B/out/la";;
  01-chip) # tiles, sites and pins of two devices (needs la)
    v chip xc7a35ticsg324-1L "$O/chip/a35" "$LA"; v chip $AU10 "$O/chip/au10"; ask 01;;
  01-hop) # one inverter at many distances
    v hop "$R/hop.vhd" "$O/hop.csv";;
  02-slices) # control sets, two functions in one LUT, the smallest area for 64 flip-flops
    python3 tools/synth.py 02-; mkdir -p "$O/pack"; v pack "$R/ctrlset.vhd" "$O/pack/4-a.csv" 4 1 8 16 32 64; v pack "$R/ctrlset.vhd" "$O/pack/0-a.csv" 0 1 8 16; v pack "$R/ctrlset.vhd" "$O/pack/0-b.csv" 0 32 64;;
  03-routes) # the time of many routes, in two families
    v route "$R/hop.vhd" "$O/route-dist.csv" $A35 up right right2 border; v route "$R/hop.vhd" "$O/route-pins.csv" $A35 pins slow
    v route "$R/hop.vhd" "$O/route-au10.csv" $AU10 au_up au_right; v route "$R/hop.vhd" "$O/route-au10-pins.csv" $AU10 au_pins;;
  03-wires) # which wires begin in a switch box, and where they can be left
    v wires $A35 "$O/wires.csv" INT_L_X30Y60 INT_R_X31Y60 INT_L_X10Y60 INT_L_X4Y0; v wires $AU10 "$O/wires-au10.csv" INT_X18Y90;;
  03-fan) # one register with many loads
    rm -f "$O/fan.csv"; v fan "$R/fan.vhd" "$O/fan.csv" "1 0 1 1.5" "4 0 1 1.5" "16 0 1 1.5" "64 0 1 1.5" "256 0 1 1.5" "1000 0 1 1.5" "4000 0 1 1.5" "1000 0 0 1.5" "1000 50 1 1.5" "1000 200 1 1.5" "1000 0 -1 1.5" "4000 0 -1 1.5"
    v spread "$R/spread.vhd" "$O/spread.csv";;
  03-mesh) # the same LUTs with near and with far connections
    v mesh "$R/mesh.vhd" "$O/reports/03-mesh-4096-false" 4096 false 3.0; v mesh "$R/mesh.vhd" "$O/reports/03-mesh-4096-true" 4096 true 3.0; v mesh "$R/mesh.vhd" "$O/reports/03-mesh-4096-true-room" 4096 true 3.0 room;;
  04-clocks) # five ways to half the frequency, and the global buffers
    for c in "0 64" "1 64" "1 20" "2 64" "3 64" "4 64"; do set -- $c; mkdir -p "$O/reports/04-way$1-$2"; v clocks "$1" "$2" "$O/reports/04-way$1-$2" "$R"; done
    mkdir -p "$O/bufg"; v bufg "$R" "$O/bufg/a.csv" 20 28 29 30; v bufg "$R" "$O/bufg/b.csv" 31 32 33 40;;
  05-pins) # one output with five settings
    v io "$R/clkout.vhd" "$O/io.csv";;
  06-memory) # block RAM, multipliers and their places
    python3 tools/synth.py 06-; P="RAMB36_X0Y2 DSP48_X1Y50 RAMB36_X0Y28"
    v place "$R/pipe.vhd" "$O/place.csv" "auto 0 - - -" "other 0 RAMB36_X0Y13 DSP48_X1Y26 RAMB36_X1Y13" "corner 0 $P" "corner 1 $P" "corner 2 $P" "corner 3 $P" "fixed 0 $P fixed";;
  07-grades) # the processor in several devices and speed grades
    python3 tools/synth.py 07-;;
  08-projects) # script and project mode, and what happens after a mistake
    bash tests/test_flow.sh; v project; v project2 typo port noclock period nopin;;
  09-elaborate) # who notices which mistake
    python3 tests/bugs.py; bash tests/generics.sh; bash tests/onebuf.sh; v elab; bash tools/viv.sh tests/rtlcheck_test.tcl; bash tools/viv.sh tests/loop.tcl;;
  10-synthesis) # attributes and options
    python3 tools/synth.py 10-; v keep; v retime; v synthopt;;
  11-constraints) # one routed design with different constraint files
    v cons; v scope; v badxdc "$R";;
  12-steps) # numbers after every step of the implementation
    v steps la la 10 "$D" delays; v steps la5 la 5 "$D"; v steps core core 6.0 "$D" delays; v estimate out/dcp/core.dcp wires; v incremental; v strategies; v newruns;;
  12-runs) # many builds of one processor; the results begin with "own-"
    v runs own-default "default $D -" "$FIVE 5.7 6.3 5.75 5.85 5.95 6.05 6.15 6.25"
    v runs own-strategies "explore Explore Explore Explore Explore -" "$FIVE" "extratiming Default ExtraTimingOpt Explore NoTimingRelaxation -" "$FIVE" "post Explore Explore Explore Explore Explore" "$FIVE" \
      "netdelay Default ExtraNetDelay_high AggressiveExplore NoTimingRelaxation -" "$FIVE" "quick RuntimeOptimized RuntimeOptimized - RuntimeOptimized -" "$FIVE";;
  13-sweep) # one result under other clocks (needs la)
    v sweep "$LA" "$O/sweep";;
  14-path) # the longest path in pieces, and its repair (needs la)
    v onepath "$LA" "$O/onepath"; v repair "$LA" "$O/onepath"; ask 14;;
  15-hold) # hold, skew, jitter and resets (needs la)
    v holdla "$LA" "$O/hold"; v holdfix "$R" "$O/hold"; v skew "$R" "$O/skew.csv"; v arst "$R" "$O/hold" 1000; v after_delay "$R" "$O/hold/chain.txt"
    v jitter "$R" "$O/jitter1.csv" pin:none:10.0:1:10.0:10.0 mmcm100:mmcm:10.0:1:10.0:5.0 mmcm145:mmcm:10.875:1:7.5:10.0
    v jitter "$R" "$O/jitter2.csv" mmcm600:mmcm:6.0:1:6.0:3.0 mmcm1200:mmcm:12.0:1:12.0:6.0 pll100:pll:10.0:1:10.0:5.0 mmcmd5:mmcm:50.0:5:10.0:5.0;;
  16-crossings) # what the reports say about paths between clocks
    v cdc "$R" "$O/cdc"; v edges "$R" "$O/cdc/edges.csv"; for c in groups limits; do v gray "$R" "$O/cdc" $c; done; for c in none half both; do v multi "$R" "$O/cdc" $c; done;;
  17-inputs) # setup and hold at the pins, and the 32 taps of a delay
    v pins "$R" "$O/pins"; v taps "$R" "$O/pins";;
  18-monitor) # five versions of a design that fails, each with three periods
    v monitor "$B" "$O/monitor" {0,1,2,3,4}:{5.0,4.9,5.1}; bash tests/monitor.sh;;
  18-floorplan) # a processor inside of rectangles
    v pblock "$B" "$O/pblock/run1.csv" {free,region,loose}:6.0 {free,region,loose}:5.8 {free,region,loose}:6.2
    v pblock "$B" "$O/pblock/run2.csv" {full,torn,close,tight}:6.0 {full,torn,close,tight}:5.8 {full,torn,close,tight}:6.2;;
  19-case) # a processor in seven versions, other strategies and speed grades
    v case "$B" "$O/case/run1.csv" {1,2,3,4,5,6,7}:6.0:default; v case "$B" "$O/case/run2.csv" 1:10.5:default 1:10.2:default 1:10.8:default 1:{6.0,5.5,6.5}:explore
    v case "$B" "$O/case/run3.csv" 1:{6.0,5.5,6.5}:retiming 1:{6.0,5.5,6.5}:advice; v case "$B" "$O/case/run4.csv" 1:{6.0,5.5,6.5}:default:2 1:{6.0,5.5,6.5}:default:3
    v case "$B" "$O/case/run5.csv" 7:{6.0,5.5,6.5}:explore 7:{6.0,5.5,6.5}:default:2 7:{6.0,5.5,6.5}:default:3; v case "$B" "$O/case/run6.csv" 7:{5.0,5.25}:default:2; v case "$B" "$O/case/run7.csv" 7:{5.0,5.25}:default:3
    v checkpoints 1 2 3 4 5 6 7; v whatif; v slacks;;
  20-bitstream) # five bitstreams of one design (needs la)
    mkdir -p out/bits; v bits "$LA" "$B/out/bits" "$O/bits"; for n in plain compressed flash user golden; do python3 tools/bitread.py out/bits/$n.bit > "$O/bits/$n.txt"; done;;
  21-ila) # what the logic analyzer inside the chip costs
    v ila "$R" "$O/ila/cost1.csv" 64:1024:none; v ila "$R" "$O/ila/cost2.csv" 16:1024:none 64:4096:none 64:16384:none 128:1024:none 64:1024:capture 64:1024:advanced 64:1024:pipe2
    n=1; for k in none pipe0 pipe2; do v ilacpu "$R" "$O/ila/cpu$n.csv" $k:6.0 $k:5.7 $k:6.3; n=$((n + 1)); done;;
  22-blocks) # catalog blocks: a system, three FIFOs, an old version
    v bd smartconnect build; v bd interconnect build; v bd smartconnect bad; v ipfifo; v iplock;;
  23-power) # power with three estimates of the activity, and the design checks
    bash tools/power.sh; v checks; bash tests/sins.sh;;
  24-daily) # the commands of daily.tcl
    v checkpoints 6 7; v dailytest;;
  ask) # all questions of tests/ask/ to the finished logic analyzer (needs la)
    ask 01 02 02b 02c 03 05 06 07 10 14;;
  *) echo "unknown: $1"; list; exit 1;;
  esac
}

[ $# -eq 0 ] && { echo "bash tools/experiments.sh NAME ...   with one of these names:"; list; exit; }
S=$(mktemp)
for n; do
  case $n in 01-chip|13-sweep|14-path|15-hold|20-bitstream|ask) [ -e "$LA" ] || run la;; esac
  run "$n"
done
# date, computer and folder are no results
find results -type f \( -name '*.rpt' -o -name '*.txt' \) -newer "$S" -exec sed -i -E "/^\| (Host|Date|Command) +:/d; s#$B/##g" {} +
rm -f "$S"
