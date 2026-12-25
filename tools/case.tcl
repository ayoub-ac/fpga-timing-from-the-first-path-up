# case.tcl - the processor of Chapter 19: -tclargs bookdir out.csv version:period:mode[:grade] ...
#   version: 1 to 6 (rtl/cpu/steps) or 7 (rtl/cpu)     mode: default, explore, retiming, both, advice
lassign $argv book out
set_param general.maxThreads 1
source $book/tools/why.tcl

proc sources {version} {
  global book
  set d $book/rtl/cpu
  if {$version < 7} { set pkg steps/rv_pkg_6; set core steps/rv_core_$version } else { set pkg rv_pkg; set core rv_core }
  return [lmap x [list $pkg rv_muldiv rv_csr rv_alu mem_sync $core core_top] { set _ $d/$x.vhd }]
}

proc build {version period mode grade} {
  read_vhdl -vhdl2008 [sources $version]
  set part xc7a35tcsg324-$grade
  if {$mode in {retiming both}} { set opt -retiming } else { set opt {} }
  if {$mode in {explore both}} { set dir Explore; set phys Explore } else { set dir Default; set phys Default }
  synth_design -top core_top -part $part -mode out_of_context {*}$opt
  create_clock -name clk -period $period [get_ports clk]
  opt_design -directive $dir
  place_design -directive $dir
  phys_opt_design -directive $phys
  route_design -directive $dir
}

set f [open $out w]; puts $f "version,period,mode,grade,wns,fmax,tns,fail,lut,ff,levels,logic,wire,from,to"
foreach c [lrange $argv 2 end] {
  lassign [split $c :] version period mode grade
  if {$grade eq ""} { set grade 1 }
  set name $version-$period-$mode-$grade
  build $version $period $mode $grade
  if {$mode eq "advice"} {
    report_qor_suggestions -file [file dirname $out]/$name-advice.rpt
    write_qor_suggestions -force advice.rqs
    close_project -quiet
    read_qor_suggestions advice.rqs
    build $version $period $mode $grade
    report_qor_suggestions -file [file dirname $out]/$name-applied.rpt
  }
  set g [open [file dirname $out]/$name.why w]; puts $g "cause,from,to,paths,worst,sum"
  dict for {key v} [why] { lassign $v cause worst n sum; puts $g [join [concat $cause $key $n $worst [format %.1f $sum]] ,] }
  close $g
  set p [get_timing_paths]; set s [get_property SLACK $p]; set tns 0.0
  set bad [get_timing_paths -slack_lesser_than 0 -max_paths 100000]
  foreach q $bad { set tns [expr {$tns + [get_property SLACK $q]}] }
  puts $f "$version,$period,$mode,$grade,$s,[format %.1f [expr {1000.0 / ($period - $s)}]],[format %.1f $tns],[llength $bad],[llength [get_cells -hier -filter {REF_NAME =~ LUT*}]],[llength [get_cells -hier -filter {REF_NAME =~ FD*}]],[get_property LOGIC_LEVELS $p],[get_property DATAPATH_LOGIC_DELAY $p],[get_property DATAPATH_NET_DELAY $p],[get_property STARTPOINT_PIN $p],[get_property ENDPOINT_PIN $p]"
  flush $f; puts "@@ $name $s"
  if {$period == 6.0 && $mode eq "default" && $grade == 1} { report_timing -no_header -file [file dirname $out]/$name.rpt }
  close_project -quiet
}
close $f
puts "CASE done"
