`timescale 1ns/1ps
module tb_riscv;
    reg         clk;
    reg         rst;
    wire [31:0] pc;
    wire [31:0] inst;
    integer     cyc;

    riscv_top dut (
        .clk(clk), .rst(rst),
        .dbg_pc(pc), .dbg_inst(inst)
    );

    wire [31:0] reg_x00 = dut.u_rf.regs[0];
    wire [31:0] reg_x01 = dut.u_rf.regs[1];
    wire [31:0] reg_x02 = dut.u_rf.regs[2];
    wire [31:0] reg_x03 = dut.u_rf.regs[3];
    wire [31:0] reg_x04 = dut.u_rf.regs[4];
    wire [31:0] reg_x05 = dut.u_rf.regs[5];
    wire [31:0] reg_x06 = dut.u_rf.regs[6];
    wire [31:0] reg_x07 = dut.u_rf.regs[7];
    wire [31:0] reg_x08 = dut.u_rf.regs[8];
    wire [31:0] reg_x09 = dut.u_rf.regs[9];
    wire [31:0] reg_x10 = dut.u_rf.regs[10];
    wire [31:0] reg_x11 = dut.u_rf.regs[11];
    wire [31:0] reg_x12 = dut.u_rf.regs[12];
    wire [31:0] reg_x13 = dut.u_rf.regs[13];
    wire [31:0] reg_x14 = dut.u_rf.regs[14];
    wire [31:0] reg_x15 = dut.u_rf.regs[15];
    wire [31:0] reg_x16 = dut.u_rf.regs[16];
    wire [31:0] reg_x17 = dut.u_rf.regs[17];
    wire [31:0] reg_x18 = dut.u_rf.regs[18];
    wire [31:0] reg_x19 = dut.u_rf.regs[19];
    wire [31:0] reg_x20 = dut.u_rf.regs[20];
    wire [31:0] reg_x21 = dut.u_rf.regs[21];
    wire [31:0] reg_x22 = dut.u_rf.regs[22];
    wire [31:0] reg_x23 = dut.u_rf.regs[23];
    wire [31:0] reg_x24 = dut.u_rf.regs[24];
    wire [31:0] reg_x25 = dut.u_rf.regs[25];
    wire [31:0] reg_x26 = dut.u_rf.regs[26];
    wire [31:0] reg_x27 = dut.u_rf.regs[27];
    wire [31:0] reg_x28 = dut.u_rf.regs[28];
    wire [31:0] reg_x29 = dut.u_rf.regs[29];
    wire [31:0] reg_x30 = dut.u_rf.regs[30];
    wire [31:0] reg_x31 = dut.u_rf.regs[31];

    wire [31:0] dmem_word00 = dut.u_dmem.mem[0];

    initial clk = 1'b0;
    always #5 clk = ~clk;

    initial begin
        $dumpfile("waves.vcd");
        $dumpvars(0, tb_riscv);
        rst = 1'b1;
        cyc = 0;
        repeat (3) @(posedge clk);
        rst = 1'b0;
    end

    always @(posedge clk) if (!rst) begin
        cyc = cyc + 1;
        if (inst === 32'h0000_0073) begin
            $display("\n[TB] ECALL at PC=0x%08h after %0d cycles -> HALT", pc, cyc);
            dump_state;
            $finish;
        end
        if (cyc > 100000) begin
            $display("\n[TB] TIMEOUT after %0d cycles (no ECALL seen).", cyc);
            dump_state;
            $finish;
        end
    end

    task dump_state;
        begin
            $display("[TB] x1=%0d x2=%0d x3=%0d x4=%0d  mem[0]=%0d",
                     dut.u_rf.regs[1], dut.u_rf.regs[2], dut.u_rf.regs[3],
                     dut.u_rf.regs[4], dut.u_dmem.mem[0]);
            if (dut.u_rf.regs[3] === 32'd12 &&
                dut.u_rf.regs[4] === 32'd12 &&
                dut.u_dmem.mem[0] === 32'd12)
                $display("[TB] PASS");
            else
                $display("[TB] FAIL (expected x3 = x4 = mem[0] = 12)");
        end
    endtask
endmodule
