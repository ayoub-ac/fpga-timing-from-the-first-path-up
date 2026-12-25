# why.tcl - groups the paths that miss their timing by the reason: source tools/why.tcl; why
# [cause
proc cause {path} {
  set need [get_property REQUIREMENT $path]
  set clock [get_property PERIOD [get_property ENDPOINT_CLOCK $path]]
  if {$need < $clock} { return "clocks" }

  set levels [get_property LOGIC_LEVELS $path]
  set kinds  [get_property REF_NAME [get_cells -of_objects $path]]
  if {$levels <= 2 && [regexp {RAMB|DSP} $kinds]} { return "block" }
  if {$levels > $need / 0.7} { return "depth" }

  foreach net [get_nets -of_objects $path] {
    if {[get_property FLAT_PIN_COUNT $net] > 200} { return "fan-out" }
  }
  return "wire"
}
# ]cause
# [why
proc short {pin} { return [regsub -all {\[\d+\]|_reg|_(rep|psdsp|replica)\w*|/[^/]*$} $pin ""] }

proc why {{limit 0.0}} {
  set groups [dict create]
  foreach p [get_timing_paths -setup -slack_lesser_than $limit -max_paths 100000] {
    set key "[short [get_property STARTPOINT_PIN $p]] [short [get_property ENDPOINT_PIN $p]]"
    if {![dict exists $groups $key]} { dict set groups $key "[cause $p] [get_property SLACK $p] 0 0.0" }
    lassign [dict get $groups $key] cause worst n sum
    dict set groups $key [list $cause $worst [incr n] [expr {$sum + [get_property SLACK $p]}]]
  }
  puts [format "%-8s %6s %8s %9s  %s" cause paths worst sum "from -> to"]
  dict for {key g} $groups {
    lassign $g cause worst n sum
    puts [format "%-8s %6d %8.2f %9.1f  %s" $cause $n $worst $sum [join $key " -> "]]
  }
  return $groups
}
# ]why
# [common
proc common {{number 12} {limit 0.0}} {
  set paths [get_timing_paths -setup -max_paths 100000 \
               -slack_lesser_than $limit]
  foreach p $paths {
    foreach c [get_cells -of_objects $p] { dict incr count $c }
  }
  puts "[llength $paths] failing paths"
  set sorted [lsort -stride 2 -index 1 -integer -decreasing $count]
  foreach {c n} [lrange $sorted 0 [expr {2 * $number - 1}]] {
    set kind [get_property REF_NAME [get_cells $c]]
    puts [format "%5d  %-7s %s" $n $kind $c]
  }
}
# ]common
