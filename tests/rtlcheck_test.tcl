# rtlcheck_test.tcl - tools/rtlcheck.tcl on three designs: bash tools/viv.sh tests/rtlcheck_test.tcl; result: results/rtlcheck.txt
set b $::env(BOOK); source $b/tools/rtlcheck.tcl
set o $b/results/rtlcheck.txt; set f [open $o w]; close $f
rename puts tclputs
proc puts {args} { tclputs {*}$args; if {[llength $args] == 1} { set f [open $::o a]; if {![string match "-----*" [lindex $args 0]]} { tclputs $f [lindex $args 0] }; close $f } }
foreach {name top files} {la la_top {rtl/volume1/sync_bit.vhd rtl/volume1/uart_rx.vhd rtl/volume1/uart_tx.vhd rtl/volume1/la_core.vhd rtl/volume1/la_top.vhd} shapes shapes rtl/shapes.vhd onebuf onebuf rtl/onebuf.vhd} {
  create_project -in_memory -part xc7a35tcsg324-1
  foreach x $files { read_vhdl -vhdl2008 $b/$x }
  puts "== $name"
  synth_design -top $top -part xc7a35tcsg324-1 -rtl
  rtl_check
  close_project
}
