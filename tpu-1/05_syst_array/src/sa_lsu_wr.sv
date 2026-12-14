`include "axi.svh"

module sa_lsu_wr #(
    parameter PE_SIZE = 4,

    parameter ADDR_WIDTH = 32,
    parameter ID_WIDTH = 1,
    parameter DATA_WIDTH = 64
) (
    input  logic clk,
    input  logic rst_n,

    input  logic i_start_p,
    output logic o_done_p,

    input  logic [ADDR_WIDTH-1 : 0] i_c_addr,

    input  logic [DATA_WIDTH-1 : 0] i_c,
    input  logic i_c_vld,
    output logic o_c_rdy,

    `AXI_MASTER_WR_PORTS(m_axi, ADDR_WIDTH, DATA_WIDTH, ID_WIDTH)
);

localparam W_CNTW = $clog2(PE_SIZE);
localparam W_LAST = W_CNTW'(PE_SIZE - 1);
localparam BURST_LEN = 8'(PE_SIZE - 1);
localparam BURST_SIZE = 3'($clog2(DATA_WIDTH / 8));
localparam INCR = 2'b01;

logic [ADDR_WIDTH-1 : 0] c_addr;

logic [W_CNTW-1 : 0] w_cnt;
logic aw_pending;
logic aw_sent;
logic w_done;

logic m_axi_aw_hs;
logic m_axi_w_hs;
logic m_axi_b_hs;

assign m_axi_aw_hs = m_axi_awvalid & m_axi_awready;
assign m_axi_w_hs  = m_axi_wvalid  & m_axi_wready;
assign m_axi_b_hs  = m_axi_bvalid  & m_axi_bready;

assign o_done_p = m_axi_b_hs;

always_ff @(posedge clk) begin
    if (i_start_p) c_addr <= i_c_addr;
end

assign m_axi_awid    = '0;
assign m_axi_awaddr  = c_addr;
assign m_axi_awlen   = BURST_LEN;
assign m_axi_awsize  = BURST_SIZE;
assign m_axi_awburst = INCR;
assign m_axi_awvalid = ~aw_sent & (i_c_vld | aw_pending);

assign m_axi_wdata  = i_c;
assign m_axi_wstrb  = '1;
assign m_axi_wlast  = (w_cnt == W_LAST);
assign m_axi_wvalid = ~w_done & i_c_vld;
assign o_c_rdy      = ~w_done & m_axi_wready;

assign m_axi_bready = aw_sent & w_done;

always_ff @(posedge clk or negedge rst_n) begin
    if (~rst_n) aw_pending <= 1'b0;
    else aw_pending <= m_axi_awvalid & ~m_axi_awready;
end

always_ff @(posedge clk or negedge rst_n) begin
    if (~rst_n) begin
        aw_sent <= 1'b0;
        w_done <= 1'b0;
        w_cnt <= '0;
    end else if (m_axi_b_hs) begin
        aw_sent <= 1'b0;
        w_done <= 1'b0;
        w_cnt <= '0;
    end else begin
        if (m_axi_aw_hs) aw_sent <= 1'b1;
        if (m_axi_w_hs & m_axi_wlast) w_done <= 1'b1;
        if (m_axi_w_hs) w_cnt <= w_cnt + 1'b1;
    end
end

`ifndef SYNTHESIS
assert_write_resp: assert property (
    @(posedge clk) disable iff (~rst_n)
    m_axi_b_hs |-> (m_axi_bresp == 2'b00)
) else $error("AXI write error: BRESP=%b", m_axi_bresp);
`endif

endmodule
