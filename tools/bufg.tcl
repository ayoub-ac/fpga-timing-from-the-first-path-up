# bufg.tcl - from how many loads on does a clock from a flip-flop get a BUFG: -tclargs rtldir out.csv loads...
set rtl [lindex $argv 0]; set f [open [lindex $argv 1] w]
set_param general.maxThreads 1
read_vhdl -vhdl2008 $rtl/clkways.vhd
puts $f "loads,synthesis,opt_design"
foreach n [lrange $argv 2 end] {
  synth_design -top clkways -part xc7a35tcsg324-1 -generic WAY=1 -generic N=$n
  create_clock -name clk -period 10 [get_ports clk]
  create_generated_clock -name half -source [get_ports clk] -divide_by 2 [get_pins half_reg/Q]
  set a [llength [get_cells -hier -filter {REF_NAME == BUFG}]]
  opt_design -quiet
  puts $f "$n,$a,[llength [get_cells -hier -filter {REF_NAME == BUFG}]]"; flush $f
  close_design
}
close $f; puts "BUFG done"
