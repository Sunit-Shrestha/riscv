module imem #(
    parameter INIT_FILE = "prog.hex",
    parameter WORDS      = 1024
)(
    input  wire [31:0] addr,
    output wire [31:0] inst
);
    reg [31:0] mem [0:WORDS-1];

    initial begin
        if (INIT_FILE != "") $readmemh(INIT_FILE, mem);
    end

    assign inst = mem[addr[11:2]];
endmodule
