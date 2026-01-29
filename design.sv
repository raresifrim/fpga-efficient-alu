`timescale 1ns / 1ps
//4-bit ALU that supports the following operations: 
//ADD (0000), SUB(0011), AND(1100), OR(1110), XOR(0100)
//The above binary opcodes are compatible with the ALUMODE from the DSP slice in Xilinx FPGAs
module xilinx_alu4b#(
        parameter string FIRST_IN_CHAIN = "TRUE", //the position of the alu in a larger chain
        parameter string REGISTER_OUTPUT = "TRUE" //should we register the output?
    )(
        input logic        clk,
        (*direct_reset="true"*)input logic rst,
        input  logic [3:0] A,
        input  logic [3:0] B,
        input  logic       CI,
        input  logic [3:0] ALUMODE,
        output logic [3:0] S,
        output logic       CO
    );
 
  logic [3:0] O6, O5;
  logic [3:0] CarryOuts;
  logic [3:0] S_w;
 
  assign O5 = (~ALUMODE[2] & ~ALUMODE[1]) ? A & B :
              (~ALUMODE[2] &  ALUMODE[1]) ? A & ~B : '0;
  assign O6 = ( ALUMODE[3] &  ALUMODE[2] &  ALUMODE[1]) ? A | B : (
              ( ALUMODE[3] &  ALUMODE[2] & ~ALUMODE[1]) ? A & B : (
              (~ALUMODE[3] & ~ALUMODE[2] &  ALUMODE[1]) ? A ^~B : A ^ B)); 
  assign CO = CarryOuts[3];
 
  generate 
    if (FIRST_IN_CHAIN == "TRUE") begin
      CARRY4 CARRY4_inst (
        .CO(CarryOuts),         // 4-bit carry out
        .O(S_w),           // 4-bit carry chain XOR data out
        .CI('0),         // 1-bit carry cascade input
        .CYINIT(ALUMODE[0]),// ADD/SUB
        .DI(O5),         // 4-bit carry-MUX data in
        .S(O6)            // 4-bit carry-MUX select input
      );
    end
    else begin
      CARRY4 CARRY4_inst (
        .CO(CarryOuts),         // 4-bit carry out
        .O(S_w),           // 4-bit carry chain XOR data out
        .CI(CI),         // 1-bit carry cascade input
        .CYINIT('0),// ADD/SUB
        .DI(O5),         // 4-bit carry-MUX data in
        .S(O6)            // 4-bit carry-MUX select input
     );
    end
    
    if (REGISTER_OUTPUT == "TRUE") begin
      always_ff@(posedge clk)
        if(rst)
            S <= '0;
        else
            S <= S_w;
    end
  
    else 
      assign S = S_w;
  endgenerate

endmodule

//N-bit ALU made from a chain of 4-bit ALUs
module xilinx_aluNb#(
    parameter int N = 16,
    parameter string REGISTER_OUTPUT = "TRUE"
)(
    input logic clk,
    input logic rst,
    input logic [N-1:0] A,
    input logic [N-1:0] B,
    input  logic [3:0] ALUMODE,
    output logic [N-1:0] S
);

generate
    genvar i;
    logic [N/4:0] CARRY;
    assign CARRY[0] = '0;
    for (i=0;i<N/4;i++) begin
        localparam  string FIRST_IN_CHAIN = i == 0 ? "TRUE" : "FALSE";
        xilinx_alu4b #(
            .REGISTER_OUTPUT(REGISTER_OUTPUT),
            .FIRST_IN_CHAIN(FIRST_IN_CHAIN)
            ) alu4_inst(
            .clk(clk),
            .rst(rst),
            .A(A[i*4+3:i*4]),
            .B(B[i*4+3:i*4]),
            .ALUMODE(ALUMODE),
            .S(S[i*4+3:i*4]),
            .CI(CARRY[i]),
            .CO(CARRY[i+1])
        );
    end
endgenerate

endmodule
