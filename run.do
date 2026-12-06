# Create the working library
if {![file isdirectory work]} {
    vlib work
}

# Compile the SystemVerilog files
vlog -sv systolic_slice.sv systolic_array_top.sv tb_systolic_array.sv

# Load the testbench
vsim -voptargs=+acc work.tb_systolic_array

# Add clock and control signals
add wave sim:/tb_systolic_array/clk
add wave sim:/tb_systolic_array/rst_n
add wave sim:/tb_systolic_array/load_weights

# Add test mode and cycle counter
add wave -radix decimal sim:/tb_systolic_array/mode
add wave -radix decimal sim:/tb_systolic_array/cycle

# Add input signals
add wave -radix decimal sim:/tb_systolic_array/x_in
add wave -radix decimal sim:/tb_systolic_array/y_prev

# Add stationary weight registers
add wave -radix decimal sim:/tb_systolic_array/dut/w1_reg
add wave -radix decimal sim:/tb_systolic_array/dut/w2_reg
add wave -radix decimal sim:/tb_systolic_array/dut/w3_reg

# Add internal X pipeline registers
add wave -radix decimal sim:/tb_systolic_array/dut/x3
add wave -radix decimal sim:/tb_systolic_array/dut/x2
add wave -radix decimal sim:/tb_systolic_array/dut/x1

# Add internal Y pipeline registers
add wave -radix decimal sim:/tb_systolic_array/dut/y1
add wave -radix decimal sim:/tb_systolic_array/dut/y2

# Add final output
add wave -radix decimal sim:/tb_systolic_array/result

# Keep simulation open after completion
onfinish stop

# Run the entire testbench
run -all

# Display the entire waveform
wave zoom full