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

## Lab Progress

- [ ] Part A: Unit Array Slice Module
- [ ] Part B: Top-Level Systolic Array
- [ ] Part C: Functional Verification
- [ ] Part D: Python Reference Model
- [ ] Quartus Synthesis and Timing Analysis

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

### Mode 1: Zero Previous Output

To be completed.

### Mode 2: Previous Output Feedback

To be completed.

### Mode 3: Interleaved Input Streams

To be completed.

## Part D: Python Reference Model

To be completed.

## Synthesis and Timing Analysis

To be completed.

## Conclusion

To be completed.