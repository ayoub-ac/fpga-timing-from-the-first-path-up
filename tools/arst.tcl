# arst.tcl - recovery and removal of an asynchronous reset: -tclargs rtldir outdir n
lassign $argv rtl out n
set_param general.maxThreads 1
file mkdir $out
read_vhdl -vhdl2008 $rtl/arst.vhd
synth_design -top arst -part xc7a35tcsg324-1 -generic N=$n
create_clock -name clk -period 10 [get_ports clk]
read_xdc $rtl/clkways.xdc
set_property -dict {PACKAGE_PIN D9 IOSTANDARD LVCMOS33} [get_ports rst]
set_false_path -from [get_ports rst]
opt_design; place_design; route_design
report_timing -from [get_cells clean_reg] -no_header -file $out/recovery$n.rpt
report_timing -hold -from [get_cells clean_reg] -no_header -file $out/removal$n.rpt
report_timing_summary -no_header -max_paths 1 -file $out/summary$n.rpt
puts "ARST done"
