module sa_vr_wrapper #(
    parameter DW = 16,
    parameter PE_SIZE = 4,

    parameter WIDTH = DW * PE_SIZE
) (
    input  logic clk,
    input  logic rst_n,

    input  logic [WIDTH-1 : 0] i_a,
    input  logic i_a_vld,
    output logic o_a_rdy,

    input  logic [WIDTH-1 : 0] i_b,
    input  logic i_b_vld,
    output logic o_b_rdy,

    output logic [WIDTH-1 : 0] o_c,
    output logic o_c_vld,
    input  logic i_c_rdy
);

localparam AB_FIFO_DEPTH = PE_SIZE;
localparam C_FIFO_DEPTH  = 3 * PE_SIZE - 1;
localparam CREDIT_WIDTH = $clog2(C_FIFO_DEPTH + 1);

logic mul_vld;

logic [WIDTH-1 : 0] a_data;
logic a_vld;
logic a_rdy;

assign a_rdy = mul_vld;

fifo #(
    .DW(WIDTH),
    .DEPTH(AB_FIFO_DEPTH)
) a_fifo (
    .clk(clk),
    .rst_n(rst_n),

    .i_data(i_a),
    .i_vld(i_a_vld),
    .o_rdy(o_a_rdy),

    .o_data(a_data),
    .o_vld(a_vld),
    .i_rdy(a_rdy)
);

logic [WIDTH-1 : 0] b_data;
logic b_vld;
logic b_rdy;

assign b_rdy = mul_vld;

fifo #(
    .DW(WIDTH),
    .DEPTH(AB_FIFO_DEPTH)
) b_fifo (
    .clk(clk),
    .rst_n(rst_n),

    .i_data(i_b),
    .i_vld(i_b_vld),
    .o_rdy(o_b_rdy),

    .o_data(b_data),
    .o_vld(b_vld),
    .i_rdy(b_rdy)
);

logic [WIDTH-1 : 0] c_data;
logic c_vld;
logic c_rdy;
logic c_hs;
logic c_credit;
logic [CREDIT_WIDTH-1 : 0] credits;

logic [DW-1 : 0] a_mat [PE_SIZE-1 : 0];
logic [DW-1 : 0] b_mat [PE_SIZE-1 : 0];
logic [DW-1 : 0] c_mat [PE_SIZE-1 : 0];

generate
    for (genvar i = 0; i < PE_SIZE; i++) begin : gen__repack
        localparam LSB = i * DW;
        localparam MSB = (i + 1) * DW - 1;

        assign a_mat[i] = a_data[MSB : LSB];
        assign b_mat[i] = b_data[MSB : LSB];
        assign c_data[MSB : LSB] = c_mat[i];
    end
endgenerate

// Каждая пара векторов A и B резервирует место для одной строки C.
assign c_hs = o_c_vld & i_c_rdy;
assign c_credit = (credits != '0) | c_hs;
assign mul_vld = a_vld & b_vld & c_credit;

always_ff @(posedge clk or negedge rst_n) begin
    if (~rst_n) credits <= CREDIT_WIDTH'(C_FIFO_DEPTH);
    else if (mul_vld & ~c_hs) credits <= credits - 1'b1;
    else if (c_hs & ~mul_vld) credits <= credits + 1'b1;
end

sa_core #(
    .DW(DW),
    .PE_SIZE(PE_SIZE)
) core (
    .clk(clk),
    .rst_n(rst_n),

    .i_a(a_mat),
    .i_a_vld(mul_vld),

    .i_b(b_mat),
    .i_b_vld(mul_vld),

    .o_c(c_mat),
    .o_c_vld(c_vld)
);

fifo #(
    .DW(WIDTH),
    .DEPTH(C_FIFO_DEPTH)
) c_fifo (
    .clk(clk),
    .rst_n(rst_n),

    .i_data(c_data),
    .i_vld(c_vld),
    .o_rdy(c_rdy),

    .o_data(o_c),
    .o_vld(o_c_vld),
    .i_rdy(i_c_rdy)
);

`ifndef SYNTHESIS
assert_c_ready_on_valid: assert property (
    @(posedge clk) disable iff (~rst_n)
    c_vld |-> c_rdy
) else $error("Output FIFO overflow");
`endif

endmodule
