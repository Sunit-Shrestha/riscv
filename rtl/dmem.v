module dmem #(
    parameter WORDS = 4096
)(
    input  wire        clk,
    input  wire        mem_write,
    input  wire [2:0]  funct3,
    input  wire [31:0] addr,
    input  wire [31:0] wdata,
    output reg  [31:0] rdata
);
    reg [31:0] mem [0:WORDS-1];
    wire [11:0] wa  = addr[13:2];
    wire [1:0]  off = addr[1:0];

    integer k;
    initial for (k = 0; k < WORDS; k = k + 1) mem[k] = 32'b0;

    reg [31:0] word;
    always @(*) begin
        word = mem[wa];
        case (funct3)
            3'b000:
                case (off)
                    2'd0: rdata = {{24{word[7]}},  word[7:0]};
                    2'd1: rdata = {{24{word[15]}}, word[15:8]};
                    2'd2: rdata = {{24{word[23]}}, word[23:16]};
                    2'd3: rdata = {{24{word[31]}}, word[31:24]};
                endcase
            3'b001:
                rdata = off[1] ? {{16{word[31]}}, word[31:16]}
                               : {{16{word[15]}}, word[15:0]};
            3'b010: rdata = word;
            3'b100:
                case (off)
                    2'd0: rdata = {24'b0, word[7:0]};
                    2'd1: rdata = {24'b0, word[15:8]};
                    2'd2: rdata = {24'b0, word[23:16]};
                    2'd3: rdata = {24'b0, word[31:24]};
                endcase
            3'b101:
                rdata = off[1] ? {16'b0, word[31:16]}
                               : {16'b0, word[15:0]};
            default: rdata = word;
        endcase
    end

    reg [31:0] w;
    always @(posedge clk) begin
        if (mem_write) begin
            w = mem[wa];
            case (funct3)
                3'b000:
                    case (off)
                        2'd0: w[7:0]   = wdata[7:0];
                        2'd1: w[15:8]  = wdata[7:0];
                        2'd2: w[23:16] = wdata[7:0];
                        2'd3: w[31:24] = wdata[7:0];
                    endcase
                3'b001:
                    if (off[1]) w[31:16] = wdata[15:0];
                    else        w[15:0]  = wdata[15:0];
                3'b010: w = wdata;
                default: w = wdata;
            endcase
            mem[wa] <= w;
        end
    end
endmodule
