# ilacpu.tcl - does the analyzer slow the design down? -tclargs rtldir out.csv kind:period ...
lassign $argv rtl out
set_param general.maxThreads 1
set f [open $out w]; puts $f "kind,period,wns,fmax,from,to,levels,wire,lut,ff,bram"
foreach c [lrange $argv 2 end] {
  lassign [split $c :] kind period
  read_vhdl -vhdl2008 [lmap x {rv_pkg rv_muldiv rv_csr rv_alu mem_sync rv_core core_top} { set _ $rtl/cpu/$x.vhd }]
  synth_design -top core_top -part xc7a35tcsg324-1
  create_clock -name clk -period $period [get_ports clk]
  set_false_path -from [all_inputs]; set_false_path -to [all_outputs]
  if {$kind ne "none"} {
    create_debug_core u_ila ila
    set_property C_DATA_DEPTH 1024 [get_debug_cores u_ila]
    set_property C_INPUT_PIPE_STAGES [string index $kind end] [get_debug_cores u_ila]
    set_property port_width 1 [get_debug_ports u_ila/clk]
    connect_debug_port u_ila/clk [get_nets -of [get_pins -of [get_cells -hier -filter {REF_NAME == BUFG}] -filter {DIRECTION == OUT}]]
    set nets {}
    foreach r {pc_f res_m} { for {set i 0} {$i < 32} {incr i} { set p [get_pins -quiet u_core/${r}_reg[$i]/Q]; if {$p ne ""} { lappend nets [get_nets -of $p] } } }
    set_property port_width [llength $nets] [get_debug_ports u_ila/probe0]
    connect_debug_port u_ila/probe0 $nets
    puts "@@ [llength $nets] probes"
  }
  opt_design; place_design; phys_opt_design; route_design
  set p [get_timing_paths -from [get_clocks clk] -to [get_clocks clk]]
  set s [get_property SLACK $p]
  puts $f "$kind,$period,$s,[format %.1f [expr {1000.0 / ($period - $s)}]],[get_property STARTPOINT_PIN $p],[get_property ENDPOINT_PIN $p],[get_property LOGIC_LEVELS $p],[get_property DATAPATH_NET_DELAY $p],[llength [get_cells -hier -filter {REF_NAME =~ LUT*}]],[llength [get_cells -hier -filter {REF_NAME =~ FD*}]],[llength [get_cells -hier -filter {REF_NAME =~ RAMB*}]]"
  flush $f
  puts "@@ $kind $period $s"
  close_design; close_project -quiet
}
close $f
puts "ILACPU done"
