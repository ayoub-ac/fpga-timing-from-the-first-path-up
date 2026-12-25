# spread.tcl - one signal and 64 loads at places that this script chooses:
#   vivado -mode batch -source tools/spread.tcl -tclargs rtl/spread.vhd out.csv
lassign $argv src out
set_param general.maxThreads 1
read_vhdl -vhdl2008 $src
set f [open $out w]; puts $f "case,copies,loads,first,near,far,watched,places"
proc build {n copies} {
  synth_design -top spread -part xc7a35tcsg324-1 -mode out_of_context -generic N=$n -generic COPIES=$copies
  create_clock -name clk -period 0.5 [get_ports clk]
}
proc lut_of {i} { return [get_cells -of [get_nets -of [get_pins q_reg\[$i\]/D]] -filter {REF_NAME =~ LUT*}] }
proc load {i site} { place_cell [lut_of $i] $site/A6LUT q_reg\[$i\] $site/AFF }
proc wire {from to} { return [get_property DATAPATH_NET_DELAY [get_timing_paths -from [get_cells $from] -to [get_cells $to]]] }
proc finish {name copies n watched list} {
  global f
  route_design -quiet
  set w1 {}; for {set k 0} {$k < $copies} {incr k} { lappend w1 [wire first_reg en_reg\[$k\]] }
  set w2 {}; for {set i 0} {$i < $n} {incr i} { lappend w2 [wire en_reg\[[expr {$i * $copies / $n}]\] q_reg\[$i\]] }
  set s [lsort -real $w2]
  set way [get_property ROUTE [get_nets -of [get_pins en_reg\[0\]/Q]]]
  if {$copies == 1 && $name ne "far"} { puts "@@ $name $way" }
  puts $f "$name,$copies,$n,[lindex [lsort -real $w1] end],[lindex $s 0],[lindex $s end],[lindex $w2 $watched],$list"
  flush $f; close_design
}
# 64 places over the whole lower part of the device, sorted by quarters and then by groups of four
set xs {2 10 30 36 40 48 56 62}; set ys {6 18 30 42 57 69 81 93}
set far {}
foreach qy {0 1} { foreach qx {0 1} { foreach gy {0 1} { foreach gx {0 1} { foreach ly {0 1} { foreach lx {0 1} {
  lappend far SLICE_X[lindex $xs [expr {4 * $qx + 2 * $gx + $lx}]]Y[lindex $ys [expr {4 * $qy + 2 * $gy + $ly}]] } } } } } }
set quarter {SLICE_X11Y24 SLICE_X52Y24 SLICE_X11Y75 SLICE_X52Y75}
set small {}
foreach q {0 1 2 3} { for {set g 0} {$g < 4} {incr g} {
  set x [lindex {6 35 44 58} [expr {2 * ($q % 2) + $g % 2}]]; set y [lindex {12 36 63 87} [expr {2 * ($q / 2) + $g / 2}]]; lappend small SLICE_X${x}Y$y } }
foreach {copies places} [list 1 SLICE_X35Y49 4 $quarter 16 $small] {
  build 64 $copies
  place_cell first_reg SLICE_X37Y49/AFF
  for {set k 0} {$k < $copies} {incr k} { place_cell en_reg\[$k\] [lindex $places $k]/AFF }
  for {set i 0} {$i < 64} {incr i} { load $i [lindex $far $i] }
  finish far $copies 64 0 "$places | $far"
}
# the same 64 loads in a block of 8 x 8 slices, and one load alone at the place of load 0
set block {SLICE_X4Y93}
foreach x {2 3 4 5 6 7 8 9} { foreach y {86 87 88 89 90 91 92 93} { if {"SLICE_X${x}Y$y" ne "SLICE_X4Y93"} { lappend block SLICE_X${x}Y$y } } }
set mixed [concat SLICE_X4Y93 [lrange $far 1 end]]
foreach {name n list} [list alone 1 SLICE_X4Y93 block 64 $block mixed 64 $mixed urgent 64 $mixed] {
  build $n 1
  if {$name eq "urgent"} { create_clock -name clk -period 10 [get_ports clk]; set_max_delay 0.5 -from [get_cells {en_reg[0]}] -to [get_cells {q_reg[0]}] }
  place_cell first_reg SLICE_X4Y80/AFF en_reg[expr {"\[0\]"}] SLICE_X4Y85/AFF
  for {set i 0} {$i < $n} {incr i} { load $i [lindex $list $i] }
  finish $name 1 $n 0 $list
}
close $f
puts "SPREAD done"
