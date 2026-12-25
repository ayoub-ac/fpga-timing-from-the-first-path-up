# checks.tcl - what report_drc and report_methodology find (Chapter 23): bash tools/viv.sh tools/checks.tcl      result: results/checks/
set b $::env(BOOK); set o $b/results/checks; file mkdir $o
set part xc7a35tcsg324-1
set_param general.maxThreads 1
set f [open $o/found.csv w]; puts $f "design,report,id,severity,count,text"
proc look {design} {
  report_drc -file $::o/$design-drc.rpt -name d1
  report_methodology -file $::o/$design-method.rpt -name m1
  foreach {kind list} [list drc [get_drc_violations -quiet -name d1] methodology [get_methodology_violations -quiet -name m1]] {
    array unset n; array unset s; array unset t
    foreach v $list { regsub {#\d+$} $v {} id; incr n($id); set s($id) [get_property SEVERITY $v]; set t($id) [string range [regsub -all {\s+} [get_property DESCRIPTION $v] { }] 0 160] }
    foreach id [lsort [array names n]] { puts $::f "$design,$kind,$id,$s($id),$n($id),\"$t($id)\""; puts "@@ $design $kind $id $s($id) $n($id) $t($id)" }
  }
}
read_vhdl -vhdl2008 $b/rtl/sins.vhd
synth_design -top sins -part $part
create_clock -name clk -period 5.0 [get_ports clk]
look sins-synth
opt_design; if {[catch {place_design} e]} { puts "@@ place: $e" } else { catch {route_design} e; puts "@@ route: $e"; look sins }
catch { write_bitstream -force x.bit } e; puts "@@ bit: $e"
close_project -quiet
foreach step {0 4} {
  read_vhdl -vhdl2008 $b/rtl/monitor.vhd
  synth_design -top monitor -part $part -generic STEP=$step
  create_clock -name clk -period 5.0 [get_ports clk]; create_clock -name clk_cfg -period 8.0 [get_ports clk_cfg]
  if {$step} { source $b/rtl/monitor.xdc }
  opt_design; place_design; route_design
  look monitor$step
  if {$step} {
    # [waiver
    create_waiver -type METHODOLOGY -id {TIMING-18} -user "M. Kellner" \
      -description "sel and value are only read after the event" \
      -objects [get_ports {sel[*] value[*]}]
    # ]waiver
    look monitor$step-waived
    report_waivers -file $o/waivers.rpt
    write_waivers -force -file $o/waivers.xdc
  }
  close_project -quiet
}
close $f
puts "@@ done"
