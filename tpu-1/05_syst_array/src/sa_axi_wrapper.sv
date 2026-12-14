`include "axi.svh"

module sa_axi_wrapper #(
    parameter DW = 16,
    parameter PE_SIZE = 4,

    parameter ADDR_WIDTH = 32,
    parameter ID_WIDTH = 1,
    parameter DATA_WIDTH = DW * PE_SIZE
) (
    input  logic clk,
    input  logic rst_n,

/// ctrl {{{
    input  logic i_start_p, // pulse
    output logic o_busy,
    output logic o_done_p, // pulse

    input  logic [ADDR_WIDTH-1 : 0] i_a_addr,
    input  logic [ADDR_WIDTH-1 : 0] i_b_addr,
    input  logic [ADDR_WIDTH-1 : 0] i_c_addr,
/// }}} ctrl

    `AXI_MASTER_PORTS(m_axi, ADDR_WIDTH, DATA_WIDTH, ID_WIDTH)
);

logic [DATA_WIDTH-1 : 0] a_data;
logic a_vld;
logic a_rdy;

logic [DATA_WIDTH-1 : 0] b_data;
logic b_vld;
logic b_rdy;

logic [DATA_WIDTH-1 : 0] c_data;
logic c_vld;
logic c_rdy;

sa_lsu #(
    .PE_SIZE(PE_SIZE),
    .ADDR_WIDTH(ADDR_WIDTH),
    .ID_WIDTH(ID_WIDTH),
    .DATA_WIDTH(DATA_WIDTH)
) lsu (
    .clk(clk),
    .rst_n(rst_n),

    .i_start_p(i_start_p),
    .o_busy(o_busy),
    .o_done_p(o_done_p),

    .i_a_addr(i_a_addr),
    .i_b_addr(i_b_addr),
    .i_c_addr(i_c_addr),

    .o_a(a_data),
    .o_a_vld(a_vld),
    .i_a_rdy(a_rdy),

    .o_b(b_data),
    .o_b_vld(b_vld),
    .i_b_rdy(b_rdy),

    .i_c(c_data),
    .i_c_vld(c_vld),
    .o_c_rdy(c_rdy),

    `AXI_CONNECT(m_axi, m_axi)
);

sa_vr_wrapper #(
    .DW(DW),
    .PE_SIZE(PE_SIZE)
) sa (
    .clk(clk),
    .rst_n(rst_n),

    .i_a(a_data),
    .i_a_vld(a_vld),
    .o_a_rdy(a_rdy),

    .i_b(b_data),
    .i_b_vld(b_vld),
    .o_b_rdy(b_rdy),

    .o_c(c_data),
    .o_c_vld(c_vld),
    .i_c_rdy(c_rdy)
);

endmodule
