# daily.tcl - small commands for every day (Chapter 24): source tools/daily.tcl

# [must
proc must {objects what} {
  if {[llength $objects] == 0} { error "no $what found" }
  return $objects
}
# ]must

# [slow
# block RAMs without an output register, and the worst path from there
proc slow_memories {} {
  set slow {REF_NAME =~ RAMB* && DOA_REG == 0 && DOB_REG == 0}
  foreach m [get_cells -hier -filter $slow] {
    set p [get_timing_paths -quiet -from $m]
    if {$p eq ""} { continue }
    set to [get_property ENDPOINT_PIN $p]
    puts [format "%7.3f  %s  ->  %s" [get_property SLACK $p] $m $to]
  }
}
# ]slow

# [card
proc count {kind} {
  return [llength [get_cells -quiet -hier -filter "REF_NAME =~ $kind"]]
}

proc card {file} {
  set f [open $file w]
  puts $f "setup_slack [get_property SLACK [get_timing_paths]]"
  puts $f "hold_slack  [get_property SLACK [get_timing_paths -hold]]"
  foreach {name kind} {
    luts LUT*  flipflops FD*  carry CARRY*  bram RAMB*  dsp DSP*
  } { puts $f "$name [count $kind]" }
  foreach s {{CRITICAL WARNING} WARNING} {
    puts $f "[string map {{ } _} $s] [get_msg_config -count -severity $s]"
  }
  close $f
}
# ]card

# [compare
proc compare {old new} {
  foreach {file var} [list $old a $new b] {
    set f [open $file]; array set $var [read $f]; close $f
  }
  foreach key [lsort [array names b]] {
    if {![info exists a($key)]} { set a($key) 0 }
    if {$a($key) == $b($key)} { continue }
    set d [expr {$b($key) - $a($key)}]
    puts [format "%-18s %8s %8s %+9.4g" $key $a($key) $b($key) $d]
  }
}
# ]compare
