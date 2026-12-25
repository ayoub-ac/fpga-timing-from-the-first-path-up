# place.tcl - memory, multiplier, memory at places of our choice:
#   vivado -mode batch -source tools/place.tcl -tclargs rtl/pipe.vhd out.csv "name extra memory multiplier memory" ...   (- : the tool decides; a sixth word: no register is moved)
set jobs [lassign $argv src out]
set_param general.maxThreads 1
read_vhdl -vhdl2008 $src
set f [open $out w]; puts $f "case,extra,period,a,p,b,wns,there,back,from,to,delay,logic,regs"
foreach job $jobs {
  lassign $job name extra a p b fixed
  synth_design -top pipe -part xc7a35tcsg324-1 -mode out_of_context -generic EXTRA=$extra
  create_clock -name clk -period 2.3 [get_ports clk]
  opt_design
  # [place
  foreach {cell site} [list a_reg $a p_reg $p b_reg $b] {
    if {$site ne "-"} { set_property LOC $site [get_cells $cell] }
  }
  if {$fixed eq ""} { place_design; phys_opt_design } else { place_design -no_psip }
  route_design
  # ]place
  set t [get_timing_paths]
  set there [get_timing_paths -from a_reg]
  set back [get_timing_paths -to b_reg -from [expr {$extra ? "back_reg*" : "p_reg"}]]
  set regs [lsort -unique [get_property -quiet LOC [get_cells -quiet -hier -filter {NAME =~ there_reg* || NAME =~ back_reg*}]]]
  puts $f [join [list $name $extra 2.3 [get_property LOC [get_cells a_reg]] [get_property LOC [get_cells p_reg]] [get_property LOC [get_cells b_reg]] [get_property SLACK $t] \
    [get_property DATAPATH_NET_DELAY $there] [get_property DATAPATH_NET_DELAY $back] [get_property STARTPOINT_PIN $t] [get_property ENDPOINT_PIN $t] [get_property DATAPATH_DELAY $t] [get_property DATAPATH_LOGIC_DELAY $t] $regs] ,]
  flush $f
  close_design
}
close $f
puts "PLACE done"
