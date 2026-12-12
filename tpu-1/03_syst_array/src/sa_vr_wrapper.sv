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
        // FIXME:
        assign a_mat[] = i_a[];
        assign b_mat[] = i_b[];
        assign o_c[] = c_mat[];
    end
endgenerate

// FIXME: хуйня которая генерирует vld
logic mul_vld;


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
    .o_c_vld(),

    .i_unload()
);

// FIXME: хуйня которая генерирует vld и vld-rdy
// FIXME: хуйня которая генерирует unload

endmodule
