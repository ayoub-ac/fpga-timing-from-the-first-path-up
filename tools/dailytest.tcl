# dailytest.tcl - the commands of daily.tcl at work: bash tools/viv.sh tools/dailytest.tcl      result: results/daily/
set b $::env(BOOK); set o $b/results/daily; source $b/tools/daily.tcl
proc note {file script} { global o; set f [open $o/$file.txt w]; rename puts _puts
  proc puts {args} { upvar #0 noted n; if {[llength $args] == 1} { append n "[lindex $args 0]\n" } else { _puts {*}$args } }
  set ::noted ""; set e [catch {uplevel #0 $script} r]; rename puts {}; rename _puts puts; if {$e} { append ::noted "ERROR: $r\n" }; puts -nonewline $f $::noted; close $f; puts "@@ $file\n$::noted" }
foreach v {6 7} {
  open_checkpoint $b/out/dcp/v$v.dcp
  if {$v == 7} { note slow { slow_memories }; note must { must [get_cells -quiet u_core/pcf_reg*] "register pcf" } 
    note traps {
      puts "a [llength [get_cells -hier -quiet u_core/pc_f_reg*]]"
      puts "b [llength [get_cells -quiet u_core/pc_f_reg*]]"
      puts "c [llength [get_cells -hier -quiet pc_f_reg*]]"
      puts "d [catch {llength [get_cells u_core/pc_f_reg[*]]} r] $r"
      set i 3; puts "e [catch {llength [get_cells u_core/pc_f_reg[$i]]} r] $r"
      puts "f [catch {llength [get_cells "u_core/pc_f_reg\[$i\]"]} r] $r"
      puts "g [llength [get_cells -hier -filter {NAME =~ *pc_f_reg*}]]"
      set list {}; foreach p [get_timing_paths -max_paths 2000] { lappend list $p }; puts "h [llength $list]"
      puts "i [llength [split [join [get_timing_paths -max_paths 2000] |] |]]"
    }
  }
  card $o/v$v.card
  close_design
}
note compare { compare $o/v6.card $o/v7.card }
# a hook in project mode
create_project -part xc7a35tcsg324-1 p ./p
add_files $b/rtl/monitor_ring.vhd; set_property FILE_TYPE {VHDL 2008} [get_files *.vhd]
set f [open c.xdc w]; puts $f "create_clock -name clk -period 5.0 \[get_ports clk\]\ncreate_clock -name clk_cfg -period 8.0 \[get_ports clk_cfg\]"; close $f
add_files -fileset constrs_1 c.xdc
set_property top monitor_ring [current_fileset]
set f [open $o/after_route.tcl w]
puts $f "# \[hook\nsource $b/tools/daily.tcl\ncard ../../../after_route.card\n# \]hook"
close $f
set_property STEPS.ROUTE_DESIGN.TCL.POST $o/after_route.tcl [get_runs impl_1]
launch_runs impl_1; wait_on_runs impl_1
puts "@@ card [file exists after_route.card] [file exists p/after_route.card]"
foreach c [exec find . -name after_route.card] { puts "@@ $c"; puts [exec cat $c] }
