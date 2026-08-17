`include "defines.vh"
module riscv_top (
    input  wire        clk,
    input  wire        rst,
    output wire [31:0] dbg_pc,
    output wire [31:0] dbg_inst
);
    wire [31:0] if_pc;
    wire [31:0] if_inst;
    wire [31:0] if_pc_plus4 = if_pc + 32'd4;
    reg  [31:0] pc_next;

    pc   u_pc   (.clk(clk), .rst(rst), .pc_next(pc_next), .pc(if_pc));
    imem u_imem (.addr(if_pc), .inst(if_inst));

    assign dbg_pc   = if_pc;
    assign dbg_inst = if_inst;

    wire [6:0] id_opcode   = if_inst[6:0];
    wire [2:0] id_funct3   = if_inst[14:12];
    wire       id_funct7b5 = if_inst[30];
    wire [4:0] id_rs1      = if_inst[19:15];
    wire [4:0] id_rs2      = if_inst[24:20];
    wire [4:0] id_rd       = if_inst[11:7];

    wire       reg_write;
    wire [2:0] imm_src;
    wire [1:0] alu_src_a_sel;
    wire       alu_src_b_sel;
    wire       mem_write;
    wire [1:0] result_src;
    wire       branch, jump, jalr;
    wire [1:0] alu_op;

    main_decoder u_dec (
        .opcode(id_opcode), .reg_write(reg_write), .imm_src(imm_src),
        .alu_src_a(alu_src_a_sel), .alu_src_b(alu_src_b_sel),
        .mem_write(mem_write), .result_src(result_src),
        .branch(branch), .jump(jump), .jalr(jalr), .alu_op(alu_op)
    );

    wire [3:0] alu_control;
    alu_ctrl u_actl (
        .alu_op(alu_op), .funct3(id_funct3), .funct7b5(id_funct7b5),
        .opb5(id_opcode[5]), .alu_ctrl(alu_control)
    );

    wire [31:0] id_rs1_val, id_rs2_val;
    wire [31:0] wb_data;
    regfile u_rf (
        .clk(clk), .we(reg_write),
        .ra1(id_rs1), .ra2(id_rs2), .wa(id_rd), .wd(wb_data),
        .rd1(id_rs1_val), .rd2(id_rs2_val)
    );

    wire [31:0] id_imm;
    imm_gen u_imm (.inst(if_inst), .imm_src(imm_src), .imm(id_imm));

    reg [31:0] ex_src_a;
    always @(*) begin
        case (alu_src_a_sel)
            `SRCA_REG:  ex_src_a = id_rs1_val;
            `SRCA_PC:   ex_src_a = if_pc;
            `SRCA_ZERO: ex_src_a = 32'b0;
            default:    ex_src_a = id_rs1_val;
        endcase
    end
    wire [31:0] ex_src_b = alu_src_b_sel ? id_imm : id_rs2_val;

    wire [31:0] ex_alu_result;
    wire        ex_zero;
    alu u_alu (.a(ex_src_a), .b(ex_src_b), .ctrl(alu_control),
               .y(ex_alu_result), .zero(ex_zero));

    wire ex_branch_taken;
    branch_cmp u_bc (.a(id_rs1_val), .b(id_rs2_val),
                     .funct3(id_funct3), .taken(ex_branch_taken));

    wire [31:0] ex_pc_target = jalr ? (ex_alu_result & ~32'h1)
                                    : (if_pc + id_imm);
    wire        ex_pc_src    = jump | (branch & ex_branch_taken);

    wire [31:0] mem_rdata;
    dmem u_dmem (
        .clk(clk), .mem_write(mem_write), .funct3(id_funct3),
        .addr(ex_alu_result), .wdata(id_rs2_val), .rdata(mem_rdata)
    );

    reg [31:0] wb_mux;
    always @(*) begin
        case (result_src)
            `RES_ALU: wb_mux = ex_alu_result;
            `RES_MEM: wb_mux = mem_rdata;
            `RES_PC4: wb_mux = if_pc_plus4;
            default:  wb_mux = ex_alu_result;
        endcase
    end
    assign wb_data = wb_mux;

    always @(*) begin
        pc_next = ex_pc_src ? ex_pc_target : if_pc_plus4;
    end
endmodule
