# generics.tcl - which form a value needs on the command line, and what happens with wrong ones (Chapter 9):
#   bash tests/generics.sh      from the folder of the volume; result: results/generics.txt
create_project -in_memory -part xc7a35tcsg324-1
puts "@@ -generic N=8"
read_vhdl -vhdl2008 $::env(BOOK)/rtl/gens.vhd
synth_design -top gens -part xc7a35tcsg324-1 -rtl -generic N=8
puts "@@ registers [llength [get_cells -quiet -hier -filter {REF_NAME =~ RTL_REG*}]]"
close_project
create_project -in_memory -part xc7a35tcsg324-1
puts "@@ -generic N=0"
read_vhdl -vhdl2008 $::env(BOOK)/rtl/gens.vhd
synth_design -top gens -part xc7a35tcsg324-1 -rtl -generic N=0
puts "@@ registers [llength [get_cells -quiet -hier -filter {REF_NAME =~ RTL_REG*}]]"
close_project
create_project -in_memory -part xc7a35tcsg324-1
puts "@@ -generic FAST=true"
read_vhdl -vhdl2008 $::env(BOOK)/rtl/gens.vhd
synth_design -top gens -part xc7a35tcsg324-1 -rtl -generic FAST=true
puts "@@ registers [llength [get_cells -quiet -hier -filter {REF_NAME =~ RTL_REG*}]]"
close_project
create_project -in_memory -part xc7a35tcsg324-1
puts "@@ -generic FAST=1'b1"
read_vhdl -vhdl2008 $::env(BOOK)/rtl/gens.vhd
synth_design -top gens -part xc7a35tcsg324-1 -rtl -generic FAST=1'b1
puts "@@ registers [llength [get_cells -quiet -hier -filter {REF_NAME =~ RTL_REG*}]]"
close_project
create_project -in_memory -part xc7a35tcsg324-1
puts "@@ -generic KIND=wide"
read_vhdl -vhdl2008 $::env(BOOK)/rtl/gens.vhd
synth_design -top gens -part xc7a35tcsg324-1 -rtl -generic KIND=wide
puts "@@ registers [llength [get_cells -quiet -hier -filter {REF_NAME =~ RTL_REG*}]]"
close_project
create_project -in_memory -part xc7a35tcsg324-1
puts "@@ -generic MASK=4'b1010"
read_vhdl -vhdl2008 $::env(BOOK)/rtl/gens.vhd
synth_design -top gens -part xc7a35tcsg324-1 -rtl -generic MASK=4'b1010
puts "@@ registers [llength [get_cells -quiet -hier -filter {REF_NAME =~ RTL_REG*}]]"
close_project
create_project -in_memory -part xc7a35tcsg324-1
puts "@@ -generic MASK=1010"
read_vhdl -vhdl2008 $::env(BOOK)/rtl/gens.vhd
synth_design -top gens -part xc7a35tcsg324-1 -rtl -generic MASK=1010
puts "@@ registers [llength [get_cells -quiet -hier -filter {REF_NAME =~ RTL_REG*}]]"
close_project
create_project -in_memory -part xc7a35tcsg324-1
puts "@@ -generic ONE=1'b1"
read_vhdl -vhdl2008 $::env(BOOK)/rtl/gens.vhd
synth_design -top gens -part xc7a35tcsg324-1 -rtl -generic ONE=1'b1
puts "@@ registers [llength [get_cells -quiet -hier -filter {REF_NAME =~ RTL_REG*}]]"
close_project
create_project -in_memory -part xc7a35tcsg324-1
puts "@@ -generic ONE='1'"
read_vhdl -vhdl2008 $::env(BOOK)/rtl/gens.vhd
synth_design -top gens -part xc7a35tcsg324-1 -rtl -generic ONE='1'
puts "@@ registers [llength [get_cells -quiet -hier -filter {REF_NAME =~ RTL_REG*}]]"
close_project
create_project -in_memory -part xc7a35tcsg324-1
puts "@@ -generic GAIN=1.5"
read_vhdl -vhdl2008 $::env(BOOK)/rtl/gens.vhd
synth_design -top gens -part xc7a35tcsg324-1 -rtl -generic GAIN=1.5
puts "@@ registers [llength [get_cells -quiet -hier -filter {REF_NAME =~ RTL_REG*}]]"
close_project
create_project -in_memory -part xc7a35tcsg324-1
puts "@@ -generic WIDTH=8"
read_vhdl -vhdl2008 $::env(BOOK)/rtl/gens.vhd
synth_design -top gens -part xc7a35tcsg324-1 -rtl -generic WIDTH=8
puts "@@ registers [llength [get_cells -quiet -hier -filter {REF_NAME =~ RTL_REG*}]]"
close_project
create_project -in_memory -part xc7a35tcsg324-1
puts "@@ -generic N=32"
read_vhdl -vhdl2008 $::env(BOOK)/rtl/gens.vhd
synth_design -top gens -part xc7a35tcsg324-1 -rtl -generic N=32
puts "@@ registers [llength [get_cells -quiet -hier -filter {REF_NAME =~ RTL_REG*}]]"
close_project
create_project -in_memory -part xc7a35tcsg324-1
puts "@@ -generic N=32 -assert"
read_vhdl -vhdl2008 $::env(BOOK)/rtl/gens.vhd
synth_design -top gens -part xc7a35tcsg324-1 -rtl -generic N=32 -assert
puts "@@ registers [llength [get_cells -quiet -hier -filter {REF_NAME =~ RTL_REG*}]]"
close_project
create_project -in_memory -part xc7a35tcsg324-1
puts "@@ -generic N=8 -assert"
read_vhdl -vhdl2008 $::env(BOOK)/rtl/gens.vhd
synth_design -top gens -part xc7a35tcsg324-1 -rtl -generic N=8 -assert
puts "@@ registers [llength [get_cells -quiet -hier -filter {REF_NAME =~ RTL_REG*}]]"
close_project
exit
