module RISCprocessor_tb;

    // Testbench signals
    reg clk;
    reg Reset;
    reg [7:0] InpExtWorld1;
    reg [7:0] InpExtWorld2;
    reg [7:0] InpExtWorld3;
    reg [7:0] InpExtWorld4;
    wire [7:0] OutExtWorld1;
    wire [7:0] OutExtWorld2;
    wire [7:0] OutExtWorld3;
    wire [7:0] OutExtWorld4;

    // Clock generation parameters
    parameter CLOCK_PERIOD = 10; // 10ns = 100MHz
    parameter CYCLES_PER_INSTRUCTION = 5; // T0-T4

    // Instantiate the Unit Under Test (UUT)
    RISCprocessor uut (
        .clk(clk),
        .Reset(Reset),
        .InpExtWorld1(InpExtWorld1),
        .InpExtWorld2(InpExtWorld2),
        .InpExtWorld3(InpExtWorld3),
        .InpExtWorld4(InpExtWorld4),
        .OutExtWorld1(OutExtWorld1),
        .OutExtWorld2(OutExtWorld2),
        .OutExtWorld3(OutExtWorld3),
        .OutExtWorld4(OutExtWorld4)
    );

    // Internal probes for debugging
    wire T0, T1, T2, T3, T4;
    wire [7:0] PC;
    wire [24:0] Instruction;
    wire [4:0] Opcode;
    wire [3:0] Destin, Source1, Source2;
    wire [7:0] Imm;
    wire Zflag, Cflag;
    wire [7:0] ALUResult;
    wire [7:0] RegData1, RegData2;
    wire PCenable, RegFileWrite, RegFileRead, SRAMRead, SRAMWrite;

    // Access register file for verification
    wire [7:0] reg0, reg1, reg2, reg3, reg4, reg5, reg6, reg7;
    wire [7:0] reg8, reg9, reg10, reg11, reg12, reg13, reg14, reg15;

    // Debug signal mapping
    assign T0 = uut.timing_generator.T0;
    assign T1 = uut.timing_generator.T1;
    assign T2 = uut.timing_generator.T2;
    assign T3 = uut.timing_generator.T3;
    assign T4 = uut.timing_generator.T4;
    assign PC = uut.program_counter.PC;
    assign Instruction = uut.instruction_memory.Dataout;
    assign Opcode = uut.Opcode;
    assign Destin = uut.Destin;
    assign Source1 = uut.Source1;
    assign Source2 = uut.Source2;
    assign Imm = uut.Imm;
    assign Zflag = uut.Zflag;
    assign Cflag = uut.Cflag;
    assign ALUResult = uut.ALUResult;
    assign RegData1 = uut.RegData1;
    assign RegData2 = uut.RegData2;
    assign PCenable = uut.PCenable;
    assign RegFileWrite = uut.RegFileWrite;
    assign RegFileRead = uut.RegFileRead;
    assign SRAMRead = uut.SRAMRead;
    assign SRAMWrite = uut.SRAMWrite;

    // Register file mapping
    assign reg0 = uut.register_file.reg_out[0];
    assign reg1 = uut.register_file.reg_out[1];
    assign reg2 = uut.register_file.reg_out[2];
    assign reg3 = uut.register_file.reg_out[3];
    assign reg4 = uut.register_file.reg_out[4];
    assign reg5 = uut.register_file.reg_out[5];
    assign reg6 = uut.register_file.reg_out[6];
    assign reg7 = uut.register_file.reg_out[7];
    assign reg8 = uut.register_file.reg_out[8];
    assign reg9 = uut.register_file.reg_out[9];
    assign reg10 = uut.register_file.reg_out[10];
    assign reg11 = uut.register_file.reg_out[11];
    assign reg12 = uut.register_file.reg_out[12];
    assign reg13 = uut.register_file.reg_out[13];
    assign reg14 = uut.register_file.reg_out[14];
    assign reg15 = uut.register_file.reg_out[15];

    // Clock generation
    always begin
        clk = 0;
        #(CLOCK_PERIOD/2);
        clk = 1;
        #(CLOCK_PERIOD/2);
    end

    // Debug display on every clock
    always @(posedge clk) begin
        $display("Time: %t, PC: %d, T: %b%b%b%b%b, Opcode: %b, Destin: %b", 
                 $time, PC, T0, T1, T2, T3, T4, Opcode, Destin);

        if (T4) begin
            $display("RegEn: PCen=%b, RegWrite=%b, RegRead=%b, SRAMRead=%b, SRAMWrite=%b", 
                     PCenable, RegFileWrite, RegFileRead, SRAMRead, SRAMWrite);
            $display("Regs: R1=%d, R2=%d, R3=%d, R4=%d, R5=%d, R6=%d, R7=%d, R8=%d, R9=%h, R10=%d, R11=%d, R12=%d, R13=%d",
                     reg1, reg2, reg3, reg4, reg5, reg6, reg7, reg8, reg9, reg10, reg11, reg12, reg13);
        end

        if (OutExtWorld1 != 0 || OutExtWorld2 != 0 || OutExtWorld3 != 0 || OutExtWorld4 != 0)
            $display("OUT: Port1=%h, Port2=%h, Port3=%h, Port4=%h", 
                     OutExtWorld1, OutExtWorld2, OutExtWorld3, OutExtWorld4);
    end

    // Test scenario
    initial begin
        Reset = 1;
        InpExtWorld1 = 8'h00;
        InpExtWorld2 = 8'h00;
        InpExtWorld3 = 8'h00;
        InpExtWorld4 = 8'h00;

        $display("*** Starting RISC processor test ***");

        #(CLOCK_PERIOD*5);
        Reset = 0;
        $display("Reset released. Program execution starting...");

        #(CLOCK_PERIOD*10);
        InpExtWorld1 = 8'hAA; // example input

        #(CLOCK_PERIOD*CYCLES_PER_INSTRUCTION*40); // simulate for 40 instructions

        $display("\n*** Test Results Summary ***");

