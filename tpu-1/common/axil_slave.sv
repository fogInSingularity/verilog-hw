`include "axil.svh"

module axil_slave #(
    parameter ADDR_WIDTH = 32,
    parameter DATA_WIDTH = 32
) (
    input  logic clk,
    input  logic rst_n,

    output logic o_wr_en,
    output logic [ADDR_WIDTH-1 : 0] o_wr_addr,
    output logic [DATA_WIDTH-1 : 0] o_wr_data,
    output logic [DATA_WIDTH/8-1 : 0] o_wr_strb,

    output logic o_rd_en,
    output logic [ADDR_WIDTH-1 : 0] o_rd_addr,
    input  logic [DATA_WIDTH-1 : 0] i_rd_data,

    `AXIL_SLAVE_PORTS(s_axil, ADDR_WIDTH, DATA_WIDTH)
);

// write {{{

logic aw_vld;
logic aw_rdy;
logic w_vld;
logic w_rdy;

assign o_wr_en = aw_vld & w_vld & ~s_axil_bvalid;
assign aw_rdy = o_wr_en;
assign w_rdy = o_wr_en;

fifo #(
    .DW(ADDR_WIDTH),
    .DEPTH(1)
) aw_fifo (
    .clk(clk),
    .rst_n(rst_n),

    .i_data(s_axil_awaddr),
    .i_vld(s_axil_awvalid),
    .o_rdy(s_axil_awready),

    .o_data(o_wr_addr),
    .o_vld(aw_vld),
    .i_rdy(aw_rdy)
);

fifo #(
    .DW(DATA_WIDTH + DATA_WIDTH / 8),
    .DEPTH(1)
) w_fifo (
    .clk(clk),
    .rst_n(rst_n),

    .i_data({s_axil_wdata, s_axil_wstrb}),
    .i_vld(s_axil_wvalid),
    .o_rdy(s_axil_wready),

    .o_data({o_wr_data, o_wr_strb}),
    .o_vld(w_vld),
    .i_rdy(w_rdy)
);

assign s_axil_bresp = 2'b00;

always_ff @(posedge clk or negedge rst_n) begin
    if (~rst_n) s_axil_bvalid <= 1'b0;
    else if (o_wr_en) s_axil_bvalid <= 1'b1;
    else if (s_axil_bready) s_axil_bvalid <= 1'b0;
end

// }}} write

// read {{{

assign s_axil_arready = ~s_axil_rvalid;
assign s_axil_rresp = 2'b00;

assign o_rd_en = s_axil_arvalid & s_axil_arready;
assign o_rd_addr = s_axil_araddr;

always_ff @(posedge clk) begin
    if (o_rd_en) s_axil_rdata <= i_rd_data;
end

always_ff @(posedge clk or negedge rst_n) begin
    if (~rst_n) s_axil_rvalid <= 1'b0;
    else if (o_rd_en) s_axil_rvalid <= 1'b1;
    else if (s_axil_rready) s_axil_rvalid <= 1'b0;
end

// }}} read

endmodule
