// =============================================================================
// Module: DataMemory
// Project: MiniMIPS MultiCycle Datapath
// Description: 256x32-bit data memory (RAM), byte-addressed
//              Supports word (LW/SW) and byte (LB/SB) access
// =============================================================================

module DataMemory (
    input  wire        clk,
    input  wire        MemWrite,     // Write enable
    input  wire        MemRead,      // Read enable
    input  wire [31:0] Address,      // Byte address
    input  wire [31:0] WriteData,    // Data to write
    input  wire [1:0]  MemWidth,     // 00=byte, 01=halfword, 10=word
    output reg  [31:0] ReadData      // Data read
);

    reg [31:0] mem [0:255];  // 256 words = 1KB
    integer i;

    initial begin
        for (i = 0; i < 256; i = i + 1)
            mem[i] = 32'h0;
    end

    // Synchronous write
    always @(posedge clk) begin
        if (MemWrite) begin
            case (MemWidth)
                2'b10: mem[Address[9:2]] <= WriteData; // Word
                2'b01: begin // Halfword
                    if (Address[1])
                        mem[Address[9:2]][31:16] <= WriteData[15:0];
                    else
                        mem[Address[9:2]][15:0]  <= WriteData[15:0];
                end
                2'b00: begin // Byte
                    case (Address[1:0])
                        2'b00: mem[Address[9:2]][7:0]   <= WriteData[7:0];
                        2'b01: mem[Address[9:2]][15:8]  <= WriteData[7:0];
                        2'b10: mem[Address[9:2]][23:16] <= WriteData[7:0];
                        2'b11: mem[Address[9:2]][31:24] <= WriteData[7:0];
                    endcase
                end
                default: mem[Address[9:2]] <= WriteData;
            endcase
        end
    end

    // Asynchronous read
    always @(*) begin
        if (MemRead) begin
            case (MemWidth)
                2'b10: ReadData = mem[Address[9:2]]; // Word
                2'b01: begin // Halfword (sign-extended)
                    if (Address[1])
                        ReadData = {{16{mem[Address[9:2]][31]}}, mem[Address[9:2]][31:16]};
                    else
                        ReadData = {{16{mem[Address[9:2]][15]}}, mem[Address[9:2]][15:0]};
                end
                2'b00: begin // Byte (sign-extended)
                    case (Address[1:0])
                        2'b00: ReadData = {{24{mem[Address[9:2]][7]}},  mem[Address[9:2]][7:0]};
                        2'b01: ReadData = {{24{mem[Address[9:2]][15]}}, mem[Address[9:2]][15:8]};
                        2'b10: ReadData = {{24{mem[Address[9:2]][23]}}, mem[Address[9:2]][23:16]};
                        2'b11: ReadData = {{24{mem[Address[9:2]][31]}}, mem[Address[9:2]][31:24]};
                        default: ReadData = 32'h0;
                    endcase
                end
                default: ReadData = mem[Address[9:2]];
            endcase
        end else begin
            ReadData = 32'h0;
        end
    end

endmodule
