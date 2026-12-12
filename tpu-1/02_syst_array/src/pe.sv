module pe #(
    parameter DW = 16
) (
    input  logic clk,
    input  logic rst_n,

    input  logic [DW-1 : 0] i_a,
    output logic [DW-1 : 0] o_a,
    input  logic i_a_vld,
    output logic o_a_vld,

    input  logic [DW-1 : 0] i_b,
    output logic [DW-1 : 0] o_b,
    input  logic i_b_vld,
    output logic o_b_vld,

    input  logic [DW-1 : 0] i_c,
    output logic [DW-1 : 0] o_c,
    input  logic i_unload
);


logic unload_ff;

always @(posedge clk or negedge rst_n) begin
    unload_ff <= (!rst_n) ? '0 : i_unload;
end

logic [DW-1 : 0] accum_ff;

always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) accum_ff <= '0;
    else if (i_a_vld & i_b_vld) accum_ff <= accum_ff + i_a * i_b;
    else if (unload_ff) accum_ff <= '0;
end


logic [DW-1 : 0] c_ff;

always @(posedge clk or negedge rst_n) begin
    c_ff <= (!rst_n) ? '0 : i_c;
end

assign o_c = i_unload ? accum_ff : c_ff;


logic [DW-1 : 0] a_ff;
logic a_vld_ff;
logic [DW-1 : 0] b_ff;
logic b_vld_ff;

always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        a_ff <= '0;
        a_vld_ff <= '0;

        b_ff <= '0;
        b_vld_ff <= '0;
    end else begin
        a_ff <= i_a;
        a_vld_ff <= i_a_vld;

        b_ff <= i_b;
        b_vld_ff <= i_b_vld;
    end
end

assign o_a = a_ff;
assign o_a_vld = a_vld_ff;
assign o_b = b_ff;
assign o_b_vld = b_vld_ff;


endmodule

