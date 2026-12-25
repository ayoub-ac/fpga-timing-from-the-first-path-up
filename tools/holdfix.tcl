# holdfix.tcl - a clock made by a flip-flop, routed twice: -tclargs rtldir outdir
lassign $argv rtl out
set_param general.maxThreads 1
file mkdir $out
read_vhdl -vhdl2008 $rtl/clkways.vhd
synth_design -top clkways -part xc7a35tcsg324-1 -generic WAY=1 -generic N=64
create_clock -name clk -period 10 [get_ports clk]
read_xdc $rtl/clkways.xdc
create_generated_clock -name half -source [get_ports clk] -divide_by 2 [get_pins half_reg/Q]
opt_design
place_design
set f [open $out/steps.csv w]
puts $f "step,corner,check,skew,logic,wire,slack"
proc record {f out step} {
  foreach c {Slow Fast} {
    config_timing_corners -corner $c -delay_type min_max
    config_timing_corners -corner [expr {$c eq "Slow" ? "Fast" : "Slow"}] -delay_type none
    foreach t {max min} {
      set p [get_timing_paths -delay_type $t -from [get_cells x_reg] -to [get_cells {r_reg[0]}]]
      puts $f "$step,$c,$t,[get_property SKEW $p],[get_property DATAPATH_LOGIC_DELAY $p],[get_property DATAPATH_NET_DELAY $p],[get_property SLACK $p]"
    }
    report_timing -hold -from [get_cells x_reg] -to [get_cells {r_reg[0]}] -no_header -file $out/$step-$c.rpt
  }
  config_timing_corners -corner Slow -delay_type min_max
  config_timing_corners -corner Fast -delay_type min_max
  set g [open $out/$step-pips.csv w]
  puts $g "from,to,tile,column,row"
  foreach p [get_pips -quiet -of [get_nets -of [get_pins x_reg/Q]]] {
    set t [get_tiles -of $p]
    puts $g "[get_nodes -uphill -of $p],[get_nodes -downhill -of $p],$t,[get_property COLUMN $t],[get_property ROW $t]"
  }
  close $g
}
record $f $out placed
# [route
route_design -no_timing_driven
report_timing -hold
route_design -unroute
route_design
report_timing -hold
# ]route
record $f $out routed
route_design -unroute
route_design -no_timing_driven
record $f $out blind
close $f
puts "HOLDFIX done"
