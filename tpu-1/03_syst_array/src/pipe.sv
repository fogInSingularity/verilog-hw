module pipe #(
    parameter DW = 16
) (
    input  logic clk,
    input  logic rst_n,

    // | -> pipe
    input  logic [DW-1 : 0] i_data,
    input  logic i_vld,
    output logic o_rdy,

    // pipe -> |
    output logic [DW-1 : 0] o_data,
    output logic o_vld,
    input  logic i_rdy
);

logic [DW-1 : 0] data;
logic full;

assign o_vld = full;
assign o_rdy = !full || i_rdy;
assign o_data = data;

always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) full <= 1'b0;
    else if (i_vld) full <= 1'b1;
    else if (i_rdy) full <= 1'b0;
end

always_ff @(posedge clk) begin
    if (o_rdy)
        data <= i_data;
end

endmodule
