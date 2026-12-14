`include "axi.svh"
`include "axil.svh"

module sa_top #(
    parameter DW = 16,
    parameter PE_SIZE = 4,

    parameter ADDR_WIDTH = 32,
    parameter ID_WIDTH = 1,
    parameter DATA_WIDTH = DW * PE_SIZE,

    parameter AXIL_ADDR_WIDTH = 5,
    parameter AXIL_DATA_WIDTH = 32
) (
    input  logic clk,
    input  logic rst_n,
    output logic o_irq,

    `AXIL_SLAVE_PORTS(s_axil, AXIL_ADDR_WIDTH, AXIL_DATA_WIDTH),
    `AXI_MASTER_PORTS(m_axi, ADDR_WIDTH, DATA_WIDTH, ID_WIDTH)
);

logic start_p;
logic busy;

logic [ADDR_WIDTH-1 : 0] a_addr;
logic [ADDR_WIDTH-1 : 0] b_addr;
logic [ADDR_WIDTH-1 : 0] c_addr;

sa_csr #(
    .ADDR_WIDTH(ADDR_WIDTH),
    .AXIL_ADDR_WIDTH(AXIL_ADDR_WIDTH),
    .AXIL_DATA_WIDTH(AXIL_DATA_WIDTH)
) csr (
    .clk(clk),
    .rst_n(rst_n),

    .o_start_p(start_p),
    .i_busy(busy),

    .o_a_addr(a_addr),
    .o_b_addr(b_addr),
    .o_c_addr(c_addr),

    `AXIL_CONNECT(s_axil, s_axil)
);

sa_axi_wrapper #(
    .DW(DW),
    .PE_SIZE(PE_SIZE),
    .ADDR_WIDTH(ADDR_WIDTH),
    .ID_WIDTH(ID_WIDTH),
    .DATA_WIDTH(DATA_WIDTH)
) sa (
    .clk(clk),
    .rst_n(rst_n),

    .i_start_p(start_p),
    .o_busy(busy),
    .o_done_p(o_irq),

    .i_a_addr(a_addr),
    .i_b_addr(b_addr),
    .i_c_addr(c_addr),

    `AXI_CONNECT(m_axi, m_axi)
);

endmodule
