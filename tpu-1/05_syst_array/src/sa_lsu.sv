`include "axi.svh"

module sa_lsu #(
    parameter PE_SIZE = 4,

    parameter ADDR_WIDTH = 32,
    parameter ID_WIDTH = 1,
    parameter DATA_WIDTH = 64
) (
    input  logic clk,
    input  logic rst_n,

    input  logic i_start_p,
    output logic o_busy,
    output logic o_done_p,

    input  logic [ADDR_WIDTH-1 : 0] i_a_addr,
    input  logic [ADDR_WIDTH-1 : 0] i_b_addr,
    input  logic [ADDR_WIDTH-1 : 0] i_c_addr,

    output logic [DATA_WIDTH-1 : 0] o_a,
    output logic o_a_vld,
    input  logic i_a_rdy,

    output logic [DATA_WIDTH-1 : 0] o_b,
    output logic o_b_vld,
    input  logic i_b_rdy,

    input  logic [DATA_WIDTH-1 : 0] i_c,
    input  logic i_c_vld,
    output logic o_c_rdy,

    `AXI_MASTER_PORTS(m_axi, ADDR_WIDTH, DATA_WIDTH, ID_WIDTH)
);

logic done;

always_ff @(posedge clk or negedge rst_n) begin
    if (~rst_n) o_busy <= 1'b0;
    else if (i_start_p) o_busy <= 1'b1;
    else if (done) o_busy <= 1'b0;
end

always_ff @(posedge clk or negedge rst_n) begin
    if (~rst_n) o_done_p <= 1'b0;
    else o_done_p <= done;
end

sa_lsu_rd #(
    .PE_SIZE(PE_SIZE),
    .ADDR_WIDTH(ADDR_WIDTH),
    .ID_WIDTH(ID_WIDTH),
    .DATA_WIDTH(DATA_WIDTH)
) rd (
    .clk(clk),
    .rst_n(rst_n),

    .i_start_p(i_start_p),

    .i_a_addr(i_a_addr),
    .i_b_addr(i_b_addr),

    .o_a(o_a),
    .o_a_vld(o_a_vld),
    .i_a_rdy(i_a_rdy),

    .o_b(o_b),
    .o_b_vld(o_b_vld),
    .i_b_rdy(i_b_rdy),

    `AXI_RD_CONNECT(m_axi, m_axi)
);

sa_lsu_wr #(
    .PE_SIZE(PE_SIZE),
    .ADDR_WIDTH(ADDR_WIDTH),
    .ID_WIDTH(ID_WIDTH),
    .DATA_WIDTH(DATA_WIDTH)
) wr (
    .clk(clk),
    .rst_n(rst_n),

    .i_start_p(i_start_p),
    .o_done_p(done),

    .i_c_addr(i_c_addr),

    .i_c(i_c),
    .i_c_vld(i_c_vld),
    .o_c_rdy(o_c_rdy),

    `AXI_WR_CONNECT(m_axi, m_axi)
);

`ifndef SYNTHESIS
assert_start_when_idle: assert property (
    @(posedge clk) disable iff (~rst_n)
    i_start_p |-> ~o_busy
) else $error("LSU start while busy");
`endif

endmodule
