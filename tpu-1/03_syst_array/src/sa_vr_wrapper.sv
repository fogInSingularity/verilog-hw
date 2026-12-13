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

logic [DW-1 : 0] a_mat [PE_SIZE-1 : 0];
logic [DW-1 : 0] b_mat [PE_SIZE-1 : 0];
logic [DW-1 : 0] c_mat [PE_SIZE-1 : 0];

generate
    for (genvar i = 0; i < PE_SIZE; i++) begin : gen__repack
        localparam LSB = i * DW;
        localparam MSB = (i + 1) * DW - 1;

        assign a_mat[i] = i_a[MSB : LSB];
        assign b_mat[i] = i_b[MSB : LSB];
        assign o_c[MSB : LSB] = c_mat[i];
    end
endgenerate

logic core_rdy;

logic mul_vld;
assign mul_vld = i_a_vld & i_b_vld & core_rdy;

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
    .o_c_vld(o_c_vld),

    .i_unload()
);

assign o_a_rdy = mul_vld;
assign o_b_rdy = mul_vld;

`ifndef SYNTHESIS
assert_c_ready_on_valid: assert property (
    @(posedge clk) disable iff (~rst_n)
    o_c_vld |-> i_c_rdy
) else $error("i_c_rdy is low during unload");
`endif

endmodule
