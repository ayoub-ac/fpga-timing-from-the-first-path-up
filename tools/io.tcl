# io.tcl - one output in several settings: vivado -mode batch -source tools/io.tcl -tclargs rtl/clkout.vhd results/io.csv
lassign $argv src out
set_param general.maxThreads 1
read_vhdl -vhdl2008 $src
synth_design -top clkout -part xc7a35tcsg324-1
create_clock -name clk -period 10 [get_ports clk]
set_property -dict {PACKAGE_PIN E3 IOSTANDARD LVCMOS33} [get_ports clk]
set_property -dict {PACKAGE_PIN A8 IOSTANDARD LVCMOS33} [get_ports d]
set_property -dict {PACKAGE_PIN H5 IOSTANDARD LVCMOS33} [get_ports q]
set_property -dict {PACKAGE_PIN J5 IOSTANDARD LVCMOS33} [get_ports clk_out]
set_output_delay -clock clk 0 [get_ports {q clk_out}]
set_input_delay -clock clk 0 [get_ports d]
opt_design
set f [open $out w]; puts $f "iob,slew,drive,site,logic,net,delay,clockout"
foreach {iob slew drive} {FALSE SLOW 12  TRUE SLOW 12  TRUE SLOW 4  TRUE FAST 12  TRUE FAST 16} {
  place_design -unplace -quiet
  set_property IOB $iob [get_cells q_reg]
  set_property SLEW $slew [get_ports {q clk_out}]; set_property DRIVE $drive [get_ports {q clk_out}]
  place_design -quiet; route_design -quiet
  set p [get_timing_paths -from [get_cells q_reg] -to [get_ports q]]
  set c [get_timing_paths -to [get_ports clk_out]]
  puts $f "$iob,$slew,$drive,[get_property LOC [get_cells q_reg]],[get_property DATAPATH_LOGIC_DELAY $p],[get_property DATAPATH_NET_DELAY $p],[get_property DATAPATH_DELAY $p],[get_property DATAPATH_DELAY $c]"
}
close $f
report_timing -from [get_cells q_reg] -to [get_ports q] -file [file rootname $out].rpt
puts "IO done"
