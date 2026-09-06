// =============================================================================
// Module: RegisterFile
// Project: MiniMIPS MultiCycle Datapath
// Description: 32x32-bit register file with 2 read ports, 1 write port
//              Register $0 is hardwired to zero
// =============================================================================

module RegisterFile (
    input  wire        clk,
    input  wire        reset,
    input  wire        RegWrite,    // Write enable
    input  wire [4:0]  ReadReg1,    // Read register 1 address
    input  wire [4:0]  ReadReg2,    // Read register 2 address
    input  wire [4:0]  WriteReg,    // Write register address
    input  wire [31:0] WriteData,   // Data to write
    output wire [31:0] ReadData1,   // Read data 1
    output wire [31:0] ReadData2    // Read data 2

);


    reg [31:0] registers [0:31];
    integer i;

    // Synchronous write, asynchronous read
    // Register $0 always reads as zero
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            for (i = 0; i < 32; i = i + 1)
                registers[i] <= 32'h0;
        end else if (RegWrite && WriteReg != 5'b00000) begin
            registers[WriteReg] <= WriteData;
        end
    end

    assign ReadData1 = (ReadReg1 == 5'b00000) ? 32'h0 : registers[ReadReg1];
    assign ReadData2 = (ReadReg2 == 5'b00000) ? 32'h0 : registers[ReadReg2];

endmodule

