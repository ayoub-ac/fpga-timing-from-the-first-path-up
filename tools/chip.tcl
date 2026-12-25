# chip.tcl - writes what a device consists of: vivado -mode batch -source tools/chip.tcl -tclargs part outdir [checkpoint]
lassign $argv part out dcp
file mkdir $out
if {$dcp ne ""} { open_checkpoint $dcp } else { create_project -in_memory -part $part; link_design -name empty }
# [tiles
set f [open $out/tiles.csv w]
puts $f "name,type,col,row,region,sites"
foreach t [get_tiles] {
  set region [get_clock_regions -quiet -of $t]
  set n [llength [get_sites -quiet -of $t]]
  set x [get_property COLUMN $t]
  set y [get_property ROW $t]
  puts $f "$t,[get_property TYPE $t],$x,$y,$region,$n"
}
close $f
# ]tiles
set f [open $out/sites.csv w]; puts $f "name,type,tile,region,bonded,used"
foreach s [get_sites] {
  puts $f "$s,[get_property SITE_TYPE $s],[get_tiles -of $s],[get_property CLOCK_REGION $s],[get_property IS_BONDED $s],[get_property IS_USED $s]"
}
close $f
set f [open $out/bels.csv w]; puts $f "site,bel,type"
foreach k {SLICEL SLICEM RAMB36E1 DSP48E1 RAMBFIFO36E1 IOB33 RAMB36 RAMBFIFO36 DSP48E2 HPIOB_M HDIOB_M} {
  set s [lindex [get_sites -quiet -filter "SITE_TYPE == $k"] 0]
  if {$s ne ""} { foreach b [get_bels -quiet -of $s] { puts $f "$k,$b,[get_property TYPE $b]" } }
}
close $f
set f [open $out/pins.csv w]; puts $f "pin,bank,func,site"
foreach p [get_package_pins] { puts $f "$p,[get_property BANK $p],[get_property PIN_FUNC $p],[get_sites -quiet -of $p]" }
close $f
if {$dcp ne ""} {
  set f [open $out/cells.csv w]; puts $f "cell,ref,site,bel"
  foreach c [get_cells -hier -filter {IS_PRIMITIVE && LOC != ""}] { puts $f "[string map {, _} $c],[get_property REF_NAME $c],[get_property LOC $c],[get_property BEL $c]" }
  close $f
}
puts "CHIP done"
