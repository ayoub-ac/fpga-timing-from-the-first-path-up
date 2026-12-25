# multi.tcl - a path with two cycles: none, half (only the setup line) or both: -tclargs rtldir outdir case
lassign $argv rtl out case
set_param general.maxThreads 1
read_vhdl -vhdl2008 $rtl/twocycle.vhd
synth_design -top twocycle -part xc7a35tcsg324-1 -mode out_of_context
create_clock -name clk -period 4 [get_ports clk]
set from [get_cells {x_reg* y_reg*}]; set to [get_cells p_reg*]
if {$case ne "none"} { set_multicycle_path 2 -setup -from $from -to $to }
if {$case eq "both"} { set_multicycle_path 1 -hold -from $from -to $to }
opt_design; place_design; phys_opt_design; route_design
set f [open $out/multi-$case.csv w]
set a [get_timing_paths -from $from -to $to]; set h [get_timing_paths -hold -from $from -to $to]
puts $f "case,setup_req,setup_slack,longest,hold_req,hold_slack,hold_data,hold_fail,luts,nodes"
set bad [llength [get_timing_paths -hold -from $from -to $to -slack_lesser_than 0 -max_paths 10000]]
puts $f "$case,[get_property REQUIREMENT $a],[get_property SLACK $a],[get_property DATAPATH_DELAY $a],[get_property REQUIREMENT $h],[get_property SLACK $h],[get_property DATAPATH_DELAY $h],$bad,[llength [get_cells -hier -filter {REF_NAME =~ LUT*}]],[llength [get_nodes -of [get_nets -hier]]]"
close $f
report_timing -hold -no_header -from $from -to $to -file $out/multi-$case-hold.rpt
puts "MULTI done"
