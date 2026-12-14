`include "axil.svh"

module sa_csr #(
    parameter ADDR_WIDTH = 32,
    parameter AXIL_ADDR_WIDTH = 5,
    parameter AXIL_DATA_WIDTH = 32
) (
    input  logic clk,
    input  logic rst_n,

    output logic o_start_p,
    input  logic i_busy,

    output logic [ADDR_WIDTH-1 : 0] o_a_addr,
    output logic [ADDR_WIDTH-1 : 0] o_b_addr,
    output logic [ADDR_WIDTH-1 : 0] o_c_addr,

    `AXIL_SLAVE_PORTS(s_axil, AXIL_ADDR_WIDTH, AXIL_DATA_WIDTH)
);

localparam [AXIL_ADDR_WIDTH-1 : 0] CTRL   = 'h00;
localparam [AXIL_ADDR_WIDTH-1 : 0] STATUS = 'h04;
localparam [AXIL_ADDR_WIDTH-1 : 0] A_ADDR = 'h08;
localparam [AXIL_ADDR_WIDTH-1 : 0] B_ADDR = 'h0C;
localparam [AXIL_ADDR_WIDTH-1 : 0] C_ADDR = 'h10;

logic wr_en;
logic [AXIL_ADDR_WIDTH-1 : 0] wr_addr;
logic [AXIL_DATA_WIDTH-1 : 0] wr_data;

logic [AXIL_ADDR_WIDTH-1 : 0] rd_addr;
logic [AXIL_DATA_WIDTH-1 : 0] rd_data;

axil_slave #(
    .ADDR_WIDTH(AXIL_ADDR_WIDTH),
    .DATA_WIDTH(AXIL_DATA_WIDTH)
) slave (
    .clk(clk),
    .rst_n(rst_n),

    .o_wr_en(wr_en),
    .o_wr_addr(wr_addr),
    .o_wr_data(wr_data),
    .o_wr_strb(),

    .o_rd_en(),
    .o_rd_addr(rd_addr),
    .i_rd_data(rd_data),

    `AXIL_CONNECT(s_axil, s_axil)
);

// write {{{

assign o_start_p = wr_en & (wr_addr == CTRL) & wr_data[0];

always_ff @(posedge clk or negedge rst_n) begin
    if (~rst_n) begin
        o_a_addr <= '0;
        o_b_addr <= '0;
        o_c_addr <= '0;
    end else if (wr_en) begin
        case (wr_addr)
            A_ADDR: o_a_addr <= ADDR_WIDTH'(wr_data);
            B_ADDR: o_b_addr <= ADDR_WIDTH'(wr_data);
            C_ADDR: o_c_addr <= ADDR_WIDTH'(wr_data);
            default: ;
        endcase
    end
end

// }}} write

// read {{{

always_comb begin
    case (rd_addr)
        STATUS: rd_data = AXIL_DATA_WIDTH'(i_busy);
        A_ADDR: rd_data = AXIL_DATA_WIDTH'(o_a_addr);
        B_ADDR: rd_data = AXIL_DATA_WIDTH'(o_b_addr);
        C_ADDR: rd_data = AXIL_DATA_WIDTH'(o_c_addr);
        default: rd_data = '0;
    endcase
end

// }}} read

`ifndef SYNTHESIS
assert_aw_aligned: assert property (
    @(posedge clk) disable iff (~rst_n)
    (s_axil_awvalid & s_axil_awready) |-> (s_axil_awaddr[1:0] == 2'b00)
) else $error("Unaligned CSR write: AWADDR=%h", s_axil_awaddr);

assert_ar_aligned: assert property (
    @(posedge clk) disable iff (~rst_n)
    (s_axil_arvalid & s_axil_arready) |-> (s_axil_araddr[1:0] == 2'b00)
) else $error("Unaligned CSR read: ARADDR=%h", s_axil_araddr);

assert_full_wstrb: assert property (
    @(posedge clk) disable iff (~rst_n)
    (s_axil_wvalid & s_axil_wready) |-> (s_axil_wstrb == '1)
) else $error("Partial CSR write: WSTRB=%b", s_axil_wstrb);
`endif

endmodule