if (reg1 == 10)  $display("PASS: R1 = %d (Expected: 10)", reg1);
else             $display("FAIL: R1 = %d (Expected: 10)", reg1);

if (reg2 == 5)   $display("PASS: R2 = %d (Expected: 5)", reg2);
else             $display("FAIL: R2 = %d (Expected: 5)", reg2);

if (reg3 == 15)  $display("PASS: R3 = %d (Expected: 15) - ADD test", reg3);
else             $display("FAIL: R3 = %d (Expected: 15) - ADD test", reg3);

if (reg4 == 0)   $display("PASS: R4 = %d (Expected: 0) - AND test", reg4);
else             $display("FAIL: R4 = %d (Expected: 0) - AND test", reg4);

if (reg5 == 15)  $display("PASS: R5 = %d (Expected: 15) - OR test", reg5);
else             $display("FAIL: R5 = %d (Expected: 15) - OR test", reg5);

if (reg6 == 15)  $display("PASS: R6 = %d (Expected: 15) - XOR test", reg6);
else             $display("FAIL: R6 = %d (Expected: 15) - XOR test", reg6);

if (reg7 == 5)   $display("PASS: R7 = %d (Expected: 5) - SUB test", reg7);
else             $display("FAIL: R7 = %d (Expected: 5) - SUB test", reg7);

if (reg8 == 10)  $display("PASS: R8 = %d (Expected: 10) - LOAD test", reg8);
else             $display("FAIL: R8 = %d (Expected: 10) - LOAD test", reg8);

if (reg9 == 8'hF8) 
    $display("PASS: R9 = 0x%h (Expected: 0xF8) - MOVI test", reg9);
else 
    $display("FAIL: R9 = 0x%h (Expected: 0xF8) - MOVI test", reg9);

if (reg10 == 10)  
    $display("PASS: R10 = %d (Expected: 10) - PUSH/POP test", reg10);
else             
    $display("FAIL: R10 = %d (Expected: 10) - PUSH/POP test", reg10);
        $display("\n*** Test completed ***");
        $finish;
    end

    // VCD dump for waveform
    initial begin
        $dumpfile("RISCprocessor_tb.vcd");
        $dumpvars(0, RISCprocessor_tb);
    end

endmodule

