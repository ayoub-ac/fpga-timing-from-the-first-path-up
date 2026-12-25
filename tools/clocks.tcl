# clocks.tcl - one design with pins and its clock reports: -tclargs way n outdir rtldir
lassign $argv way n out rtl
set_param general.maxThreads 1
file mkdir $out
read_vhdl -vhdl2008 $rtl/clkways.vhd
synth_design -top clkways -part xc7a35tcsg324-1 -generic WAY=$way -generic N=$n
create_clock -name clk -period 10 [get_ports clk]
read_xdc $rtl/clkways.xdc
if {$way == 1} { create_generated_clock -name half -source [get_ports clk] -divide_by 2 [get_pins half_reg/Q] }
if {$way == 2} { create_generated_clock -name gated -source [get_ports clk] -divide_by 1 [get_pins -of [get_nets c] -filter {DIRECTION == OUT}] }
proc buffers {} { return [lsort [get_property REF_NAME [get_cells -hier -filter {REF_NAME =~ BUF*}]]] }
puts "@@ SYNTH [buffers]"
opt_design
puts "@@ OPT [buffers]"
place_design
route_design
puts "@@ ROUTE [buffers]"
report_clock_networks -file $out/networks.rpt
report_clock_utilization -file $out/clocks.rpt
report_timing -from [get_cells x_reg] -to [get_cells {r_reg[0]}] -file $out/timing.rpt
report_timing -hold -from [get_cells x_reg] -to [get_cells {r_reg[0]}] -file $out/hold.rpt
report_timing_summary -max_paths 1 -file $out/summary.rpt
foreach t {max min} {
  set p [get_timing_paths -delay_type $t -from [get_cells x_reg] -to [get_cells {r_reg[0]}]]
  puts "@@ $t SLACK [get_property SLACK $p] SKEW [get_property SKEW $p] DATA [get_property DATAPATH_DELAY $p]"
  set w [get_timing_paths -delay_type $t]
  puts "@@ worst $t SLACK [get_property SLACK $w] SKEW [get_property SKEW $w] [get_property STARTPOINT_PIN $w] [get_property ENDPOINT_PIN $w]"
}
puts "@@ LOC [get_property LOC [get_cells -hier -filter {REF_NAME =~ BUF*}]]"
puts "@@ DONE"
