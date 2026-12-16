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

localparam PTRW = (DEPTH > 1) ? $clog2(DEPTH) : 1;
localparam CNTW = $clog2(DEPTH + 1);
localparam LAST = PTRW'(DEPTH - 1);

logic [DW-1 : 0] data [DEPTH-1 : 0];
logic [PTRW-1 : 0] wr_ptr;
logic [PTRW-1 : 0] rd_ptr;
logic [CNTW-1 : 0] cnt;
logic wr;
logic rd;

assign o_data = data[rd_ptr];
assign o_vld = (cnt != '0);
assign o_rdy = (cnt != CNTW'(DEPTH)) | rd;

assign wr = i_vld & o_rdy;
assign rd = o_vld & i_rdy;

always_ff @(posedge clk) begin
    if (wr) data[wr_ptr] <= i_data;
end

always_ff @(posedge clk or negedge rst_n) begin
    if (~rst_n) begin
        wr_ptr <= '0;
        rd_ptr <= '0;
        cnt <= '0;
    end else begin
        if (wr) wr_ptr <= (wr_ptr == LAST) ? '0 : wr_ptr + 1'b1;
        if (rd) rd_ptr <= (rd_ptr == LAST) ? '0 : rd_ptr + 1'b1;

        if (wr & ~rd) cnt <= cnt + 1'b1;
        else if (rd & ~wr) cnt <= cnt - 1'b1;
    end
end

endmodule
