# wires.tcl - all wires that begin in some switch boxes, with the places where they can be left again:
#   vivado -mode batch -source tools/wires.tcl -tclargs part out.csv tile ...
set list [lassign $argv part out]
create_project -in_memory -part $part
link_design -name empty
set f [open $out w]
puts $f "tile,node,code,in,out,ends"
foreach name $list {
  # [wires
  set t [get_tiles $name]
  puts "$t: [llength [get_pips -of $t]] pips"
  foreach n [get_nodes -of $t] {
    set in   [get_pips -quiet -uphill -of $n]
    set out  [get_pips -quiet -downhill -of $n]
    set here [filter -quiet $in "TILE == $t"]
    if {$here eq ""} continue
    set ends [lsort -unique [get_property -quiet TILE $out]]
    set code [get_property COST_CODE_NAME $n]
    puts $f "$t,$n,$code,[llength $here],[llength $out],$ends"
  }
  # ]wires
}
close $f
puts "WIRES done"
