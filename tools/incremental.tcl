# incremental.tcl - one changed line in the processor of volume 3, built anew and with the old result as a reference (Chapter 12):
#   bash tools/viv.sh tools/incremental.tcl      result: results/steps/incremental.txt; the first part of out/incremental-reuse.rpt is kept as results/steps/incremental-reuse.rpt
# The period is 7.5 ns, so that the design meets its timing: Vivado refuses a reference with a slack below -1 ns.
set b $::env(BOOK); set period 7.5
set_param general.maxThreads 2
proc places {} { # all placed cells: name -> site and BEL
  set r [dict create]
  foreach c [get_cells -hier -filter {IS_PRIMITIVE && LOC != ""}] { dict set r [get_property NAME $c] "[get_property LOC $c] [get_property BEL $c]" }
  return $r
}
proc implement {{ref ""}} {
  create_clock -name clk -period $::period [get_ports clk]
  opt_design
  if {$ref ne ""} { read_checkpoint -incremental $ref }
  place_design; phys_opt_design; route_design
}
set o [open $b/results/steps/incremental.txt w]
foreach f {rv_pkg rv_muldiv rv_csr rv_alu mem_sync rv_core core_top} { read_vhdl -vhdl2008 $b/rtl/cpu/$f.vhd }
synth_design -top core_top -part xc7a35tcsg324-1 -mode out_of_context
implement
set old [places]
write_checkpoint -force ref.dcp
set line "reference WNS [get_property SLACK [get_timing_paths]] CELLS [dict size $old]"
puts $o $line; puts "@@ $line"
close_design
remove_files [get_files rv_csr.vhd]
# [change
set f [open $b/rtl/cpu/rv_csr.vhd]; set t [read $f]; close $f
set t [string map {{x"F11" | x"F12" | x"F13" | x"F14" => null;} {x"F11" | x"F12" | x"F14" => null;
      when x"F13" => old <= x"00000002";}} $t]
# ]change
set f [open rv_csr.vhd w]; puts $f $t; close $f
read_vhdl -vhdl2008 rv_csr.vhd
synth_design -top core_top -part xc7a35tcsg324-1 -mode out_of_context
write_checkpoint -force new.dcp; close_design
foreach mode {anew incremental} {
  open_checkpoint new.dcp
  if {$mode eq "incremental"} { implement ref.dcp } else { implement }
  set now [places]; set same 0; set both 0
  dict for {c where} $now { if {[dict exists $old $c]} { incr both; if {[dict get $old $c] eq $where} { incr same } } }
  set line "$mode WNS [get_property SLACK [get_timing_paths]] WHS [get_property SLACK [get_timing_paths -hold]] CELLS [dict size $now] KNOWN $both SAME $same LUT [llength [get_cells -hier -filter {REF_NAME =~ LUT*}]]"
  puts $o $line; puts "@@ $line"
  if {$mode eq "incremental"} { report_incremental_reuse -file $b/out/incremental-reuse.rpt }
  close_design
}
close $o
