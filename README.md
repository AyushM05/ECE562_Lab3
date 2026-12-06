# ECE 562 — Lab 3: Systolic Array Implementation in Verilog

**Name:** Ayush Mitra

## Objective

Implement, simulate, synthesize, and verify a three-slice W1 weight-stationary systolic array using SystemVerilog, ModelSim, Intel Quartus Prime, and a cycle-accurate Python reference model.

## Architecture

- Three processing element slices
- Parameterized signed data width (default: 8 bits)
- Active-low reset
- Stationary weights
- Bidirectional input and partial-output streaming

## Lab Overview

- Part A: Unit Array Slice Module
- Part B: Top-Level Systolic Array
- Part C: Functional Verification
- Part D: Python Reference Model
- Quartus Synthesis and Timing Analysis

## Part A: Processing Element

The processing element was designed in SystemVerilog to perform a signed multiply-accumulate (MAC) operation. The module uses a parameterized data width of 8 bits by default.

--> The source code is in systolic_slice.sv

--- Clocking and Synchronization ---

The X and Y pipeline registers are triggered on the rising edge of the clock. So, nonblocking assignments ensure that the registers use their previous values when computing their final states, which allows synchronized data propagation between processing elements.

--> When rst_n is low, then both pipelines registers are reset to zero.

## Part B: Top-Level Architecture

The top-level module implements a three-slice W1 weight-stationary systolic array by instantiating three processing elements developed in Part A.

--> The source code is available in systolic_array_top.sv
--> Both SystemVerilog modules compiled successfully in ModelSim with zero errors.
## Part C: Verification Results

Self checking SystemVerilog testbench developed to verify the functionality, signed arithmetic, and pipeline latency of the three-slice systolic array.

--> testbench in tb_systolic_array.sv
--> automated ModelSim simulation script in run.do

### Mode 1: Zero Previous Output

--> Vector A: (4 × 2) + (-2 × -1) + (5 × 3) = 25
--> Vector B: (-3 × 2) + (6 × -1) + (-1 × 3) = -15

### Mode 2: Previous Output Feedback

--> Vector A: 25 + 25 = 50
--> Vector B: -15 + (-15) = -30

### Mode 3: Interleaved Input Streams

--> Input sequence: 4,-3, -2, 6, 5, -1
--> 25 at cycle 6
--> -15 at cycle 7

## Part D: Python Reference Model

A cycle-accurate Python reference model was developed to reproduce the behavior of the three-slice W1 systolic array.

--> The source code is available in reference_model.py

The python model has seperate variables for each X and Y pipeline register. And during each simulated clock cycle, all next-state values are caluclated using the previous register values before updating the registers simulataneously. This then reproduces the behavior of nonblocking assignments in SystemVerilog and prevents unintended propagation through multiple processing elements within the same clock cycle.

The ModelSim simulation results were compared against the cycle-accurate Python reference model.
All 57 simulation cycles matched the Python reference model, including the interal X and Y pipeline register values and final output results.

## ModelSim Functional Verification

All three required test scenarios and the additional signed
overflow test were successfully simulated in ModelSim. And all 57 cycle checks passed. The waveform includes all three required verification modes.

## Conclusion

All three required functional verificaiton scenarios were successfully evaluated. The cycle-accurate python reference model successfully matched all 57 RTL simulation cycle, including internal pipeline register values and final outputs. Timing analysis produced positive worst-case setup and hold slack of 0.502 ns and 0.044 ns, which satisfied the 100 MHz clock target on the constrained internal paths. Overall, the results demonstrate the functional correctness and hardware feasibility of the implemented W1 systolic array architecture for the tested scenarios.