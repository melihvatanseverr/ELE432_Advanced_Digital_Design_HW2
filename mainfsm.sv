module mainfsm(
    input  logic       clk,
    input  logic       reset,
    input  logic [6:0] op,
    input  logic       zero,
    output logic [1:0] ALUSrcA,
    output logic [1:0] ALUSrcB,
    output logic [1:0] ResultSrc,
    output logic       AdrSrc,
    output logic [1:0] ALUOp,
    output logic       IRWrite,
    output logic       PCWrite,
    output logic       RegWrite,
    output logic       MemWrite
);

typedef enum logic [3:0] {
    S0_FETCH    = 4'd0,
    S1_DECODE   = 4'd1,
    S2_MEMADR   = 4'd2,
    S3_MEMREAD  = 4'd3,
    S4_MEMWB    = 4'd4,
    S5_MEMWRITE = 4'd5,
    S6_EXECUTER = 4'd6,
    S7_ALUWB    = 4'd7,
    S8_EXECUTEI = 4'd8,
    S9_JAL_EXEC = 4'd9,
    S10_JAL_WB  = 4'd10,
    S11_BEQ     = 4'd11
} statetype;

statetype state, nextstate;
logic Branch;
logic PCUpdate;

always_ff @(posedge clk or posedge reset) begin
    if (reset)
        state <= S0_FETCH;
    else
        state <= nextstate;
end

always_comb begin
    case (state)
        S0_FETCH:    nextstate = S1_DECODE;

        S1_DECODE: begin
            case (op)
                7'b0000011: nextstate = S2_MEMADR;
                7'b0100011: nextstate = S2_MEMADR;
                7'b0110011: nextstate = S6_EXECUTER;
                7'b0010011: nextstate = S8_EXECUTEI;
                7'b1101111: nextstate = S9_JAL_EXEC;
                7'b1100011: nextstate = S11_BEQ;
                default:    nextstate = S0_FETCH;
            endcase
        end

        S2_MEMADR: begin
            case (op)
                7'b0000011: nextstate = S3_MEMREAD;
                7'b0100011: nextstate = S5_MEMWRITE;
                default:    nextstate = S0_FETCH;
            endcase
        end

        S3_MEMREAD:   nextstate = S4_MEMWB;
        S4_MEMWB:     nextstate = S0_FETCH;
        S5_MEMWRITE:  nextstate = S0_FETCH;
        S6_EXECUTER:  nextstate = S7_ALUWB;
        S7_ALUWB:     nextstate = S0_FETCH;
        S8_EXECUTEI:  nextstate = S7_ALUWB;
        S9_JAL_EXEC:  nextstate = S10_JAL_WB;
        S10_JAL_WB:   nextstate = S0_FETCH;
        S11_BEQ:      nextstate = S0_FETCH;

        default:      nextstate = S0_FETCH;
    endcase
end

always_comb begin
    ALUSrcA   = 2'b00;
    ALUSrcB   = 2'b00;
    ResultSrc = 2'b00;
    AdrSrc    = 1'b0;
    ALUOp     = 2'b00;
    IRWrite   = 1'b0;
    RegWrite  = 1'b0;
    MemWrite  = 1'b0;
    Branch    = 1'b0;
    PCUpdate  = 1'b0;

    case (state)
        S0_FETCH: begin
            AdrSrc    = 1'b0;
            IRWrite   = 1'b1;
            ALUSrcA   = 2'b00;
            ALUSrcB   = 2'b10;
            ALUOp     = 2'b00;
            ResultSrc = 2'b10;
            PCUpdate  = 1'b1;
        end

        S1_DECODE: begin
            ALUSrcA = 2'b01;
            ALUSrcB = 2'b01;
            ALUOp   = 2'b00;
        end

        S2_MEMADR: begin
            ALUSrcA = 2'b10;
            ALUSrcB = 2'b01;
            ALUOp   = 2'b00;
        end

        S3_MEMREAD: begin
            ResultSrc = 2'b00;
            AdrSrc    = 1'b1;
        end

        S4_MEMWB: begin
            ResultSrc = 2'b01;
            RegWrite  = 1'b1;
        end

        S5_MEMWRITE: begin
            ResultSrc = 2'b00;
            AdrSrc    = 1'b1;
            MemWrite  = 1'b1;
        end

        S6_EXECUTER: begin
            ALUSrcA = 2'b10;
            ALUSrcB = 2'b00;
            ALUOp   = 2'b10;
        end

        S7_ALUWB: begin
            ResultSrc = 2'b00;
            RegWrite  = 1'b1;
        end

        S8_EXECUTEI: begin
            ALUSrcA = 2'b10;
            ALUSrcB = 2'b01;
            ALUOp   = 2'b10;
        end

        S9_JAL_EXEC: begin
            ALUSrcA  = 2'b01;
            ALUSrcB  = 2'b10;
            ALUOp    = 2'b00;
            PCUpdate = 1'b1;
        end

        S10_JAL_WB: begin
            ResultSrc = 2'b00;
            RegWrite  = 1'b1;
        end

        S11_BEQ: begin
            ALUSrcA = 2'b10;
            ALUSrcB = 2'b00;
            ALUOp   = 2'b01;
            Branch  = 1'b1;
        end
    endcase
end

always_comb begin
    PCWrite = PCUpdate | (Branch & zero);
end

endmodule