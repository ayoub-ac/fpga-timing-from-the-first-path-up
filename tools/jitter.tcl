# jitter.tcl - the uncertainty behind different clock circuits: -tclargs rtldir out.csv case ...
# case: name:kind:M:D:O1:O2
lassign $argv rtl out
set_param general.maxThreads 1
read_vhdl -vhdl2008 $rtl/clkgen.vhd
set f [open $out w]
puts $f "name,kind,m,d,o1,o2,path,setup,hold,tsj,tij,dj,pe,period"
foreach c [lrange $argv 2 end] {
  lassign [split $c :] name kind m d o1 o2
  synth_design -top clkgen -part xc7a35tcsg324-1 -generic KIND=$kind -generic M=$m -generic D=$d -generic O1=$o1 -generic O2=$o2
  create_clock -name clk -period 10 [get_ports clk]
  foreach {path from to} {same a_reg b_reg cross b_reg q_reg} {
    set v {}
    foreach t {max min} { 
      set r [report_timing -delay_type $t -from [get_cells $from] -to [get_cells $to] -return_string]
      if {[regexp {Clock Uncertainty:\s+([\d.]+)ns} $r -> u]} { lappend v $u } else { lappend v 0 }
      if {$t eq "max"} {
        if {[regexp {Clock Uncertainty:[^\n]*} $r -> ]} { regexp {Clock Uncertainty:[^\n]*} $r w; puts "@@ $name $path $w" }
        set j {}
        foreach k {TSJ TIJ DJ PE} { if {[regexp "\\($k\\):\\s+(\[\\d.\]+)ns" $r -> x]} { lappend j $x } else { lappend j "" } }
        regexp {Requirement:\s+([\d.]+)ns} $r -> req
      }
    }
    puts $f "$name,$kind,$m,$d,$o1,$o2,$path,[join $v ,],[join $j ,],$req"
  }
  flush $f
  close_design
}
close $f
puts "JITTER done"
