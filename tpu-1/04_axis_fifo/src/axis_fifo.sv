module axis_fifo #(
    parameter DEPTH = 4,

    parameter DATA_WIDTH = 64,
    parameter DATA_BYTES = DATA_WIDTH / 8,
    parameter ID_WIDTH   = 8,
    parameter DEST_WIDTH = 8,
    parameter USER_WIDTH = 1
) (
    input  logic clk,
    input  logic rst_n,

/// s_axis {{{
    input  logic [DATA_WIDTH-1 : 0] s_axis_tdata,
    input  logic                    s_axis_tvalid,
    output logic                    s_axis_tready,

    input  logic [DATA_BYTES-1 : 0] s_axis_tkeep,
    input  logic [DATA_BYTES-1 : 0] s_axis_tstrb,
    input  logic                    s_axis_tlast,
    input  logic [ID_WIDTH-1 : 0]   s_axis_tid,
    input  logic [DEST_WIDTH-1 : 0] s_axis_tdest,
    input  logic [USER_WIDTH-1 : 0] s_axis_tuser,
/// }}} s_axis

/// m_axis {{{
    output logic [DATA_WIDTH-1 : 0] m_axis_tdata,
    output logic                    m_axis_tvalid,
    input  logic                    m_axis_tready,

    output logic [DATA_BYTES-1 : 0] m_axis_tkeep,
    output logic [DATA_BYTES-1 : 0] m_axis_tstrb,
    output logic                    m_axis_tlast,
    output logic [ID_WIDTH-1 : 0]   m_axis_tid,
    output logic [DEST_WIDTH-1 : 0] m_axis_tdest,
    output logic [USER_WIDTH-1 : 0] m_axis_tuser
/// }}} m_axis
);

localparam FIFO_WIDTH = DATA_WIDTH + 2 * DATA_BYTES + 1 + ID_WIDTH + DEST_WIDTH + USER_WIDTH;

logic [FIFO_WIDTH-1 : 0] fifo_in;
logic [FIFO_WIDTH-1 : 0] fifo_out;

assign fifo_in = {
    s_axis_tdata, s_axis_tkeep, s_axis_tstrb, s_axis_tlast,
    s_axis_tid, s_axis_tdest, s_axis_tuser
};

assign {
    m_axis_tdata, m_axis_tkeep, m_axis_tstrb, m_axis_tlast,
    m_axis_tid, m_axis_tdest, m_axis_tuser
} = fifo_out;

fifo #(
    .DW(FIFO_WIDTH),
    .DEPTH(DEPTH)
) fifo_inst (
    .clk(clk),
    .rst_n(rst_n),

    .i_data(fifo_in),
    .i_vld(s_axis_tvalid),
    .o_rdy(s_axis_tready),

    .o_data(fifo_out),
    .o_vld(m_axis_tvalid),
    .i_rdy(m_axis_tready)
);

endmodule
