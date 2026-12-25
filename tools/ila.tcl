# ila.tcl - what a logic analyzer inside the chip costs: -tclargs rtldir out.csv width:depth:options ...
lassign $argv rtl out
set_param general.maxThreads 1
set f [open $out w]; puts $f "width,depth,options,lut,ff,bram,hub_lut,hub_ff"
foreach c [lrange $argv 2 end] {
  lassign [split $c :] width depth options
  read_vhdl -vhdl2008 $rtl/probed.vhd
  synth_design -top probed -part xc7a35tcsg324-1 -generic N=128
  create_clock -name clk -period 10 [get_ports clk]
  set nets {}; for {set i 0} {$i < $width} {incr i} { lappend nets [get_nets r[$i]] }
  # [insert
  create_debug_core u_ila ila
  set_property C_DATA_DEPTH $depth [get_debug_cores u_ila]
  set_property port_width 1 [get_debug_ports u_ila/clk]
  connect_debug_port u_ila/clk [get_nets clk_IBUF_BUFG]
  set_property port_width $width [get_debug_ports u_ila/probe0]
  connect_debug_port u_ila/probe0 $nets
  # ]insert
  if {$options eq "capture"} { set_property C_EN_STRG_QUAL true [get_debug_cores u_ila]; set_property ALL_PROBE_SAME_MU_CNT 2 [get_debug_cores u_ila] }
  if {$options eq "advanced"} { set_property C_ADV_TRIGGER true [get_debug_cores u_ila] }
  if {$options eq "pipe2"} { set_property C_INPUT_PIPE_STAGES 2 [get_debug_cores u_ila] }
  opt_design
  proc use {cell} {
    set c [get_cells -hier -filter "NAME =~ $cell/* && IS_PRIMITIVE"]
    set n {}
    lappend n [llength [filter $c {REF_NAME =~ LUT* || REF_NAME =~ SRL* || REF_NAME =~ RAM*D* || REF_NAME =~ RAM*S* && REF_NAME !~ RAMB*}]]
    lappend n [llength [filter $c {REF_NAME =~ FD*}]]
    lappend n [expr {[llength [filter $c {REF_NAME =~ RAMB36*}]] + 0.5 * [llength [filter $c {REF_NAME =~ RAMB18*}]]}]
    return $n
  }
  lassign [use u_ila] l r b; lassign [use dbg_hub] hl hr hb
  puts $f "$width,$depth,$options,$l,$r,$b,$hl,$hr"; flush $f
  report_utilization -hierarchical -file [file rootname $out]-$width-$depth-$options.rpt
  close_design; close_project -quiet
}
close $f
puts "ILA done"
