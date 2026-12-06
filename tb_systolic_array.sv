`timescale 1ns/1ps

module tb_systolic_array;

    parameter DATA_WIDTH = 8;

    typedef logic signed [DATA_WIDTH-1:0] word_t;

    localparam integer MAX_POS = (2**(DATA_WIDTH-1))-1;

    logic clk = 0, rst_n = 0, load_weights = 0;

    word_t x_in = 0, y_prev = 0;
    word_t w1 = 2, w2 = -1, w3 = 3;
    word_t result;

    integer mode = 0, cycle = 0, fd, checks = 0;

    word_t x_hist [0:255], y_hist [0:255];
    word_t previous_a, previous_b;

    // Instantiate the device under test
    systolic_array_top #(
        .DATA_WIDTH(DATA_WIDTH)
    ) dut (.*);

    // Generate a 10 ns clock period
    always #5 clk = ~clk;

    // Retrieve previous X inputs
    function automatic word_t past_x(input integer i);
        if (i <= 0)
            past_x = '0;
        else
            past_x = x_hist[i];
    endfunction

    // Retrieve previous Y inputs
    function automatic word_t past_y(input integer i);
        if (i <= 0)
            past_y = '0;
        else
            past_y = y_hist[i];
    endfunction

    // Reset the array and load stationary weights
    task automatic start_mode(input integer m);

        @(negedge clk);

        rst_n = 0;
        load_weights = 0;
        x_in = 0;
        y_prev = 0;

        mode = m;
        cycle = 0;

        @(posedge clk);
        #1;

        // Verify reset behavior
        if ({result, dut.x1, dut.x2, dut.x3,
             dut.y1, dut.y2, dut.w1_reg,
             dut.w2_reg, dut.w3_reg} !== '0)
            $fatal(1, "Reset failed");

        @(negedge clk);

        rst_n = 1;
        load_weights = 1;

        w1 = 2;
        w2 = -1;
        w3 = 3;

        @(posedge clk);
        #1;

        // Verify weight loading
        if (dut.w1_reg !== w1 ||
            dut.w2_reg !== w2 ||
            dut.w3_reg !== w3)
            $fatal(1, "Weight loading failed");

    endtask

    // Apply inputs and verify the output for one clock cycle
    task automatic step(input word_t x, input word_t yp);

        word_t expected;

        @(negedge clk);

        load_weights = 0;

        x_in = x;
        y_prev = yp;

        // Change external weights to verify that
        // internal weights remain stationary
        w1 = 7;
        w2 = 8;
        w3 = -9;

        cycle = cycle + 1;

        x_hist[cycle] = x;
        y_hist[cycle] = yp;

        // Calculate expected result using pipeline latency
        expected = $signed(past_y(cycle-2))
                 + 2*$signed(past_x(cycle-5))
                 -   $signed(past_x(cycle-3))
                 + 3*$signed(past_x(cycle-1));

        @(posedge clk);
        #1;

        // Verify calculated output
        if (result !== expected)
            $fatal(1,
                "Mode %0d cycle %0d expected %0d got %0d",
                mode, cycle, expected, result);

        // Verify stationary weights
        if (dut.w1_reg !== word_t'(2) ||
            dut.w2_reg !== word_t'(-1) ||
            dut.w3_reg !== word_t'(3))
            $fatal(1, "Weights changed");

        checks = checks + 1;

        // Print simulation results
        $display(
            "mode=%0d cycle=%0d x=%0d yp=%0d result=%0d expected=%0d PASS",
            mode, cycle, x, yp, result, expected);

        // Save register values for Python comparison
        $fdisplay(fd,
            "%0d,%0d,%0d,%0d,%0d,%0d,%0d,%0d,%0d,%0d",
            mode, cycle, x, yp,
            dut.x3, dut.x2, dut.x1,
            dut.y1, dut.y2, result);

    endtask

    // Verify completed dot products
    task automatic check_dot(input word_t expected);

        if (result !== expected)
            $fatal(1,
                "Dot product mode %0d cycle %0d: expected %0d got %0d",
                mode, cycle, expected, result);

        $display(
            "DOT PASS mode=%0d cycle=%0d result=%0d",
            mode, cycle, result);

    endtask

    initial begin

        // Create CSV file for Python reference comparison
        fd = $fopen("rtl_results.csv", "w");

        if (fd == 0)
            $fatal(1, "Unable to open rtl_results.csv");

        $fdisplay(fd,
            "mode,cycle,x_in,y_prev,x3,x2,x1,y1,y2,result");

        // ============================================
        // MODE 1: Yprev is constantly zero
        // ============================================

        start_mode(1);

        // Vector A = [4, -2, 5]
        step(4, 0);
        step(0, 0);
        step(-2, 0);
        step(0, 0);
        step(5, 0);
        step(0, 0);

        check_dot(25);
        previous_a = result;

        // Vector B = [-3, 6, -1]
        step(-3, 0);
        step(0, 0);
        step(6, 0);
        step(0, 0);
        step(-1, 0);
        step(0, 0);

        check_dot(-15);
        previous_b = result;

        // Flush remaining pipeline values
        repeat(5) step(0, 0);

        // ============================================
        // MODE 2: Previous output feedback
        // ============================================

        start_mode(2);

        // Vector A with previous result
        step(4, 0);
        step(0, 0);
        step(-2, 0);
        step(0, previous_a);
        step(5, 0);
        step(0, 0);

        check_dot(50);

        // Vector B with previous result
        step(-3, 0);
        step(0, 0);
        step(6, 0);
        step(0, previous_b);
        step(-1, 0);
        step(0, 0);

        check_dot(-30);

        repeat(5) step(0, 0);

        // ============================================
        // MODE 3: Interleaved input streams
        // ============================================

        start_mode(3);

        // Alternate elements from streams A and B
        step(4, 0);     // A1
        step(-3, 0);    // B1
        step(-2, 0);    // A2
        step(6, 0);     // B2
        step(5, 0);     // A3
        step(-1, 0);    // B3

        check_dot(25);

        step(0, 0);

        check_dot(-15);

        repeat(5) step(0, 0);

        // ============================================
        // MODE 4: Additional signed overflow test
        // ============================================

        start_mode(4);

        step(MAX_POS, 0);
        step(0, 0);
        step(MAX_POS, 0);
        step(0, 0);
        step(MAX_POS, 0);
        step(0, 0);

        check_dot(word_t'(4*MAX_POS));

        repeat(5) step(0, 0);

        // Finish simulation
        $fclose(fd);

        $display("ALL %0d CYCLE CHECKS PASSED", checks);

        $finish;

    end

endmodule