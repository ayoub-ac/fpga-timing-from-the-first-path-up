# rtlcheck.tcl - questions for an elaborated design: source it, then call rtl_check
# [check
proc rtl_check {} {
  foreach {kind pattern} {
    "register bits"  RTL_REG*
    "memories"       RTL_RAM*
    "latches"        RTL_LATCH*
    "async resets"   RTL_REG_ASYNC*
    "multipliers"    RTL_MULT*
    "dividers"       RTL_DIV*
  } {
    set c [get_cells -quiet -hier -filter "REF_NAME =~ $pattern"]
    puts [format "%-14s %5d  %s" $kind [llength $c] [lrange $c 0 1]]
  }
}
# ]check
