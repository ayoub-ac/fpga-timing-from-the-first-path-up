# power.tcl - called by power.sh: build (netlist) or estimate (reports)
set b $::env(BOOK); set o $b/results/power; set step [lindex $argv 1]
set_param general.maxThreads 1
if {[lindex $argv 0] eq "build"} {
  read_vhdl -vhdl2008 [list $b/rtl/monitor.vhd $b/rtl/monitor_ring.vhd]
  if {$step == 5} { synth_design -top monitor_ring -part xc7a35tcsg324-1 -mode out_of_context } else { synth_design -top monitor -part xc7a35tcsg324-1 -mode out_of_context -generic STEP=4 }
  create_clock -name clk -period 5.0 [get_ports clk]; create_clock -name clk_cfg -period 8.0 [get_ports clk_cfg]; source $b/rtl/monitor.xdc
  opt_design; place_design; phys_opt_design; route_design
  write_checkpoint -force m.dcp
  write_vhdl -mode funcsim -rename_top monitor -force net.vhd
  exit
}
set f [open $o/power$step.csv w]; puts $f "case,total,dynamic,static,clocks,logic,signals,bram,dsp,junction,matched"
proc one {name} {
  report_power -file $::o/$::step-$name.rpt
  set t [read [set g [open $::o/$::step-$name.rpt]]]; close $g
  set v {}
  foreach k {{Total On-Chip Power \(W\)} {Dynamic \(W\)} {Device Static \(W\)} Clocks {Slice Logic} Signals {Block RAM} DSPs {Junction Temperature \(C\)} {Design Nets Matched}} {
    set x ""; regexp "\\| $k\\s*\\|\\s*(\[^|\]*?)\\s*\\|" $t -> x; lappend v [string map {, ;} $x]
  }
  puts $::f "$name,[join $v ,]"; flush $::f; puts "@@ $name $v"
}
open_checkpoint m.dcp
one default
foreach size {0 1000 60000} { reset_switching_activity -all; read_saif -strip_path monitor_net_tb/dut $size.saif; one real$size }
report_utilization -file $o/$step-use.rpt
if {$step == 5} { close $f; puts "@@ WNS [get_property SLACK [get_timing_paths]]"; exit }
# frequency, with the default activity
reset_switching_activity -all
foreach p {10.0 20.0 40.0} { create_clock -name clk -period $p [get_ports clk]; one period$p }
create_clock -name clk -period 5.0 [get_ports clk]
# temperature
foreach t {0 25 50 70 85} { set_operating_conditions -ambient_temp $t; one ambient$t }
set_operating_conditions -ambient_temp 25 -process maximum; one maximum25
set_operating_conditions -ambient_temp 85 -process maximum; one maximum85
close $f
