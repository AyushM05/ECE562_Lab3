module systolic_array_top #(
    parameter DATA_WIDTH = 8
)(
    input logic clk,
    input logic rst_n,
    input logic load_weights,

    input logic signed [DATA_WIDTH-1:0] x_in,
    input logic signed [DATA_WIDTH-1:0] y_prev,

    input logic signed [DATA_WIDTH-1:0] w1,
    input logic signed [DATA_WIDTH-1:0] w2,
    input logic signed [DATA_WIDTH-1:0] w3,

    output logic signed [DATA_WIDTH-1:0] result
);

    // Stationary weight registers
    logic signed [DATA_WIDTH-1:0] w1_reg;
    logic signed [DATA_WIDTH-1:0] w2_reg;
    logic signed [DATA_WIDTH-1:0] w3_reg;

    // Internal X pipeline connections
    logic signed [DATA_WIDTH-1:0] x3;
    logic signed [DATA_WIDTH-1:0] x2;
    logic signed [DATA_WIDTH-1:0] x1;

    // Internal Y pipeline connections
    logic signed [DATA_WIDTH-1:0] y1;
    logic signed [DATA_WIDTH-1:0] y2;

    // Load and retain stationary weights
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            w1_reg <= '0;
            w2_reg <= '0;
            w3_reg <= '0;
        end
        else if (load_weights) begin
            w1_reg <= w1;
            w2_reg <= w2;
            w3_reg <= w3;
        end
    end

    // Slice 3: First stage of X stream
    systolic_slice #(
        .DATA_WIDTH(DATA_WIDTH)
    ) slice3 (
        .clk(clk),
        .rst_n(rst_n),
        .x_in(x_in),
        .w_in(w3_reg),
        .y_in(y2),
        .x_out(x3),
        .y_out(result)
    );

    // Slice 2: Middle processing element
    systolic_slice #(
        .DATA_WIDTH(DATA_WIDTH)
    ) slice2 (
        .clk(clk),
        .rst_n(rst_n),
        .x_in(x3),
        .w_in(w2_reg),
        .y_in(y1),
        .x_out(x2),
        .y_out(y2)
    );

    // Slice 1: First stage of Y stream
    systolic_slice #(
        .DATA_WIDTH(DATA_WIDTH)
    ) slice1 (
        .clk(clk),
        .rst_n(rst_n),
        .x_in(x2),
        .w_in(w1_reg),
        .y_in(y_prev),
        .x_out(x1),
        .y_out(y1)
    );

endmodule