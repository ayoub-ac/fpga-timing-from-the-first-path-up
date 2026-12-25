# cdc.tcl - nine crossings and what the reports say about them: -tclargs rtldir outdir
lassign $argv rtl out
set_param general.maxThreads 1
file mkdir $out
read_vhdl -vhdl2008 $rtl/crossings.vhd
synth_design -top crossings -part xc7a35tcsg324-1 -mode out_of_context
create_clock -name clk_a -period 10 [get_ports clk_a]
create_clock -name clk_b -period 8 [get_ports clk_b]
report_cdc -no_header -file $out/cdc.rpt
report_cdc -no_header -details -file $out/details.rpt
report_clock_interaction -no_header -file $out/before.rpt
set_max_delay -datapath_only 8 -from [get_clocks clk_a] -to [get_clocks clk_b]
report_clock_interaction -no_header -file $out/maxdelay.rpt
set_clock_groups -asynchronous -group clk_a -group clk_b
report_clock_interaction -no_header -file $out/groups.rpt
report_exceptions -no_header -ignored -file $out/ignored.rpt
report_exceptions -no_header -file $out/exceptions.rpt
puts "@@ now an exception for a register that does not exist"
set_false_path -from [get_cells no_such_reg] -to [get_clocks clk_b]
puts "CDC done"
