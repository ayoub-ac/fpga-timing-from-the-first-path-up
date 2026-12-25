# steps.tcl - one design through the implementation, with numbers after every step (Chapter 12):
#   bash tools/viv.sh tools/steps.tcl NAME la|core PERIOD "OPT PLACE PHYS ROUTE" [keep]
# The four words are directives; "-" leaves a step out. Result: results/steps/NAME.txt; with a fifth word the routed checkpoint is kept in out/dcp
lassign $argv name design period directives keep
set book $::env(BOOK)
set_param general.maxThreads 2
if {$design eq "la"} {
  foreach f {sync_bit uart_rx uart_tx la_core la_top} { read_vhdl -vhdl2008 $book/rtl/volume1/$f.vhd }
  synth_design -top la_top -part xc7a35ticsg324-1L
  read_xdc $book/rtl/volume1/la_top.xdc
  if {$period != 10} { create_clock -name clk -period $period [get_ports clk] }
} else {
  foreach f {rv_pkg rv_muldiv rv_csr rv_alu mem_sync rv_core core_top} { read_vhdl -vhdl2008 $book/rtl/cpu/$f.vhd }
  synth_design -top core_top -part xc7a35tcsg324-1 -mode out_of_context
  create_clock -name clk -period $period [get_ports clk]
}
set out [open $book/results/steps/$name.txt w]
proc n {p} { return [llength [get_cells -quiet -hier -filter "REF_NAME =~ $p"]] }
proc note {step} {
  set s [get_timing_paths]; set h [get_timing_paths -hold]
  set all [get_timing_paths -max_paths 100000 -slack_lesser_than 0]
  set tns 0.0; foreach x [expr {[llength $all] ? [get_property SLACK $all] : {}}] { set tns [expr {$tns + $x}] }
  set line "$step LUT [n LUT*] FF [n FD*] CARRY4 [n CARRY4] MUXF [n MUXF*] BUFG [n BUFG*] CELLS [llength [get_cells -hier -filter IS_PRIMITIVE]] SETS [regexp -all -line {^\| +clk} [report_control_sets -verbose -return_string]] WNS [get_property SLACK $s] FAIL [llength $all] TNS [format %.3f $tns] WHS [get_property SLACK $h] LEVELS [get_property LOGIC_LEVELS $s] LOGIC [get_property DATAPATH_LOGIC_DELAY $s] NET [get_property DATAPATH_NET_DELAY $s] FROM [get_property STARTPOINT_PIN $s] TO [get_property ENDPOINT_PIN $s]"
  puts $::out $line; puts "@@ $::name $line"
}
note synth
foreach step {opt place phys route} directive $directives {
  if {$directive eq "-"} continue
  switch $step { opt {opt_design -directive $directive} place {place_design -directive $directive}
    phys {phys_opt_design -directive $directive} route {route_design -directive $directive} }
  note $step
}
close $out
report_route_status -file $book/results/steps/$name-route.rpt
if {$keep ne ""} { file mkdir $book/out/dcp; write_checkpoint -force $book/out/dcp/$name.dcp }
