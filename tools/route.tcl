# route.tcl - one flip-flop, one LUT, one flip-flop: many routes and the time of each:
#   vivado -mode batch -source tools/route.tcl -tclargs rtl/hop.vhd out.csv part experiment ...
set exps [lassign $argv src out part]
set_param general.maxThreads 1
read_vhdl -vhdl2008 $src
synth_design -top hop -part $part -mode out_of_context
set lut [get_cells -hier -filter {REF_NAME =~ LUT*}]
set f [open $out w]
puts $f "exp,period,pin,from,to,columns,rows,boxes,net,logic,route,nodes"
proc clock {ns} { create_clock -name clk -period $ns [get_ports clk]; set ::period $ns }
proc box {site} { regexp {_X(\d+)Y(\d+)$} [get_tiles -of [get_sites $site]] -> x y; return $x }
# [one
proc one {exp from to {pin ""}} {
  global lut f period
  if {[get_sites -quiet $to] eq "" || $to eq $from} return
  place_cell a_reg $from/AFF
  place_cell $lut $to/A6LUT b_reg $to/AFF
  if {$pin ne ""} { set_property LOCK_PINS I0:$pin $lut }
  route_design -quiet
  set p [get_timing_paths -from a_reg -to b_reg]
  set n [get_nets -of [get_pins a_reg/Q]]
  # ]one
  set a [get_tiles -of [get_sites $from]]; set b [get_tiles -of [get_sites $to]]
  puts $f [join [list $exp $period [expr {$pin eq "" ? "any" : $pin}] $from $to \
    [expr {[get_property COLUMN $b] - [get_property COLUMN $a]}] [expr {[get_property ROW $a] - [get_property ROW $b]}] [expr {[box $to] - [box $from]}] \
    [get_property DATAPATH_NET_DELAY $p] [get_property DATAPATH_LOGIC_DELAY $p] [get_property ROUTE $n] [get_nodes -of $n]] ,]
  flush $f
  route_design -unroute -quiet
  unplace_cell [get_cells a_reg] [get_cells b_reg] $lut
  if {$pin ne ""} { reset_property LOCK_PINS $lut }
}
proc sweep {exp list} { foreach {from to} $list { if {[catch {one $exp $from $to} e]} { puts "FAIL $from $to $e" } } }
foreach e $exps {
  set l {}
  switch $e {
    pins {
      clock 0.5
      foreach to {SLICE_X4Y85 SLICE_X5Y85 SLICE_X4Y89 SLICE_X4Y93 SLICE_X8Y85} { foreach p {A1 A2 A3 A4 A5 A6} { if {[catch {one pins [expr {$to eq "SLICE_X4Y85" ? "SLICE_X5Y85" : "SLICE_X4Y85"}] $to $p} m]} { puts "FAIL $to $p $m" } } }
    }
    up { for {set y 1} {$y < 150} {incr y} { lappend l SLICE_X4Y0 SLICE_X4Y$y }; clock 0.5; sweep up $l }
    upslow { for {set y 1} {$y < 65} {incr y} { lappend l SLICE_X4Y0 SLICE_X4Y$y }; clock 10; sweep up $l }
    right { for {set x 1} {$x < 66} {incr x} { lappend l SLICE_X0Y85 SLICE_X${x}Y85 }; clock 0.5; sweep right $l }
    right2 { for {set x 1} {$x < 66} {incr x} { lappend l SLICE_X0Y110 SLICE_X${x}Y110 }; clock 0.5; sweep right2 $l }
    border { for {set y 80} {$y < 112} {incr y} { lappend l SLICE_X4Y$y SLICE_X4Y[expr {$y + 10}] }; clock 0.5; sweep border $l }
    au_pins { clock 0.5; foreach p {A1 A2 A3 A4 A5 A6} { if {[catch {one au_pins SLICE_X10Y85 SLICE_X10Y89 $p} m]} { puts "FAIL $p $m" } } }
    au_up { for {set y 1} {$y < 120} {incr y} { lappend l SLICE_X10Y0 SLICE_X10Y$y }; clock 0.5; sweep au_up $l }
    au_right { for {set x 1} {$x < 54} {incr x} { lappend l SLICE_X0Y90 SLICE_X${x}Y90 }; clock 0.5; sweep au_right $l }
    slow { clock 10; sweep slow {SLICE_X4Y85 SLICE_X4Y89 SLICE_X4Y85 SLICE_X4Y93}; clock 0.5; sweep slow {SLICE_X4Y85 SLICE_X4Y89 SLICE_X4Y85 SLICE_X4Y93} }
  }
}
close $f
puts "ROUTE done"
