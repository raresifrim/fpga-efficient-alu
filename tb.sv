
module xilinx_alu4b_tb();
    
    typedef enum bit[3:0] {ADD_OP=4'b0000, SUB_OP=4'b0011, AND_OP=4'b1100, OR_OP=4'b1110, XOR_OP=4'b0100} alu_mode_t;
    
    logic clk, rst; //not needed for this testbench
    logic [3:0] A;
    logic [3:0] B;
    alu_mode_t ALUMODE;
    logic [3:0] S;
    logic       CO;
    logic       CI = 1'b0;
    
    xilinx_alu4b#(.REGISTER_OUTPUT("FALSE")) alu_inst(.*);
    
    logic [3:0] gold_s;
    logic gold_co;
    
    always@(ALUMODE, A, B) begin
        if(ALUMODE == ADD_OP)
          {gold_co,gold_s} = A+B;
        if(ALUMODE == SUB_OP)
          {gold_co,gold_s} = A-B;
        if(ALUMODE == AND_OP) begin
          gold_co = '0; gold_s = A&B;
        end
        if(ALUMODE == OR_OP) begin
          gold_co = '0; gold_s = A|B;
          end
        if(ALUMODE == XOR_OP) begin
          gold_co = '0; gold_s = A^B;
        end
        if(gold_s != S)
            $display("ERROR detected when A=%d and B=%d", A, B);
    end
    
    initial begin
        CI = 1'b0;
        for(int i=0; i<16;i++) begin
            for(int j=0;j<16;j++) begin
                A = i;
                B = j;
                #10 ALUMODE = ADD_OP; 
                #10 ALUMODE = SUB_OP;
                #10 ALUMODE = AND_OP; 
                #10 ALUMODE = OR_OP;  
                #10 ALUMODE = XOR_OP; 
            end  
          end
            
    end

endmodule



module xilinx_alu16b_tb();
  
    typedef enum bit[3:0] {ADD_OP=4'b0000, SUB_OP=4'b0011, AND_OP=4'b1100, OR_OP=4'b1110, XOR_OP=4'b0100} alu_mode_t;
  
    logic clk, rst; //not needed for this testbench
    logic [15:0] A;
    logic [15:0] B;
    alu_mode_t ALUMODE;
    logic [15:0] S;
    
    xilinx_aluNb#(.REGISTER_OUTPUT("TRUE"), .N(16)) alu_inst(.*);
    
    logic [15:0] gold_s;
    
    always@(ALUMODE, A, B) begin
        wait(clk==1);
        if(ALUMODE == ADD_OP)
          gold_s = A+B;
        if(ALUMODE == SUB_OP)
          gold_s = A-B;
        if(ALUMODE == AND_OP)
          gold_s = A&B;
        if(ALUMODE == OR_OP)
          gold_s = A|B;
        if(ALUMODE == XOR_OP)
          gold_s = A^B;
        wait(clk==0);
        if(gold_s != S)
            $display("ERROR detected when A=%d and B=%d, %d vs %d", A, B, S, gold_s);
    end
    
    localparam CLK_PERIOD = 10;
    initial begin
        #0 clk = '0; rst = '0;
        forever #(CLK_PERIOD/2) clk = ~clk;
    end
    
    initial begin
    
        for(int i=0; i<16;i++) begin
            for(int j=0;j<16;j++) begin
                #(CLK_PERIOD)
                A = i;
                B = j;
                ALUMODE = ADD_OP; 
                #(CLK_PERIOD) ALUMODE = SUB_OP;
                #(CLK_PERIOD) ALUMODE = AND_OP; 
                #(CLK_PERIOD) ALUMODE = OR_OP;  
                #(CLK_PERIOD) ALUMODE = XOR_OP; 
            end  
          end
            
    end

endmodule
