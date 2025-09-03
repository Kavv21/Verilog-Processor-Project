 25-bit RISC Processor

This repository contains the implementation of a 25-bit RISC processor designed in SystemVerilog.  
The processor follows a five-stage architecture with Instruction Fetch (IF), Instruction Decode (ID), Execute (EX), Memory Access (MEM), and Write Back (WB).


 Project Overview

- 25-bit RISC processor with a five-stage non-pipelined architecture.  
- Implements instruction fetch, decode, execute, memory access, and write-back stages.  
- Designed to improve operating frequency and throughput by leveraging pipelining principles.  
- Includes an instruction memory file (`.mem`) to define the instruction set.  
- Verified through a SystemVerilog testbench.  
- Project presentation included in `docs/`.


Functionality of Processor

Supported instructions include:

- Logic & Arithmetic:  
  AND, OR, EXOR, ADD, ANDI, ORI, EXORI  

- Data Transfer & Control:  
  ADDI, MOV, MOVI, Load, Store, JMP, JMPZ  

- Branching & Stack Operations:  
  JMPNZ, JMPC, JMNPC, PUSH, POP, IN, OUT  

- Indirect Addressing & Shifts:  
  Load Indirect, Store Indirect, SUB, Shift Right, Shift Left, JMPZ PC Relative, JMPNZ PC Relative  



Modules of Processor

 Component        
 eightbitRegwithLoad          
 RegisterFile
 InstMEM       
 SRAM                          
 Stack             
 ALU                           
 TimingGen                   
 ProgCounter                  
 INport                       
 OUTport                       
 ControlLogic      



