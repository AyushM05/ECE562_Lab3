module systolic_slice #(
    parameter DATA_WIDTH = 8
)(
    input logic clk,
    input logic rst_n,

    input logic signed [DATA_WIDTH-1:0] x_in,
    input logic signed [DATA_WIDTH-1:0] w_in,
    input logic signed [DATA_WIDTH-1:0] y_in,

    output logic signed [DATA_WIDTH-1:0] x_out,
    output logic signed [DATA_WIDTH-1:0] y_out
);

    // Intermediate multiplication and addition
    logic signed [2*DATA_WIDTH-1:0] product;
    logic signed [2*DATA_WIDTH-1:0] sum_full;

    // Signed multiply-accumulate operation
    assign product = $signed(x_out) * $signed(w_in);
    assign sum_full = $signed(product) + $signed(y_in);

    // X and Y pipeline registers
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            x_out <= '0;
            y_out <= '0;
        end
        else begin
            x_out <= x_in;
            y_out <= sum_full[DATA_WIDTH-1:0];
        end
    end

endmodule