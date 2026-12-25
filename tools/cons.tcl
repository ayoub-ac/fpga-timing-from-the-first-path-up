# cons.tcl - one routed design, and what Vivado says about it with different constraint files (Chapter 11):
#   bash tools/viv.sh tools/cons.tcl      results: results/cons/NAME.txt, good-*.rpt, both-*.rpt
set b $::env(BOOK); set out $b/results/cons; file mkdir $out
set_param general.maxThreads 2
set f [open $b/rtl/cons.xdc]; set good [read $f]; close $f
read_vhdl -vhdl2008 $b/rtl/cons.vhd
read_xdc $b/rtl/cons.xdc
synth_design -top cons -part xc7a35tcsg324-1
opt_design; place_design; phys_opt_design; route_design
write_checkpoint -force cons.dcp
report_clocks -file $out/good-clocks.rpt
report_exceptions -file $out/good-exceptions.rpt
report_exceptions -coverage -file $out/good-coverage.rpt
check_timing -verbose -file $out/good-check.rpt
report_timing -from [get_cells {x_reg[*]}] -to [get_cells {r_reg[*]}] -file $out/good-slow.rpt
report_timing -hold -from [get_cells {x_reg[*]}] -to [get_cells {r_reg[*]}] -file $out/good-slowhold.rpt

proc look {name} {
  set o [open $::out/$name.txt w]
  set c [check_timing -return_string]
  foreach {- kind n} [regexp -all -inline {checking (\w+) \((\d+)\)} $c] { if {$n > 0 && ![info exists had($kind)]} { puts $o "CHECK $kind $n"; set had($kind) 1 } }
  report_methodology -file m.rpt
  set f [open m.rpt]; set m [read $f]; close $f
  foreach {- rule sev text n} [regexp -all -inline -line {^\| ([A-Z]+-\d+)\s*\| ([\w ]+?)\s*\| (.+?)\s*\| (\d+)\s*\|} $m] { puts $o "METHOD $rule $n $sev: $text" }
  foreach {k t} {WNS max WHS min} { set p [get_timing_paths -quiet -delay_type $t]; if {[llength $p]} { puts $o "$k [get_property SLACK $p] [get_property STARTPOINT_PIN $p] [get_property ENDPOINT_PIN $p] [get_property EXCEPTION $p]" } else { puts $o "$k none" } }
  puts $o "CLOCKS [join [lmap c [get_clocks] {string cat $c = [get_property PERIOD [get_clocks $c]]}] { }]"
  puts $o "TIMED [llength [get_timing_paths -max_paths 5000 -unique_pins]]"
  foreach x [split [report_timing_summary -return_string] "\n"] { if {[regexp {^\s+-?\d+\.\d+\s+-?\d+\.\d+\s+\d+\s+(\d+)\s} $x - n]} { puts $o "SUMMARY $n"; break } }
  close $o
}
foreach {name from to} {
  good {} {}
  zero {-name clk  -period 12.5} {-name clk  -period 125.0}
  port {-period 12.5 [get_ports clk]} {-period 12.5 [get_ports clock]}
  nosclk {create_clock -name sclk -period 25.0 [get_ports sclk]} {}
  nohalf {create_generated_clock -name half -divide_by 2} {#}
  four {-divide_by 2} {-divide_by 4}
  nogroups {set_clock_groups} {# set_clock_groups}
  wide {# [slow} "set_multicycle_path 4 -setup -from \[get_clocks clk\]\nset_multicycle_path 3 -hold -from \[get_clocks clk\]"
  nohold {set_multicycle_path 3 -hold} {# set_multicycle_path 3 -hold}
  nomulti {set_multicycle_path} {# set_multicycle_path}
  noio {set_input_delay} {# set_input_delay}
  bufg {-period 12.5 [get_ports clk]} {-period 12.5 [get_pins clk_IBUF_BUFG_inst/O]}
  order {# [clocks} {set_false_path -from [get_clocks sclk]}
  both {# ]slow} {set_false_path -to [get_cells {r_reg[*]}]}
  falseall {# ]slow} {set_false_path -to [get_cells *_reg*]}
} {
  set t [string map [list $from $to] $good]
  if {$name in {nohalf nogroups nomulti nohold}} { set t [string map [list "\\\n" " "] $t]; set t [string map [list $from $to] [string map [list "\\\n" " "] $good]] }
  set f [open $name.xdc w]; puts $f $t; close $f
  reset_timing -quiet
  puts "@@BEGIN $name"
  read_xdc $name.xdc
  puts "@@END $name"
  look $name
  if {$name eq "both"} { report_exceptions -file $out/both-exceptions.rpt; report_exceptions -ignored -file $out/both-ignored.rpt }
}
