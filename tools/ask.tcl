# ask.tcl - runs the commands of a file in Vivado and writes them down with their answers:
#   vivado -mode batch -source tools/ask.tcl -tclargs questions.txt answers.txt checkpoint
lassign $argv in out dcp
set book [file dirname [file dirname [file normalize [info script]]]]
open_checkpoint $dcp
set o [open $out w]
foreach q [split [read [open $in]] "\n"] {
  if {[string trim $q] eq ""} continue
  if {[catch {uplevel #0 $q} r]} { set r "ERROR: $r" }
  puts $o "% $q"
  if {$r ne ""} { puts $o $r }
}
close $o
puts "ASK done"
