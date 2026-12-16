module sa_core #(
    parameter DW = 16,
    parameter PE_SIZE = 4
) (
    input  logic clk,
    input  logic rst_n,

    input  logic [DW-1 : 0] i_a [PE_SIZE-1 : 0],
    input  logic i_a_vld,

    input  logic [DW-1 : 0] i_b [PE_SIZE-1 : 0],
    input  logic i_b_vld,

    output logic [DW-1 : 0] o_c [PE_SIZE-1 : 0],
    output logic o_c_vld
);

// NOTE: Выставление b_vld и a_vld должно быть согласовано, иначе получится
// что матрица A - продвигается, а матрица B - нет
// Эта логика должна быть вне этого модуля

localparam STRIDE = PE_SIZE + 1;
localparam CNTW = (PE_SIZE > 1) ? $clog2(PE_SIZE) : 1;
localparam LAST = CNTW'(PE_SIZE - 1);
localparam C_START = 2 * PE_SIZE - 1;
localparam C_END = C_START + PE_SIZE - 1;

//                         row           col
logic [DW-1 : 0] a_mat     [STRIDE-1 : 0][STRIDE-1 : 0];
logic            a_mat_vld [STRIDE-1 : 0][STRIDE-1 : 0];

logic [DW-1 : 0] b_mat     [STRIDE-1 : 0][STRIDE-1 : 0];
logic            b_mat_vld [STRIDE-1 : 0][STRIDE-1 : 0];

logic [DW-1 : 0] c_mat [STRIDE-1 : 0][PE_SIZE-1 : 0];
logic            shift [PE_SIZE-1 : 0][PE_SIZE-1 : 0];

logic [CNTW-1 : 0] cnt;
logic [C_END : 0] last;
logic [C_END : 1] last_ff;

assign last[0] = i_a_vld & i_b_vld & (cnt == LAST);
assign last[C_END : 1] = last_ff;

always_ff @(posedge clk or negedge rst_n) begin
    if (~rst_n) cnt <= '0;
    else if (i_a_vld & i_b_vld)
        cnt <= last[0] ? '0 : cnt + 1'b1;
end

always_ff @(posedge clk or negedge rst_n) begin
    if (~rst_n) last_ff <= '0;
    else last_ff <= last[C_END-1 : 0];
end

assign o_c_vld = |last[C_END : C_START];

generate
    for (genvar i = 0; i < PE_SIZE; i++) begin : gen__pe_connect_inputs
        stall #(
            .DW(DW),
            .STALL(i)
        ) a_mat_stall (
            .clk(clk),
            .rst_n(rst_n),

            .i_data(i_a[i]),
            .o_data(a_mat[i][0])
        );

        stall #(
            .DW(1),
            .STALL(i)
        ) a_mat_vld_stall (
            .clk(clk),
            .rst_n(rst_n),

            .i_data(i_a_vld),
            .o_data(a_mat_vld[i][0])
        );

        stall #(
            .DW(DW),
            .STALL(i)
        ) b_mat_stall (
            .clk(clk),
            .rst_n(rst_n),

            .i_data(i_b[i]),
            .o_data(b_mat[0][i])
        );

        stall #(
            .DW(1),
            .STALL(i)
        ) b_mat_vld_stall (
            .clk(clk),
            .rst_n(rst_n),

            .i_data(i_b_vld),
            .o_data(b_mat_vld[0][i])
        );

        assign c_mat[0][i] = '0;

        stall #(
            .DW(DW),
            .STALL(PE_SIZE - 1 - i)
        ) c_mat_stall (
            .clk(clk),
            .rst_n(rst_n),

            .i_data(c_mat[PE_SIZE][i]),
            .o_data(o_c[i])
        );
    end
endgenerate

generate
    for (genvar i = 0; i < PE_SIZE; i++) begin : gen__pe_array_i
        for (genvar j = 0; j < PE_SIZE; j++) begin : gen__pe_array_j
            if (i == 0) begin : gen__no_shift
                assign shift[i][j] = 1'b0;
            end else begin : gen__shift
                localparam START = PE_SIZE + j;
                assign shift[i][j] = |last[START + i - 1 : START];
            end

            pe #(
                .DW(DW)
            ) pe_inst (
                .clk(clk),
                .rst_n(rst_n),

                .i_a    (a_mat    [i][j]    ),
                .o_a    (a_mat    [i][j + 1]),
                .i_a_vld(a_mat_vld[i][j]    ),
                .o_a_vld(a_mat_vld[i][j + 1]),

                .i_b    (b_mat    [i]    [j]),
                .o_b    (b_mat    [i + 1][j]),
                .i_b_vld(b_mat_vld[i]    [j]),
                .o_b_vld(b_mat_vld[i + 1][j]),

                .i_c    (c_mat[i]    [j]),
                .o_c    (c_mat[i + 1][j]),
                .i_last (last[i + j]),
                .i_shift(shift[i][j])
            );
        end
    end
endgenerate

endmodule

