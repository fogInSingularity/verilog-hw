module stall #(
    parameter DW = 16,
    parameter STALL = 2
) (
    input  logic clk,
    input  logic rst_n,

    input  logic [DW-1 : 0] i_data,
    output logic [DW-1 : 0] o_data
);

generate
    if (STALL == 0) begin : gen__bypass
        assign o_data = i_data;
    end else if (STALL == 1) begin : gen_ministall
        logic [DW-1 : 0] stall_ff;

        always @(posedge clk or negedge rst_n) begin
            stall_ff <= (!rst_n) ? '0 : i_data;
        end

        assign o_data = stall_ff;
    end else begin : gen__stall
        logic [STALL-1 : 0][DW-1 : 0] stall_ff;

        always @(posedge clk or negedge rst_n) begin
            stall_ff <= (!rst_n) ? '0 : {stall_ff[STALL-2 : 0], i_data};
        end

        assign o_data = stall_ff[STALL-1];
    end
endgenerate

endmodule
