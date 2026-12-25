# checkpoints.tcl version ... - builds the versions 1 to 7 of the processor at 6.0 ns and keeps the checkpoints for whatif.tcl
set b $::env(BOOK); set_param general.maxThreads 1
source $b/tools/why.tcl
foreach v $argv {
  set d $b/rtl/cpu
  if {$v < 7} { set pkg steps/rv_pkg_6; set core steps/rv_core_$v } else { set pkg rv_pkg; set core rv_core }
  read_vhdl -vhdl2008 [lmap x [list $pkg rv_muldiv rv_csr rv_alu mem_sync $core core_top] { set _ $d/$x.vhd }]
  synth_design -top core_top -part xc7a35tcsg324-1 -mode out_of_context
  create_clock -name clk -period 6.0 [get_ports clk]
  opt_design -directive Default; place_design -directive Default; phys_opt_design -directive Default; route_design -directive Default
  puts "@@ version $v [get_property SLACK [get_timing_paths]]"
  common 16
  write_checkpoint -force $b/out/dcp/v$v.dcp
  close_project -quiet
}
