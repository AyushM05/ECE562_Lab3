# Defining a 100 MHz clock for timing analysis
create_clock -name clk -period 10.000 [get_ports {clk}]
