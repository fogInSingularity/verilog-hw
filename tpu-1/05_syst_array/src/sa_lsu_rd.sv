`include "axi.svh"

module sa_lsu_rd #(
    parameter PE_SIZE = 4,

    parameter ADDR_WIDTH = 32,
    parameter ID_WIDTH = 1,
    parameter DATA_WIDTH = 64
) (
    input  logic clk,
    input  logic rst_n,

    input  logic i_start_p,

    input  logic [ADDR_WIDTH-1 : 0] i_a_addr,
    input  logic [ADDR_WIDTH-1 : 0] i_b_addr,

    output logic [DATA_WIDTH-1 : 0] o_a,
    output logic o_a_vld,
    input  logic i_a_rdy,

    output logic [DATA_WIDTH-1 : 0] o_b,
    output logic o_b_vld,
    input  logic i_b_rdy,

    `AXI_MASTER_RD_PORTS(m_axi, ADDR_WIDTH, DATA_WIDTH, ID_WIDTH)
);

localparam R_CNTW = $clog2(2 * PE_SIZE);
localparam BURST_LEN = 8'(PE_SIZE - 1);
localparam BURST_SIZE = 3'($clog2(DATA_WIDTH / 8));
localparam INCR = 2'b01;

logic [ADDR_WIDTH-1 : 0] a_addr;
logic [ADDR_WIDTH-1 : 0] b_addr;

logic [1 : 0] ar_remaining;
logic [R_CNTW-1 : 0] r_cnt;
logic read_b;

logic m_axi_ar_hs;
logic m_axi_r_hs;

assign m_axi_ar_hs = m_axi_arvalid & m_axi_arready;
assign m_axi_r_hs  = m_axi_rvalid  & m_axi_rready;

always_ff @(posedge clk) begin
    if (i_start_p) begin
        a_addr <= i_a_addr;
        b_addr <= i_b_addr;
    end
end

assign m_axi_arid    = '0; // A -> B read order
assign m_axi_araddr  = (ar_remaining == 2) ? a_addr : b_addr;
assign m_axi_arlen   = BURST_LEN;
assign m_axi_arsize  = BURST_SIZE;
assign m_axi_arburst = INCR;
assign m_axi_arvalid = (ar_remaining != 0);

assign read_b = (r_cnt >= R_CNTW'(PE_SIZE));

assign o_a = m_axi_rdata;
assign o_a_vld = ~read_b & m_axi_rvalid;

assign o_b = m_axi_rdata;
assign o_b_vld = read_b & m_axi_rvalid;

assign m_axi_rready = read_b ? i_b_rdy : i_a_rdy;

always_ff @(posedge clk or negedge rst_n) begin
    if (~rst_n) begin
        ar_remaining <= '0;
        r_cnt <= '0;
    end else if (i_start_p) begin
        ar_remaining <= 2;
        r_cnt <= '0;
    end else begin
        if (m_axi_ar_hs) ar_remaining <= ar_remaining - 1'b1;
        if (m_axi_r_hs) r_cnt <= r_cnt + 1'b1;
    end
end

`ifndef SYNTHESIS
assert_read_resp: assert property (
    @(posedge clk) disable iff (~rst_n)
    m_axi_r_hs |-> (m_axi_rresp == 2'b00)
) else $error("AXI read error: RRESP=%b", m_axi_rresp);
`endif

endmodule
