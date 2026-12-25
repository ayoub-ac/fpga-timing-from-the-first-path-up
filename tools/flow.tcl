# flow.tcl - the complete build of the logic analyzer, with a checkpoint
# after every stage and a gate that stops it:
#   vivado -mode batch -source flow.tcl -tclargs OUT [FIRST_STAGE]
# [what
set part xc7a35ticsg324-1L
set top  la_top
set vhdl {sync_bit.vhd uart_rx.vhd uart_tx.vhd la_core.vhd la_top.vhd}
set xdc  {la_top.xdc}

set here [file dirname [file normalize [info script]]]
set out  [file normalize [lindex $argv 0]]
set from [expr {$argc > 1 ? [lindex $argv 1] : "synth"}]
file mkdir $out
# ]what

# [stage
set done ""
proc stop {why} { puts "BUILD STOPPED: $why"; exit 1 }

proc stage {name commands} {
  global out from done
  if {$from ne "" && $name ne $from} { set done $name; return }
  if {$from ne "" && $done ne ""} { open_checkpoint $out/$done.dcp }
  set from ""
  uplevel #0 $commands
  write_checkpoint -force $out/$name.dcp
  set n [get_msg_config -count -severity {CRITICAL WARNING}]
  if {$n > 0} { stop "$n critical warnings in or before $name" }
}
# ]stage

# [flow
stage synth {
  foreach f $vhdl { read_vhdl -vhdl2008 $here/rtl/$f }
  foreach f $xdc  { read_xdc $here/rtl/$f }
  synth_design -top $top -part $part
}
stage opt   { opt_design }
stage place { place_design }
stage phys  { phys_opt_design }
stage route { route_design }
# ]flow

# [gate
report_utilization    -file $out/utilization.rpt
report_timing_summary -file $out/timing_summary.rpt
report_drc            -file $out/drc.rpt
report_methodology    -file $out/methodology.rpt
set clocks [check_timing -override_defaults no_clock -return_string]
set f [open $out/timing_summary.rpt]; set timing [read $f]; close $f
if {![regexp {There are 0 register/latch pins with no clock} $clocks]} {
  stop "registers without a clock"
}
if {![string match "*All user specified timing constraints are met*" \
      $timing]} {
  stop "timing, worst slack [get_property SLACK [get_timing_paths]] ns"
}
# ]gate

# [version
cd $here
set rev [string trim [exec git rev-parse --short=8 HEAD]]
if {[exec git status --porcelain rtl] ne ""} { set rev 00000000 }
set_property BITSTREAM.CONFIG.USR_ACCESS $rev [current_design]
write_bitstream -force $out/$top.bit
set f [open $out/version.txt w]
puts $f "$top $rev, $part, Vivado [version -short]"
close $f
# ]version
puts "BUILD COMPLETE: $rev"
