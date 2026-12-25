# gray.tcl - a Gray counter that crosses the chip, with one of two constraints: -tclargs rtldir outdir groups|limits
lassign $argv rtl out case
set_param general.maxThreads 1
read_vhdl -vhdl2008 $rtl/gray.vhd
set f [open $out/gray-$case.csv w]; puts $f "case,period,longest,shortest,skew"
foreach period 8.0 {
  synth_design -top gray -part xc7a35tcsg324-1 -mode out_of_context
  create_clock -name clk_a -period 10 [get_ports clk_a]
  create_clock -name clk_b -period $period [get_ports clk_b]
  foreach {name region cells} {left X0Y0 {count_reg* ptr_reg*} right X1Y2 {s_reg* q_reg*}} {
    create_pblock $name
    resize_pblock $name -add CLOCKREGION_$region:CLOCKREGION_$region
    set_property IS_SOFT 0 [get_pblocks $name]
    add_cells_to_pblock $name [get_cells $cells]
  }
  if {$case eq "groups"} {
    set_clock_groups -asynchronous -group clk_a -group clk_b
  } else {
    # [limits
    set from [get_cells ptr_reg*]
    set to   [get_cells s_reg[0]*]
    set_max_delay 10 -datapath_only -from $from -to $to
    set_bus_skew 8 -from $from -to $to
    # ]limits
  }
  opt_design; place_design; route_design
  set l {}
  for {set i 0} {$i < 8} {incr i} { lappend l [get_property SLOW_MAX [get_net_delays -of [get_nets -of [get_pins ptr_reg[$i]/Q]] -to [get_pins s_reg[0][$i]/D]]] }
  set l [lsort -integer $l]
  puts $f "$case,$period,[lindex $l end],[lindex $l 0],[expr {[lindex $l end] - [lindex $l 0]}]"
  puts "@@ $case [get_property LOC [get_cells {ptr_reg[0] s_reg[0][0]}]]"
  if {$case eq "limits"} {
    report_bus_skew -no_header -file $out/busskew.rpt
    report_timing -no_header -to [get_cells s_reg[0]*] -file $out/datapath.rpt
  }
  close_design
}
close $f
puts "GRAY done"
