# taps.tcl - setup and hold of a source-synchronous input for each of 32 taps: -tclargs rtldir outdir
lassign $argv rtl out
set_param general.maxThreads 1
file mkdir $out
read_vhdl -vhdl2008 $rtl/ssin.vhd
synth_design -top ssin -part xc7a35tcsg324-1
# [xdc
create_clock -name dclk -period 4.000 [get_ports dclk]
set_input_delay -clock dclk -max 2.4 [get_ports d]
set_input_delay -clock dclk -min 1.6 [get_ports d]
# ]xdc
create_clock -name ref -period 5.000 [get_ports ref_200]
set_false_path -to [get_ports {q rdy}]
set io [lsort [get_package_pins -filter {BANK == 35 && IS_GENERAL_PURPOSE}]]
proc clockpin {bank} { foreach x [lsort [get_package_pins -filter "BANK == $bank && IS_GENERAL_PURPOSE"]] { if {[string match *P_*MRCC* [get_property PIN_FUNC [get_package_pins $x]]]} { return $x } } }
set used [clockpin 35]; foreach x $io { if {[string match *_L*P_T0* [get_property PIN_FUNC [get_package_pins $x]]]} { lappend used $x } }
set_property PACKAGE_PIN [lindex $used 0] [get_ports dclk]
set_property PACKAGE_PIN [lindex $used 1] [get_ports d]
set_property PACKAGE_PIN [lindex $used 2] [get_ports q]
set_property PACKAGE_PIN [lindex $used 3] [get_ports rdy]
set_property PACKAGE_PIN [clockpin 15] [get_ports ref_200]
set_property IOSTANDARD LVCMOS33 [get_ports]
opt_design; place_design; route_design
puts "@@ pins [lrange $used 0 3], register in [get_property LOC [get_cells first_reg]]"
set f [open $out/taps.csv w]; puts $f "tap,setup,hold,data_max,data_min"
for {set n 0} {$n < 32} {incr n} {
  set_property IDELAY_VALUE $n [get_cells taps]
  set a [get_timing_paths -from [get_ports d] -to [get_cells first_reg]]
  set b [get_timing_paths -hold -from [get_ports d] -to [get_cells first_reg]]
  puts $f "$n,[get_property SLACK $a],[get_property SLACK $b],[get_property DATAPATH_DELAY $a],[get_property DATAPATH_DELAY $b]"
  if {$n in {0 14}} { report_timing -from [get_ports d] -no_header -file $out/tap$n-setup.rpt; report_timing -hold -from [get_ports d] -no_header -file $out/tap$n-hold.rpt }
}
close $f
puts "TAPS done"
