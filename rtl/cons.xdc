# [clocks
create_clock -name clk  -period 12.5 [get_ports clk]
create_clock -name sclk -period 25.0 [get_ports sclk]
create_generated_clock -name half -divide_by 2 \
  -source [get_pins half_reg/C] [get_pins half_reg/Q]
set_clock_groups -asynchronous -group {clk half} -group {sclk}
# ]clocks

# [io
set_input_delay  -clock clk -max 4.0 [get_ports {a[*]}]
set_input_delay  -clock clk -min 1.0 [get_ports {a[*]}]
set_output_delay -clock clk -max 2.0 [get_ports {y[*]}]
set_output_delay -clock clk -min 0.0 [get_ports {y[*]}]
set_false_path -to [get_ports {led seen}]
# ]io

# [slow
set_multicycle_path 4 -setup -from [get_cells x_reg[*]] \
  -to [get_cells r_reg[*]]
set_multicycle_path 3 -hold  -from [get_cells x_reg[*]] \
  -to [get_cells r_reg[*]]
# ]slow
