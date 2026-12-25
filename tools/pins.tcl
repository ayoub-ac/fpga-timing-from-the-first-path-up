# pins.tcl - setup, hold and clock-to-output at the pins: -tclargs rtldir outdir
lassign $argv rtl out
set_param general.maxThreads 1
file mkdir $out
read_vhdl -vhdl2008 $rtl/pins.vhd
set f [open $out/pins.csv w]; puts $f "way,check,corner,clock,data,slack"
proc receiver {f out name} {
  foreach t {max min} {
    set p [get_timing_paths -delay_type $t -to [get_ports q]]
    puts $f "$name,receiver-$t,[get_property CORNER $p],,,[get_property SLACK $p]"
    report_timing -delay_type $t -to [get_ports q] -no_header -file $out/receiver$name-$t.rpt
  }
}
foreach way {0 1 3} {
  synth_design -top pins -part xc7a35tcsg324-1 -generic WAY=$way
  create_clock -name clk -period 10 [get_ports clk]
  set_property -dict {PACKAGE_PIN E3 IOSTANDARD LVCMOS33} [get_ports clk]
  set_property -dict {PACKAGE_PIN G13 IOSTANDARD LVCMOS33} [get_ports d]
  set_property -dict {PACKAGE_PIN B11 IOSTANDARD LVCMOS33 SLEW FAST} [get_ports q]
  set_property -dict {PACKAGE_PIN A11 IOSTANDARD LVCMOS33 SLEW FAST} [get_ports clk_out]
  set_input_delay -clock clk 0 [get_ports d]
  set_output_delay -clock clk 0 [get_ports q]
  opt_design; place_design; route_design
  puts "@@ way $way [get_property LOC [get_cells {di_reg qo_reg}]]"
  foreach {name from to} {in d di_reg out qo_reg q} {
    foreach t {max min} { foreach c {Slow Fast} {
      set a [expr {$name eq "in" ? [get_ports $from] : [get_cells $from]}]; set b [expr {$name eq "in" ? [get_cells $to] : [get_ports $to]}]
      set p [get_timing_paths -delay_type $t -corner $c -from $a -to $b]
      puts $f "$way,$name-$t,$c,[get_property [expr {$name eq "in" ? "ENDPOINT_CLOCK_DELAY" : "STARTPOINT_CLOCK_DELAY"}] $p],[get_property DATAPATH_DELAY $p],[get_property SLACK $p]"
      report_timing -delay_type $t -corner $c -from $a -to $b -no_header -file $out/way$way-$name-$t-$c.rpt
    } }
  }
  report_datasheet -file $out/datasheet$way.rpt
  # a receiver with 2.0 ns of setup and 0.5 ns of hold, and 0.5 ns of wire
  # [common
  set_output_delay -clock clk -max 2.5 [get_ports q]
  set_output_delay -clock clk -min 0.0 [get_ports q]
  # ]common
  if {$way == 0} { receiver $f $out 0 }
  if {$way == 1} { receiver $f $out 1 }
  if {$way in {0 3}} {
    set shift [expr {$way == 3 ? "-invert" : ""}]
    eval create_generated_clock -name out_clk -source [get_pins forward/C] -divide_by 1 $shift [get_ports clk_out]
    set_output_delay -clock out_clk 0 [get_ports q]
    if {$way == 0} { foreach t {max min} { foreach c {Slow Fast} {
      set p [get_timing_paths -delay_type $t -corner $c -to [get_ports q]]
      puts $f "2,out-$t,$c,[get_property ENDPOINT_CLOCK_DELAY $p],[get_property DATAPATH_DELAY $p],[get_property SLACK $p]"
    } } }
    # [forwarded
    set_output_delay -clock out_clk -max 2.0 [get_ports q]
    set_output_delay -clock out_clk -min -0.5 [get_ports q]
    # ]forwarded
    receiver $f $out [expr {$way == 0 ? 2 : 3}]
  }
  flush $f
  close_design
}
close $f
puts "PINS done"
