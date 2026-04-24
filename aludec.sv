module aludec(
    input  logic       opb5,
    input  logic [2:0] funct3,
    input  logic       funct7b5,
    input  logic [1:0] ALUOp,
    output logic [2:0] ALUControl
);

logic RtypeSub;

always_comb begin
    RtypeSub = funct7b5 & opb5;

    case (ALUOp)

        2'b00: ALUControl = 3'b010;

        2'b01: ALUControl = 3'b110;

        default: begin
            case (funct3)

                3'b000: begin
                    if (RtypeSub)
                        ALUControl = 3'b110;
                    else
                        ALUControl = 3'b010;
                end

                3'b010: ALUControl = 3'b111;

                3'b110: ALUControl = 3'b001;

                3'b111: ALUControl = 3'b000;

                default: ALUControl = 3'b010;

            endcase
        end

    endcase
end

endmodule