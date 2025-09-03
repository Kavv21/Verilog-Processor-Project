`timescale 1ns/1ps

module RISCprocessor(
    input clk,
    input Reset,
    input [7:0] InpExtWorld1,
    input [7:0] InpExtWorld2,
    input [7:0] InpExtWorld3,
    input [7:0] InpExtWorld4,
    output [7:0] OutExtWorld1,
    output [7:0] OutExtWorld2,
    output [7:0] OutExtWorld3,
    output [7:0] OutExtWorld4
);

    // Internal signals and wires
    wire T0, T1, T2, T3, T4;                      
    wire [7:0] PC, PC_D2;                         
    wire [24:0] Instruction;                      
    wire [4:0] Opcode;                            
    wire [3:0] Destin, Source1, Source2;          
    wire [7:0] Imm;                               
    
    wire PCenable, PCupdate;                      
    wire InstRead;                                 
    wire RegFileRead, RegFileWrite;               
    wire SRAMRead, SRAMWrite;                     
    wire StackRead, StackWrite;                   
    wire ALUSave, ZflagSave, CflagSave;           
    wire INportRead, OUTportWrite;                
    
    wire Zflag, Cflag;                            
    wire [7:0] RegData1, RegData2;                
    wire [7:0] ALUResult;                         
    wire [7:0] SRAMData, StackData, INportData;   
    
    wire [7:0] DataBus;                           

    // Timing Generator
    TimingGen timing_generator(
        .clk(clk),
        .reset(Reset),
        .T0(T0),
        .T1(T1),
        .T2(T2),
        .T3(T3),
        .T4(T4)
    );
    
    // Program Counter
    ProgramCounter program_counter(
        .clk(clk),
        .Reset(Reset),
        .PCenable(PCenable),
        .PCupdate(PCupdate),
        .CAddress(Imm),      
        .PC(PC),
        .PC_D2(PC_D2)
    );
    
    // Instruction Memory
    InstMEM instruction_memory(
        .clk(clk),
        .Reset(Reset),
        .Address(PC),
        .InstRead(InstRead),
        .Dataout(Instruction),
        .Opcode(Opcode),
        .Destin(Destin),
        .Source1(Source1),
        .Source2(Source2),
        .Imm(Imm)
    );
    
    // Register File
    RegisterFile register_file(
        .clk(clk),
        .Reset(Reset),
        .RegFileRead(RegFileRead),
        .RegFileWrite(RegFileWrite),
        .Datain(DataBus),
        .Source1(Source1),
        .Source2(Source2),
        .Destin(Destin),
        .Dataout1(RegData1),
        .Dataout2(RegData2)
    );
    
    // ALU
    ALU arithmetic_logic_unit(
        .clk(clk),
        .Reset(Reset),
        .Imm(Imm),
        .Operand1(RegData1),
        .Operand2(RegData2),
        .Opcode(Opcode),
        .ALUSave(ALUSave),
        .ZflagSave(ZflagSave),
        .CflagSave(CflagSave),
        .Zflag(Zflag),
        .Cflag(Cflag),
        .ALUout(ALUResult)
    );
    
    // Data Memory (SRAM)
    SRAM data_memory(
        .clk(clk),
        .reset(Reset),
        .Address(RegData2),     
        .SRAMRead(SRAMRead),
        .SRAMWrite(SRAMWrite),
        .Datain(RegData1),     
        .Dataout(SRAMData)
    );
    
    // Stack Memory
    Stack stack_memory(
        .clk(clk),
        .reset(Reset),
        .StackRead(StackRead),
        .StackWrite(StackWrite),
        .Datain(RegData1),     
        .Dataout(StackData)
    );
    
    // Input Port
    INport input_port(
        .clk(clk),
        .rst(Reset),
        .INportRead(INportRead),
        .InpExtWorld1(InpExtWorld1),
        .InpExtWorld2(InpExtWorld2),
        .InpExtWorld3(InpExtWorld3),
        .InpExtWorld4(InpExtWorld4),
        .Dataout(INportData)
    );
    
    // Output Port
    OUTport output_port(
        .clk(clk),
        .Reset(Reset),
        .Address(RegData2),     
        .Datain(RegData1),      
        .OUTportWrite(OUTportWrite),
        .OutExtWorld1(OutExtWorld1),
        .OutExtWorld2(OutExtWorld2),
        .OutExtWorld3(OutExtWorld3),
        .OutExtWorld4(OutExtWorld4)
    );
    
    // Control Logic with fixed interface
    ControlLogic control_logic(
        .clk(clk),
        .Reset(Reset),
        .T0(T0),
        .T1(T1),
        .T2(T2),
        .T3(T3),
        .T4(T4),
        .Zflag(Zflag),
        .Cflag(Cflag),
        .Opcode(Opcode),
        .PCenable(PCenable),
        .PCupdate(PCupdate),
        .InstRead(InstRead),
        .SRAMRead(SRAMRead),
        .SRAMWrite(SRAMWrite),
        .StackRead(StackRead),
        .StackWrite(StackWrite),
        .ALUSave(ALUSave),
        .ZflagSave(ZflagSave), 
        .CflagSave(CflagSave),
        .INportRead(INportRead),
        .OUTportWrite(OUTportWrite),
        .RegFileRead(RegFileRead),
        .RegFileWrite(RegFileWrite)
    );
    
    reg [7:0] DataBus_mux;

always @(*) begin
    
    DataBus_mux = 8'b0;
    
    case (Opcode)
        5'b01010: 
            DataBus_mux = Imm;
            
        5'b01000: // ADDI instruction 
            DataBus_mux = ALUResult;
            
        5'b01011: // LOAD instruction
            DataBus_mux = SRAMData;
            
        5'b10011: // POP instruction
            DataBus_mux = StackData;
            
        5'b10000: // INPUT instruction
            DataBus_mux = INportData;
            
        5'b11001: // SHIFT RIGHT instruction
            DataBus_mux = ALUResult;
            
        5'b11010: // SHIFT LEFT instruction
            DataBus_mux = ALUResult;
            
        5'b11000: // SUB instruction
            DataBus_mux = ALUResult;
            
        default: begin
            if (Opcode[4:3] == 2'b00) // ALU operations
                DataBus_mux = ALUResult;
            else if (Opcode[4:3] == 2'b10 && Opcode[2:1] == 2'b00) // Jump-and-link
                DataBus_mux = PC_D2;
            else
                DataBus_mux = 8'b0;
        end
    endcase
end


assign DataBus = DataBus_mux;

endmodule



//-------------------------- ALU Components --------------------------
module MUX32to1_8bit (
    input [4:0] sel,       
    input [7:0] in0, in1, in2, in3, in4, in5, in6, in7, 
                in8, in9, in10, in11, in12, in13, in14, in15, 
                in16, in17, in18, in19, in20, in21, in22, in23, 
                in24, in25, in26, in27, in28, in29, in30, in31,
    output reg [7:0] out   
);

    always @(*) begin
        case (sel)
            5'b00000: out = in0;
            5'b00001: out = in1;
            5'b00010: out = in2;
            5'b00011: out = in3;
            5'b00100: out = in4;
            5'b00101: out = in5;
            5'b00110: out = in6;
            5'b00111: out = in7;
            5'b01000: out = in8;
            5'b01001: out = in9;
            5'b01010: out = in10;
            5'b01011: out = in11;
            5'b01100: out = in12;
            5'b01101: out = in13;
            5'b01110: out = in14;
            5'b01111: out = in15;
            5'b10000: out = in16;
            5'b10001: out = in17;
            5'b10010: out = in18;
            5'b10011: out = in19;
            5'b10100: out = in20;
            5'b10101: out = in21;
            5'b10110: out = in22;
            5'b10111: out = in23;
            5'b11000: out = in24;
            5'b11001: out = in25;
            5'b11010: out = in26;
            5'b11011: out = in27;
            5'b11100: out = in28;
            5'b11101: out = in29;
            5'b11110: out = in30;
            5'b11111: out = in31;
            default: out = 8'b00000000;  
        endcase
    end
endmodule

module MUX32to1_1bit (
    input [4:0] sel,       
    input in0, in1, in2, in3, in4, in5, in6, in7, in8, in9, in10, in11, in12, in13, in14, in15, in16, in17, in18, in19, in20, in21, in22, in23, in24, in25, in26, in27, in28, in29, in30, in31,
    output reg out   
);

    always @(*) begin
        case (sel)
            5'b00000: out = in0;
            5'b00001: out = in1;
            5'b00010: out = in2;
            5'b00011: out = in3;
            5'b00100: out = in4;
            5'b00101: out = in5;
            5'b00110: out = in6;
            5'b00111: out = in7;
            5'b01000: out = in8;
            5'b01001: out = in9;
            5'b01010: out = in10;
            5'b01011: out = in11;
            5'b01100: out = in12;
            5'b01101: out = in13;
            5'b01110: out = in14;
            5'b01111: out = in15;
            5'b10000: out = in16;
            5'b10001: out = in17;
            5'b10010: out = in18;
            5'b10011: out = in19;
            5'b10100: out = in20;
            5'b10101: out = in21;
            5'b10110: out = in22;
            5'b10111: out = in23;
            5'b11000: out = in24;
            5'b11001: out = in25;
            5'b11010: out = in26;
            5'b11011: out = in27;
            5'b11100: out = in28;
            5'b11101: out = in29;
            5'b11110: out = in30;
            5'b11111: out = in31;
            default: out = 1'b0;  
        endcase
    end
endmodule

module AdderSubtractor (
    input [7:0] A, B,
    input cin,
    output reg [7:0] sum,
    output reg cout
);
    always @(*) begin
        {cout, sum} = A + B + cin;
    end
endmodule



module and_gate_8bit (
    input [7:0] A,
    input [7:0] B,
    output [7:0] out
);
    
    assign out = A & B;
    
endmodule

module or_gate_8bit (
    input [7:0] A,
    input [7:0] B,
    output [7:0] out
);
    
    assign out = A | B;
    
endmodule

module xor_gate_8bit (
    input [7:0] A,
    input [7:0] B,
    output [7:0] out
);
    
    assign out = A ^ B;
    
endmodule

module ShiftLeft (
    input [7:0] A,   
    input [7:0] B, 
    output [7:0] out   
);
      
    assign out = A << B[2:0]; 
endmodule

module ShiftRight (
    input [7:0] A,   
    input [7:0] B, 
    output [7:0] out   
);
      
    assign out = A >> B[2:0]; 
endmodule

module NOR_Bit_Gate (
    input [7:0] A,     
    output out          
);

    assign out = ~(A[0] | A[1] | A[2] | A[3] | A[4] | A[5] | A[6] | A[7]);

endmodule

module Modified_AdderSubtractor (
    input [4:0] sel,       
    input [7:0] A,     
    input [7:0] B,     
    input in0, in1, in2, in3, in4, in5, in6, in7, 
                in8, in9, in10, in11, in12, in13, in14, in15, 
                in16, in17, in18, in19, in20, in21, in22, in23, 
                in24, in25, in26, in27, in28, in29, in30, in31,
    output [7:0] sum,      
    output cout               
);
    
    wire mux_out;
    wire [7:0] xor_out;
    
    MUX32to1_1bit mux (
        .sel(sel),
        .in0(in0), .in1(in1), .in2(in2), .in3(in3), .in4(in4), .in5(in5), .in6(in6), .in7(in7),
        .in8(in8), .in9(in9), .in10(in10), .in11(in11), .in12(in12), .in13(in13), .in14(in14), .in15(in15),
        .in16(in16), .in17(in17), .in18(in18), .in19(in19), .in20(in20), .in21(in21), .in22(in22), .in23(in23),
        .in24(in24), .in25(in25), .in26(in26), .in27(in27), .in28(in28), .in29(in29), .in30(in30), .in31(in31),
        .out(mux_out)
    );
  
    reg [7:0] mux_out1;
    always @(*) begin
        if (mux_out == 1'b0)
            mux_out1 = 8'b00000000;
        else
            mux_out1 = 8'b11111111;
    end

    xor_gate_8bit xor_gate (
        .A(mux_out1),
        .B(B),
        .out(xor_out)
    );
    
   AdderSubtractor adder_sub (
    .A(A),
    .B(xor_out),
    .cin(mux_out),
    .sum(sum),
    .cout(cout)
);
    
endmodule

//-------------------------- ALU --------------------------
module ALU (
    input clk, Reset,
    input [7:0] Imm, Operand1, Operand2,
    input [4:0] Opcode,
    input ALUSave, ZflagSave, CflagSave,
    output reg Zflag, Cflag,
    output reg [7:0] ALUout
);

    wire [7:0] sum, and_out, or_out, xor_out, shl_out, shr_out;
    wire [7:0] ans_sel;
    wire cout, zflag_wire, c_sel;

    
    Modified_AdderSubtractor addSub (
        .sel(Opcode), 
        .A(Operand1), .B(Operand2),
        .in0(1'b0), .in1(1'b0), .in2(1'b0), .in3(1'b0), .in4(1'b0), .in5(1'b0), .in6(1'b0), .in7(1'b0),
        .in8(1'b0), .in9(1'b0), .in10(1'b0), .in11(1'b0), .in12(1'b0), .in13(1'b0), .in14(1'b0), .in15(1'b0),
        .in16(1'b0), .in17(1'b0), .in18(1'b0), .in19(1'b0), .in20(1'b0), .in21(1'b0), .in22(1'b0), .in23(1'b0),
        .in24(1'b1), .in25(1'b0), .in26(1'b0), .in27(Imm[7]), .in28(Imm[7]), .in29(1'b0), .in30(1'b0), .in31(1'b0),
        .sum(sum),
        .cout(cout)
    );
  
   
    and_gate_8bit and_gate (.A(Operand1), .B(Operand2), .out(and_out));
    or_gate_8bit or_gate (.A(Operand1), .B(Operand2), .out(or_out));
    xor_gate_8bit xor_gate (.A(Operand1), .B(Operand2), .out(xor_out));
    ShiftLeft shl (.A(Operand1), .B(Operand2), .out(shl_out));
    ShiftRight shr (.A(Operand1), .B(Operand2), .out(shr_out));
    
    
    wire [7:0] addi_result;
    assign addi_result = Operand1 + Imm;
    
   
    MUX32to1_8bit mux1 (
        .sel(Opcode),
        .in0(sum), .in1(and_out), .in2(or_out), .in3(xor_out),
        .in4(sum), .in5(and_out),
        .in6(or_out), .in7(xor_out), .in8(addi_result), .in9(sum), .in10(sum),
        .in11(8'b0), .in12(sum), .in13(8'b0), .in14(8'b0), .in15(8'b0),
        .in16(8'b0), .in17(8'b0), .in18(sum), .in19(8'b0), .in20(8'b0),
        .in21(sum), .in22(8'b0), .in23(sum), .in24(sum), .in25(shr_out),
        .in26(shl_out), .in27(sum), .in28(sum), .in29(8'b0), .in30(8'b0), .in31(8'b0),
        .out(ans_sel)
    );
    
    
    MUX32to1_1bit mux2 (
        .sel(Opcode),
        .in0(1'b0), .in1(1'b0), .in2(1'b0), .in3(1'b0),
        .in4(cout), .in5(1'b0),
        .in6(1'b0), .in7(1'b0), .in8(cout), .in9(1'b0), .in10(1'b0),
        .in11(1'b0), .in12(1'b0), .in13(1'b0), .in14(1'b0), .in15(1'b0),
        .in16(1'b0), .in17(1'b0), .in18(1'b0), .in19(1'b0), .in20(1'b0),
        .in21(1'b0), .in22(1'b0), .in23(1'b0), .in24(cout), .in25(Operand1[0]),
        .in26(Operand1[7]), .in27(1'b0), .in28(1'b0), .in29(1'b0), .in30(1'b0), .in31(1'b0),
        .out(c_sel)
    );

   
    always @(posedge clk or posedge Reset) begin
        if (Reset)
            ALUout <= 8'b00000000;
        else if (ALUSave)
            ALUout <= ans_sel;
    end
    
    
    always @(posedge clk or posedge Reset) begin
        if (Reset)
            Cflag <= 1'b0;
        else if (CflagSave)
            Cflag <= c_sel;
    end
    
    
    NOR_Bit_Gate nor_gate (.A(ans_sel), .out(zflag_wire));
    
    always @(posedge clk or posedge Reset) begin
        if (Reset)
            Zflag <= 1'b0;
        else if (ZflagSave)
            Zflag <= zflag_wire;
    end

endmodule
//------------------ 8-bit Register with Load --------------------------
module eightbitRegwithLoad(clk, Datain, Rst, L, Dataout);
input clk, L, Rst;
input [7:0] Datain;
output reg [7:0] Dataout;

wire [7:0] Y;

assign Y = (L == 1'b1)? Datain: Dataout; 

//////////with synchronous reset//////////////
always @(posedge clk)
	begin
			if(Rst == 1'b1)
				Dataout<=8'b0000_0000;
			else
				Dataout<=Y;
	end
endmodule

//-------------------------- 5-to-1 Multiplexer for 8-bit data -------------
module MUX5to1_8bit(
    input [4:0] sel,
    input [7:0] in0, in1, in2, in3, in4,
    output reg [7:0] out
);
    always @(*) begin
        case (sel)
            5'b00001: out = in1;  
            5'b00010: out = in2;  
            5'b00100: out = in3;  
            5'b01000: out = in4;  
            default: out = in0;   
        endcase
    end
endmodule


//-------------------------- Decoder 4-to-16 with Enable -------------------
module Decoder4to16_withE(
    input [3:0] A,
    input E,
    output reg [15:0] D
);
    always @(*) begin
        if (E) begin
            case (A)
                4'b0000: D = 16'b0000000000000001;
                4'b0001: D = 16'b0000000000000010;
                4'b0010: D = 16'b0000000000000100;
                4'b0011: D = 16'b0000000000001000;
                4'b0100: D = 16'b0000000000010000;
                4'b0101: D = 16'b0000000000100000;
                4'b0110: D = 16'b0000000001000000;
                4'b0111: D = 16'b0000000010000000;
                4'b1000: D = 16'b0000000100000000;
                4'b1001: D = 16'b0000001000000000;
                4'b1010: D = 16'b0000010000000000;
                4'b1011: D = 16'b0000100000000000;
                4'b1100: D = 16'b0001000000000000;
                4'b1101: D = 16'b0010000000000000;
                4'b1110: D = 16'b0100000000000000;
                4'b1111: D = 16'b1000000000000000;
                default: D = 16'b0000000000000000;
            endcase
        end else begin
            D = 16'b0000000000000000;
        end
    end
endmodule

//-------------------------- Timing Generator --------------------------
module TimingGen (
    input wire clk,        
    input wire reset,      
    output reg T0, T1, T2, T3, T4 
);

    reg [2:0] counter;  
    
    always @(posedge clk or posedge reset) begin
        if (reset) 
            counter <= 3'b000;  
        else if (counter == 3'b100) 
            counter <= 3'b000;  
        else 
            counter <= counter + 1;
    end

    
    always @(*) begin
        {T0, T1, T2, T3, T4} = 5'b00000; 
        case (counter)
            3'b000: T0 = 1;
            3'b001: T1 = 1;
            3'b010: T2 = 1;
            3'b011: T3 = 1;
            3'b100: T4 = 1;
            default: {T0, T1, T2, T3, T4} = 5'b00000;
        endcase
    end

endmodule

//-------------------------- Program Counter --------------------------
module Adder (
    input [7:0] A, 
    input [7:0] B,
    output reg [7:0] result
);
    always @(*) begin
        result = A + B;
    end
endmodule

module MUX2to1_8bit (
    input sel,
    input [7:0] in0, in1,
    output reg [7:0] out
);
    always @(*) begin
        case (sel)
            1'b0: out = in0;
            1'b1: out = in1;
        endcase
    end
endmodule

module ProgramCounter (
    input clk,
    input Reset,
    input PCenable,
    input PCupdate,
    input [7:0] CAddress,
    output reg [7:0] PC,
    output reg [7:0] PC_D2
);
    wire [7:0] add_out, mux2_out;
    wire [7:0] increment_value = 8'b00000001;  
  
    Adder add (
        .A(PC), 
        .B(increment_value),     
        .result(add_out)
    );

    MUX2to1_8bit mux2 (
        .sel(PCupdate),
        .in0(add_out), 
        .in1(CAddress),
        .out(mux2_out)
    );

    always @(posedge clk or posedge Reset) begin
        if (Reset) begin
            PC <= 8'b0;  
            PC_D2 <= 8'b0;
        end
        else if (PCenable) begin
            PC <= mux2_out; 
            PC_D2 <= PC; 
        end
    end
endmodule

//-------------------------- INport --------------------------
module PriorityEncoder (
    input [7:0] InpExtWorld1,
    input [7:0] InpExtWorld2,
    input [7:0] InpExtWorld3,
    input [7:0] InpExtWorld4,
    output reg [1:0] Selectline
);
    always @(*) begin
        
        if (InpExtWorld1 != 8'b00000000)
            Selectline = 2'b00;
        else if (InpExtWorld2 != 8'b00000000)
            Selectline = 2'b01;
        else if (InpExtWorld3 != 8'b00000000)
            Selectline = 2'b10;
        else if (InpExtWorld4 != 8'b00000000)
            Selectline = 2'b11;
        else
            Selectline = 2'b00;    
    end
endmodule

module MUX4to1_8bit (
    input [7:0] in0, in1, in2, in3,
    input [1:0] sel,
    output reg [7:0] out
);
    always @(*) begin
        if (sel == 2'b00)
            out = in0;
        else if (sel == 2'b01)
            out = in1;
        else if (sel == 2'b10)
            out = in2;
        else if (sel == 2'b11)
            out = in3;
        else 
            out = 8'b00000000;
    end
endmodule

module INport (
    input clk,
    input rst,
    input INportRead,
    input [7:0] InpExtWorld1,
    input [7:0] InpExtWorld2,
    input [7:0] InpExtWorld3,
    input [7:0] InpExtWorld4,
    output reg [7:0] Dataout
);
    wire [1:0] Selectline;
    wire [7:0] mux_out;

    PriorityEncoder encoder_inst (      
        .InpExtWorld1(InpExtWorld1),
        .InpExtWorld2(InpExtWorld2),
        .InpExtWorld3(InpExtWorld3),
        .InpExtWorld4(InpExtWorld4),
        .Selectline(Selectline)
    );

    MUX4to1_8bit mux_inst ( 
        .in0(InpExtWorld1),
        .in1(InpExtWorld2),
        .in2(InpExtWorld3),
        .in3(InpExtWorld4),
        .sel(Selectline),
        .out(mux_out)
    );

    always @(posedge clk or posedge rst) begin
        if (rst)
            Dataout <= 8'b00000000;
        else if (INportRead)
            Dataout <= mux_out;
    end
endmodule

//-------------------------- OUTport --------------------------
module OUTport (
    input clk,                     
    input Reset,                   
    input [7:0] Address,           
    input [7:0] Datain,            
    input OUTportWrite,            
    output reg [7:0] OutExtWorld1, 
    output reg [7:0] OutExtWorld2, 
    output reg [7:0] OutExtWorld3, 
    output reg [7:0] OutExtWorld4  
);

   
   
    always @(posedge clk or posedge Reset) begin
        if (Reset) begin
            
            OutExtWorld1 <= 8'b00000000;
            OutExtWorld2 <= 8'b00000000;
            OutExtWorld3 <= 8'b00000000;
            OutExtWorld4 <= 8'b00000000;
        end 
        else if (OUTportWrite) begin
           
            case (Address)
                8'hF8: OutExtWorld1 <= Datain;  
                8'hF9: OutExtWorld2 <= Datain;  
                8'hFA: OutExtWorld3 <= Datain;  
                8'hFB: OutExtWorld4 <= Datain;  
                default: ; 
            endcase
        end
    end
endmodule

//-------------------------- Control Logic --------------------------

module MUX32to1_1bit_withE(
    input [4:0] sel,        
    input enable,           
    input [31:0] in,       
    output reg out          
);
    
    always @(*) begin
        if (enable) begin
            
            out = in[sel]; 
        end
        else begin
            out = 1'b0;  
        end
    end
endmodule


module ControlLogic(
    input clk, Reset,
    input T0, T1, T2, T3, T4,
    input Zflag, Cflag,
    input [4:0] Opcode,
    output PCenable, PCupdate, InstRead,
    output SRAMRead, SRAMWrite,
    output StackRead, StackWrite,
    output ALUSave, ZflagSave, CflagSave,
    output INportRead, OUTportWrite,
    output RegFileRead, RegFileWrite
);
  
    assign PCenable = T4;
    assign InstRead = T1;
    
   
    MUX32to1_1bit_withE MUX32to1_1bit_withE_inst_SRAM_W (
        .sel(Opcode),
        .enable(T3),
        .in(32'b00000000100000000001000000000000),  // Opcodes for SRAM write operations
        .out(SRAMWrite)
    );
    
    MUX32to1_1bit_withE MUX32to1_1bit_withE_inst_SRAM_R (
        .sel(Opcode),
        .enable(T3),
        .in(32'b00000000010000000000100000000000),  // Opcodes for SRAM read operations
        .out(SRAMRead)
    );
    
    MUX32to1_1bit_withE MUX32to1_1bit_withE_inst_RegFileRead (
        .sel(Opcode),
        .enable(T2),
        .in(32'b11111111111111111111111111111111),  // Almost all instructions need register read
        .out(RegFileRead)
    );
    
    MUX32to1_1bit_withE MUX32to1_1bit_withE_inst_RegFileWrite (
        .sel(Opcode),
        .enable(T4),
        .in(32'b00000111010110000000111111111110),  // Opcodes for register write operations
        .out(RegFileWrite)
    );
    
    MUX32to1_1bit_withE MUX32to1_1bit_withE_inst_ALUSave (
        .sel(Opcode),
        .enable(T3),
        .in(32'b00011111101001000001011111111110),  // Opcodes that need ALU save
        .out(ALUSave)
    );
    
    MUX32to1_1bit_withE MUX32to1_1bit_withE_inst_ZflagSave (
        .sel(Opcode),
        .enable(T3),
        .in(32'b00000111000000000000000111111110),  // Opcodes that need Z flag save
        .out(ZflagSave)
    );
    
    MUX32to1_1bit_withE MUX32to1_1bit_withE_inst_CflagSave (
        .sel(Opcode),
        .enable(T3),
        .in(32'b00000111000000000000000100010000),  // Opcodes that need C flag save
        .out(CflagSave)
    );
    
    MUX32to1_1bit_withE MUX32to1_1bit_withE_inst_StackWrite (
        .sel(Opcode),
        .enable(T3),
        .in(32'b00000000000001000000000000000000),  // Opcode for PUSH
        .out(StackWrite)
    );
    
    MUX32to1_1bit_withE MUX32to1_1bit_withE_inst_StackRead (
        .sel(Opcode),
        .enable(T3),
        .in(32'b00000000000010000000000000000000),  // Opcode for POP
        .out(StackRead)
    );
    
    MUX32to1_1bit_withE MUX32to1_1bit_withE_inst_INportRead (
        .sel(Opcode),
        .enable(T3),
        .in(32'b00000000000100000000000000000000),  // Opcode for INPUT
        .out(INportRead)
    );
    
    MUX32to1_1bit_withE MUX32to1_1bit_withE_inst_OUTportWrite (
        .sel(Opcode),
        .enable(T3),
        .in(32'b00000000001000000000000000000000),  // Opcode for OUTPUT
        .out(OUTportWrite)
    );
    
  
    wire [31:0] pc_update_in;
    assign pc_update_in = {1'b0, 1'b0, 1'b0, ~Zflag, Zflag, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 
                          1'b0, 1'b0, 1'b0, ~Cflag, Cflag, ~Zflag, Zflag, 1'b1, 1'b0, 1'b0, 
                          1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0};
                          
    MUX32to1_1bit_withE MUX32to1_1bit_withE_inst_PCupdate (
        .sel(Opcode),
        .enable(T3),
        .in(pc_update_in),
        .out(PCupdate)
    );
endmodule
//------------- 16-to-1 Multiplexer for 8-bit data --------------------
module MUX16to1_8bit(
    input [3:0] S,
    input [7:0] I0, I1, I2, I3, I4, I5, I6, I7, I8, I9, IA, IB, IC, ID, IE, IF,
    output reg [7:0] Y
);
    always @(*) begin
        case (S)
            4'b0000: Y = I0;
            4'b0001: Y = I1;
            4'b0010: Y = I2;
            4'b0011: Y = I3;
            4'b0100: Y = I4;
            4'b0101: Y = I5;
            4'b0110: Y = I6;
            4'b0111: Y = I7;
            4'b1000: Y = I8;
            4'b1001: Y = I9;
            4'b1010: Y = IA;
            4'b1011: Y = IB;
            4'b1100: Y = IC;
            4'b1101: Y = ID;
            4'b1110: Y = IE;
            4'b1111: Y = IF;
            default: Y = 8'b00000000;
        endcase
    end
endmodule

//-------------------------- Register File --------------------------
module RegisterFile(
    input clk,
    input Reset,
    input RegFileRead,
    input RegFileWrite,
    input [7:0] Datain,
    input [3:0] Source1,
    input [3:0] Source2,
    input [3:0] Destin,
    output [7:0] Dataout1,
    output [7:0] Dataout2
);

   
    wire [15:0] decoder_out;
    wire [7:0] reg_out [15:0]; 
    wire [7:0] mux1_out, mux2_out;
    
    // Decoder instance for write enable logic
    Decoder4to16_withE decoder(
        .A(Destin),
        .E(RegFileWrite),
        .D(decoder_out)
    );
    
    // 16 8-bit registers instances
    eightbitRegwithLoad reg0(
        .clk(clk),
        .Datain(Datain),
        .Rst(Reset),
        .L(decoder_out[0]),
        .Dataout(reg_out[0])
    );
    
    eightbitRegwithLoad reg1(
        .clk(clk),
        .Datain(Datain),
        .Rst(Reset),
        .L(decoder_out[1]),
        .Dataout(reg_out[1])
    );
    
    eightbitRegwithLoad reg2(
        .clk(clk),
        .Datain(Datain),
        .Rst(Reset),
        .L(decoder_out[2]),
        .Dataout(reg_out[2])
    );
    
    eightbitRegwithLoad reg3(
        .clk(clk),
        .Datain(Datain),
        .Rst(Reset),
        .L(decoder_out[3]),
        .Dataout(reg_out[3])
    );
    
    eightbitRegwithLoad reg4(
        .clk(clk),
        .Datain(Datain),
        .Rst(Reset),
        .L(decoder_out[4]),
        .Dataout(reg_out[4])
    );
    
    eightbitRegwithLoad reg5(
        .clk(clk),
        .Datain(Datain),
        .Rst(Reset),
        .L(decoder_out[5]),
        .Dataout(reg_out[5])
    );
    
    eightbitRegwithLoad reg6(
        .clk(clk),
        .Datain(Datain),
        .Rst(Reset),
        .L(decoder_out[6]),
        .Dataout(reg_out[6])
    );
    
    eightbitRegwithLoad reg7(
        .clk(clk),
        .Datain(Datain),
        .Rst(Reset),
        .L(decoder_out[7]),
        .Dataout(reg_out[7])
    );
    
    eightbitRegwithLoad reg8(
        .clk(clk),
        .Datain(Datain),
        .Rst(Reset),
        .L(decoder_out[8]),
        .Dataout(reg_out[8])
    );
    
    eightbitRegwithLoad reg9(
        .clk(clk),
        .Datain(Datain),
        .Rst(Reset),
        .L(decoder_out[9]),
        .Dataout(reg_out[9])
    );
    
    eightbitRegwithLoad reg10(
        .clk(clk),
        .Datain(Datain),
        .Rst(Reset),
        .L(decoder_out[10]),
        .Dataout(reg_out[10])
    );
    
    eightbitRegwithLoad reg11(
        .clk(clk),
        .Datain(Datain),
        .Rst(Reset),
        .L(decoder_out[11]),
        .Dataout(reg_out[11])
    );
    
    eightbitRegwithLoad reg12(
        .clk(clk),
        .Datain(Datain),
        .Rst(Reset),
        .L(decoder_out[12]),
        .Dataout(reg_out[12])
    );
    
    eightbitRegwithLoad reg13(
        .clk(clk),
        .Datain(Datain),
        .Rst(Reset),
        .L(decoder_out[13]),
        .Dataout(reg_out[13])
    );
    
    eightbitRegwithLoad reg14(
        .clk(clk),
        .Datain(Datain),
        .Rst(Reset),
        .L(decoder_out[14]),
        .Dataout(reg_out[14])
    );
    
    eightbitRegwithLoad reg15(
        .clk(clk),
        .Datain(Datain),
        .Rst(Reset),
        .L(decoder_out[15]),
        .Dataout(reg_out[15])
    );
    
    // Multiplexers for selecting output registers
    MUX16to1_8bit mux1(
        .I0(reg_out[0]),
        .I1(reg_out[1]),
        .I2(reg_out[2]),
        .I3(reg_out[3]),
        .I4(reg_out[4]),
        .I5(reg_out[5]),
        .I6(reg_out[6]),
        .I7(reg_out[7]),
        .I8(reg_out[8]),
        .I9(reg_out[9]),
        .IA(reg_out[10]),
        .IB(reg_out[11]),
        .IC(reg_out[12]),
        .ID(reg_out[13]),
        .IE(reg_out[14]),
        .IF(reg_out[15]),
        .S(Source1),
        .Y(mux1_out)
    );
    
    MUX16to1_8bit mux2(
        .I0(reg_out[0]),
        .I1(reg_out[1]),
        .I2(reg_out[2]),
        .I3(reg_out[3]),
        .I4(reg_out[4]),
        .I5(reg_out[5]),
        .I6(reg_out[6]),
        .I7(reg_out[7]),
        .I8(reg_out[8]),
        .I9(reg_out[9]),
        .IA(reg_out[10]),
        .IB(reg_out[11]),
        .IC(reg_out[12]),
        .ID(reg_out[13]),
        .IE(reg_out[14]),
        .IF(reg_out[15]),
        .S(Source2),
        .Y(mux2_out)
    );
    

    eightbitRegwithLoad outReg1(
        .clk(clk),
        .Datain(mux1_out),
        .Rst(Reset),
        .L(RegFileRead),
        .Dataout(Dataout1)
    );
    
    eightbitRegwithLoad outReg2(
        .clk(clk),
        .Datain(mux2_out),
        .Rst(Reset),
        .L(RegFileRead),
        .Dataout(Dataout2)
    );

endmodule

//-------------------------- Instruction Memory --------------------------
module InstMEM(
    input clk,
    input Reset,
    input [7:0] Address,
    input InstRead,
    output reg [24:0] Dataout,
    output [4:0] Opcode,
    output [3:0] Destin,
    output [3:0] Source1,
    output [3:0] Source2,
    output [7:0] Imm
);

    // Instruction memory 
    reg [24:0] instmemory [0:255];
    
    // Assign individual instruction fields
    assign Opcode = Dataout[24:20];
    assign Destin = Dataout[19:16];
    assign Source1 = Dataout[15:12];
    assign Source2 = Dataout[11:8];
    assign Imm = Dataout[7:0];
    
    
    initial begin
       
        integer i;
        for (i = 0; i < 256; i = i + 1) begin
            instmemory[i] = 25'b0;
        end
        
        // Load instructions from file
        $readmemb("instructions.mem", instmemory);
        
        
        Dataout = 25'b0;
        
        // display first few instructions for verification
        $display("Loaded instructions:");
        for (i = 0; i < 22; i = i + 1) begin
            $display("Instruction %d: %b", i, instmemory[i]);
        end
    end
    
    // Memory read operation
    always @(posedge clk) begin
        if (Reset) begin
            Dataout <= 25'b0;
        end
        else if (InstRead) begin
            Dataout <= instmemory[Address];
        end
    end

endmodule
//-------------------------- SRAM --------------------------
module SRAM (
    input wire clk,             
    input wire reset,          
    input wire [7:0] Address,   
    input wire SRAMRead,        
    input wire SRAMWrite,      
    input wire [7:0] Datain,    
    output reg [7:0] Dataout    
);
    // Declare 256 x 8-bit SRAM memory 
    reg [7:0] datamem [0:255];
    
    // Synchronous Write Operation
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            // Reset memory (initialize all locations to 0)
            integer i;
            for (i = 0; i < 256; i = i + 1) begin
                datamem[i] <= 8'b0;
            end
            Dataout <= 8'b0;  // Reset Dataout to 0
        end 
        else begin
            if (SRAMWrite) begin
                datamem[Address] <= Datain;  // Write data to memory
            end
            
            if (SRAMRead) begin
                Dataout <= datamem[Address];  // Read data from memory into output register
            end
        end
    end
endmodule

//-------------------------- Stack --------------------------
module Stack (
    input clk,
    input reset,
    input StackRead,
    input StackWrite,
    input [7:0] Datain,
    output [7:0] Dataout
);
    // Stack pointer register (points to next free location)
    reg [7:0] stack_pointer;
    
    // Current address for SRAM
    wire [7:0] stack_addr;
    
    // SRAM instance for stack storage
    SRAM stack_memory (
        .clk(clk),
        .reset(reset),
        .Address(stack_addr),
        .SRAMRead(StackRead),
        .SRAMWrite(StackWrite),
        .Datain(Datain),
        .Dataout(Dataout)
    );
    
    // For push operations: use current stack pointer
    // For pop operations: use stack_pointer - 1
    assign stack_addr = StackRead ? (stack_pointer - 8'h01) : stack_pointer;
    
    // Stack pointer control logic
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            stack_pointer <= 8'h00;  // Reset stack pointer to bottom of stack
        end
        else begin
            if (StackWrite) begin
                // Push: increment after write
                stack_pointer <= stack_pointer + 8'h01;
            end
            else if (StackRead && stack_pointer > 8'h00) begin
                // Pop: decrement after read
                stack_pointer <= stack_pointer - 8'h01;
            end
        end
    end
    
endmodule