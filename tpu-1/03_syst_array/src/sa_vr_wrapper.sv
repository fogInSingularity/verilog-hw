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

localparam FIFO_DEPTH = PE_SIZE;

logic mul_vld;

logic [WIDTH-1 : 0] a_data;
logic a_vld;
logic a_rdy;

assign a_rdy = mul_vld;

fifo #(
    .DW(WIDTH),
    .DEPTH(FIFO_DEPTH)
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
    .DEPTH(FIFO_DEPTH)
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

localparam CNTW = $clog2(2 * PE_SIZE);
localparam LAST = CNTW'(PE_SIZE - 1);
localparam STALL = CNTW'(2 * (PE_SIZE - 1));

logic [CNTW-1 : 0] cnt;
logic core_rdy;
logic unload;

// FSM {{{

typedef enum logic [1:0] {
    LOAD, 
    MUL,
    DRAIN
} state_t;

state_t state;
state_t next_state;

assign core_rdy = (state == LOAD);
assign mul_vld = a_vld & b_vld & core_rdy;
assign unload = (state == MUL) & (next_state == DRAIN);

always_ff @(posedge clk or negedge rst_n) begin
    if (~rst_n) begin
        state <= LOAD;
    end else begin
        state <= next_state;
    end
end

always_comb begin
    next_state = state;

    case (state)
        LOAD:    if (mul_vld & (cnt == LAST)) 
                    next_state = MUL;
        MUL:     if (cnt == STALL) 
                    next_state = DRAIN;
        DRAIN:   if (o_c_vld & i_c_rdy & (cnt == LAST)) 
                    next_state = LOAD;
        default: next_state = LOAD;
    endcase
end

// FSM }}}

always_ff @(posedge clk or negedge rst_n) begin
    if (~rst_n) begin
        cnt <= '0;
    end else if (state != next_state) begin
        cnt <= '0;
    end else begin
        case (state)
            LOAD:    if (mul_vld) cnt <= cnt + 1'b1;
            MUL:     cnt <= cnt + 1'b1;
            DRAIN:   if (o_c_vld & i_c_rdy) cnt <= cnt + 1'b1;
            default: cnt <= '0;
        endcase
    end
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
    .o_c_vld(c_vld),

    .i_unload(unload)
);

// NOTE: После unload ядро выдаёт PE_SIZE строк подряд без пауз
fifo #(
    .DW(WIDTH),
    .DEPTH(FIFO_DEPTH)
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
) else $error("Output FIFO overflow during unload");
`endif

endmodule
