// fifo (pipeline buffer)

module fifo #(
    parameter DW = 64,
    parameter DEPTH = 4
) (
    input  logic clk,
    input  logic rst_n,

    // | -> fifo
    input  logic [DW-1 : 0] i_data,
    input  logic i_vld,
    output logic o_rdy,

    // fifo -> |
    output logic [DW-1 : 0] o_data,
    output logic o_vld,
    input  logic i_rdy
);

logic [DW-1 : 0] data [DEPTH : 0];
logic vld [DEPTH : 0];
logic rdy [DEPTH : 0];

assign data[0] = i_data;
assign vld[0] = i_vld;
assign o_rdy = rdy[0];

assign o_data = data[DEPTH];
assign o_vld = vld[DEPTH];
assign rdy[DEPTH] = i_rdy;

generate
    for (genvar i = 0; i < DEPTH; i++) begin : gen__pipe
        pipe #(
            .DW(DW)
        ) stage (
            .clk(clk),
            .rst_n(rst_n),

            .i_data(data[i]),
            .i_vld(vld[i]),
            .o_rdy(rdy[i]),

            .o_data(data[i + 1]),
            .o_vld(vld[i + 1]),
            .i_rdy(rdy[i + 1])
        );
    end
endgenerate

endmodule
