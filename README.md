# ECE562_Lab3


Page
1
of 2
ECE 562/662— Hardware for Machine Learning
Lab 3: Systolic Array Implementation in Verilog
Lab Overview & Architecture Specifications
In this lab, you will design, simulate, and synthesize a 3-slice Systolic Array architecture in SystemVerilog/Verilog
using Intel Quartus Prime and ModelSim. This design implements the W1 architecture variant, where model
weights (W) remain stationary inside each processing element while input features (X) and partial outputs (Y)
stream continuously in opposite directions across adjacent array slices.
Design Specifications
• Architecture Variant: W1 Systolic Array (Weight Stationary, Bidirectional Input/Output Streaming).
• Data Width Parameter: DATA_WIDTH = 8 (default), with full parameterization support for signed arithmetic.
• Active-Low Reset: Synchronous/Asynchronous active-low reset (rst_n) for all internal pipeline registers.
• Target EDA Tools: Intel Quartus Prime (Synthesis) & ModelSim / QuestaSim (Functional Waveform
Verification).
Lab Tasks & Implementation Requirements
Part (a): Unit Array Slice Module (PE Slice)
Implement the single-slice Processing Element (PE) as a standalone module that performs the core Multiply-
Accumulate (MAC) operation:
• Data Types: Ensure X, W, and Y_in signals accept signed multi-bit values using signed operators ($signed(x)).
• Clocking & Synchronization: Explain how the X and Y pipeline flip-flops are controlled by the clock edge, and
describe the timing/hold-time considerations necessary to ensure zero-hazard operation during bi-
directional streaming.
Verilog Slice Interface Signature:
module systolic_slice #(
parameter DATA_WIDTH = 8
) (
input logic clk,
input logic rst_n,
input logic signed [DATA_WIDTH-1:0] x_in,
input logic signed [DATA_WIDTH-1:0] w_in,
input logic signed [DATA_WIDTH-1:0] y_in,
output logic signed [DATA_WIDTH-1:0] x_out,
output logic signed [DATA_WIDTH-1:0] y_out
);
Part (b): Top-Level Systolic Array Instantiation
Instantiate 3 unit slices in the top-level module (systolic_array_top) and interconnect them according to the W1
cascade scheme:
• X Flow: Streams left-to-right from x_in -> Slice 3 -> Slice 2 -> Slice 1 -> Ignored.
• Y Flow: Streams right-to-left from Y_prev -> Slice 1 -> Slice 2 -> Slice 3 -> Final Results.
• Weight Registers: Stationary weights w1, w2, w3 pre-loaded into Slice 1, Slice 2, and Slice 3 respectively.
Part (c): Verification & Testbench Scenarios
Write a comprehensive SystemVerilog testbench to verify signed arithmetic and pipeline latency across three
test modes:
1) Generate results by assuming Yprev input is constantly set to 0 for slice 1.
2) Assume a set of previous output results were fed back into the systolic array using Yprev port and
generate the results.
3) W1 architecture can allow two independent input streams to be processed by interleaving their inputs.
e.g. let first input stream be {x11, x12, …} and the second stream be {x21, x22, …}. Generate results for
the interleaving scenario.
Part (d): Python Reference Model
Develop a cycle-accurate software equivalent in Python that models the register pipeline updates and vector
dot-products for validation against ModelSim waveforms.
