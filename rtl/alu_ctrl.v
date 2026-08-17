`include "defines.vh"
module alu_ctrl (
    input  wire [1:0] alu_op,
    input  wire [2:0] funct3,
    input  wire       funct7b5,
    input  wire       opb5,
    output reg  [3:0] alu_ctrl
);
    always @(*) begin
        case (alu_op)
            `ALUOP_ADD: alu_ctrl = `ALU_ADD;
            `ALUOP_SUB: alu_ctrl = `ALU_SUB;
            default: begin
                case (funct3)
                    3'b000: alu_ctrl = (opb5 & funct7b5) ? `ALU_SUB : `ALU_ADD;
                    3'b001: alu_ctrl = `ALU_SLL;
                    3'b010: alu_ctrl = `ALU_SLT;
                    3'b011: alu_ctrl = `ALU_SLTU;
                    3'b100: alu_ctrl = `ALU_XOR;
                    3'b101: alu_ctrl = funct7b5 ? `ALU_SRA : `ALU_SRL;
                    3'b110: alu_ctrl = `ALU_OR;
                    3'b111: alu_ctrl = `ALU_AND;
                    default: alu_ctrl = `ALU_ADD;
                endcase
            end
        endcase
    end
endmodule
