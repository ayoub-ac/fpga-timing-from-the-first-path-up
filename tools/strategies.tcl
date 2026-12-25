# strategies.tcl - which directives are behind the names of the strategies (Chapter 12):
#   bash tools/viv.sh tools/strategies.tcl      result: results/strategies.txt
set b $::env(BOOK)
create_project s s -part xc7a35tcsg324-1
set o [open $b/results/strategies.txt w]
foreach s [list_property_value STRATEGY [get_runs impl_1]] {
  if {[catch {set_property STRATEGY $s [get_runs impl_1]}]} continue
  set line [string map {{ } _} $s]
  foreach {k step} {OPT OPT_DESIGN PLACE PLACE_DESIGN PHYS PHYS_OPT_DESIGN ROUTE ROUTE_DESIGN POST POST_ROUTE_PHYS_OPT_DESIGN} {
    set d [get_property STEPS.$step.ARGS.DIRECTIVE [get_runs impl_1]]
    if {$step ni {PLACE_DESIGN ROUTE_DESIGN} && ![get_property STEPS.$step.IS_ENABLED [get_runs impl_1]]} { set d - }
    append line " $k $d"
  }
  puts $o $line; puts "@@ $line"
}
close $o
