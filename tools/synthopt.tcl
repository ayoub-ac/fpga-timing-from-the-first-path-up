# synthopt.tcl - the processor of volume 3 with different options of the synthesis, without placement (Chapter 10):
#   bash tools/viv.sh tools/synthopt.tcl      result: results/synthopt.txt
set b $::env(BOOK); set o [open $b/results/synthopt.txt w]
set_param general.maxThreads 2
proc n {p} { return [llength [get_cells -quiet -hier -filter "REF_NAME =~ $p"]] }
foreach {name opts} {
  rebuilt {} none {-flatten_hierarchy none} full {-flatten_hierarchy full}
  area {-directive AreaOptimized_high} perf {-directive PerformanceOptimized} carry {-directive FewerCarryChains}
} {
  create_project -in_memory -part xc7a35tcsg324-1
  foreach f {rv_pkg rv_muldiv rv_csr rv_alu mem_sync rv_core core_top} { read_vhdl -vhdl2008 $b/rtl/cpu/$f.vhd }
  set f [open c.xdc w]; puts $f "create_clock -name clk -period 6.0 \[get_ports clk\]"; close $f
  read_xdc c.xdc
  synth_design -top core_top -part xc7a35tcsg324-1 -mode out_of_context {*}$opts
  set u [report_utilization -return_string]
  regexp {Slice LUTs\*?\s*\|\s*(\d+)} $u - luts
  set p [get_timing_paths]
  set r "$name LUTS $luts LUT [n LUT*] FF [n FD*] CARRY4 [n CARRY4] MUXF [n MUXF*] HIER [llength [get_cells -hier -filter {!IS_PRIMITIVE}]] WNS [get_property SLACK $p] LEVELS [get_property LOGIC_LEVELS $p]"
  puts $o $r; puts "@@ $r"; close_project
}
close $o
