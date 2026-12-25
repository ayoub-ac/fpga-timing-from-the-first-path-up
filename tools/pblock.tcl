# pblock.tcl - the processor inside of rectangles: -tclargs bookdir out.csv case:period ...
lassign $argv book out
set_param general.maxThreads 1
proc box {name cells ranges} {
  # [box
  create_pblock $name
  add_cells_to_pblock [get_pblocks $name] $cells
  resize_pblock [get_pblocks $name] -add $ranges
  set_property IS_SOFT 0 [get_pblocks $name]
  # ]box
}
set RAM RAMB36_X0Y0:RAMB36_X0Y9
set f [open $out w]; puts $f "case,period,wns,fmax,lut,slices,avail,box,wire,from,to"
foreach c [lrange $argv 2 end] {
  lassign [split $c :] case period
  read_vhdl -vhdl2008 [lmap x {rv_pkg rv_muldiv rv_csr rv_alu mem_sync rv_core core_top} { set _ $book/rtl/cpu/$x.vhd }]
  synth_design -top core_top -part xc7a35tcsg324-1 -mode out_of_context
  create_clock -name clk -period $period [get_ports clk]
  set all [get_cells {u_core u_mem}]
  switch $case {
    region { box p1 $all CLOCKREGION_X0Y0 }
    loose  { box p1 $all "SLICE_X0Y0:SLICE_X13Y49 $RAM" }
    close  { box p1 $all "SLICE_X0Y0:SLICE_X11Y49 $RAM" }
    tight  { box p1 $all "SLICE_X2Y0:SLICE_X11Y49 $RAM" }
    full   { box p1 $all "SLICE_X2Y0:SLICE_X11Y44 $RAM" }
    torn   { box p1 [get_cells u_mem] CLOCKREGION_X0Y2; box p2 [get_cells u_core] CLOCKREGION_X1Y0 }
  }
  if {[catch { opt_design; place_design; phys_opt_design; route_design } msg]} { puts "@@ $case $period failed: [string range $msg 0 150]"; puts $f "$case,$period,,,,,,,,,"; flush $f; close_project -quiet; continue }
  set p [get_timing_paths]; set s [get_property SLACK $p]
  set used [llength [lsort -unique [get_sites -quiet -of_objects [get_cells -hier -filter {IS_PRIMITIVE && LOC =~ SLICE*}]]]]
  set avail 8150; set b [get_pblocks -quiet p2]; if {$b eq ""} { set b [get_pblocks -quiet p1] }
  if {$b ne ""} { set avail [llength [get_sites -quiet -of_objects $b -filter {SITE_TYPE =~ SLICE*}]] }
  puts $f "$case,$period,$s,[format %.1f [expr {1000.0 / ($period - $s)}]],[llength [get_cells -hier -filter {REF_NAME =~ LUT*}]],$used,$avail,$b,[get_property DATAPATH_NET_DELAY $p],[get_property STARTPOINT_PIN $p],[get_property ENDPOINT_PIN $p]"
  flush $f; puts "@@ $case $period $s"
  if {$b ne ""} { report_utilization -pblocks $b -file [file rootname $out]-$case.rpt }
  if {$period == 6.0} {
    set g [open [file rootname $out]-$case.sites w]
    foreach s [lsort -unique [get_sites -quiet -of_objects [get_cells -hier -filter {IS_PRIMITIVE && (LOC =~ SLICE* || LOC =~ RAMB*)}]]] { set t [get_tiles -of_objects $s]; puts $g "$s [get_property GRID_POINT_X $t] [get_property GRID_POINT_Y $t]" }
    close $g
  }
  close_project -quiet
}
close $f
puts "PBLOCK done"
