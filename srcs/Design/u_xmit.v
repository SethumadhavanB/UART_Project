`timescale 1ns / 1ps
`default_nettype none
module u_xmit #(parameter D_Width = 8)(
    input wire  [D_Width-1:0] xmit_dataH,
    input wire  xmitH,
    input wire  u_clk,
    input wire  sys_rst_l,
    output reg xmit_active,
    output reg xmit_doneH,
    output reg uart_XMIT_dataH
    );
    
    localparam Idle = 0;
    localparam Start = 1;
    localparam Data = 2;
    localparam Stop = 3;
    
    reg [1:0] curr ,next;
    reg [3:0] count;
    reg [$clog2(D_Width)-1:0] Data_Send,Data_Send_next;
    reg [D_Width-1:0] xmit_dataH_temp;
    // counter logic
    always@(posedge u_clk or negedge sys_rst_l)
    begin
        if(!sys_rst_l || count == 15 || curr == Idle) begin  count <= 0;end
        else count <= count +1;
    end
    
     // Data Transfer
        always @(posedge u_clk or negedge sys_rst_l) begin
        if (!sys_rst_l)
            Data_Send <= 0;
        else
            Data_Send <= Data_Send_next;
    end
    
    //Current state Logic
    
    always@(posedge u_clk or negedge sys_rst_l)
    begin
        if(!sys_rst_l) begin curr <= Idle; end
        else curr <= next;
    end
    
    //Next state Logic
    
    always@(*)
    begin
    next = curr;
    Data_Send_next = Data_Send;
    case(curr)
    Idle: begin
         if(xmitH) begin next = Start; xmit_dataH_temp = xmit_dataH;  end
         else next = Idle;
         
    end
    Start: begin
          if(count == 15) next = Data;
          else next = Start; 
    end
    
   Data: begin 
   if (count == 15 && Data_Send == D_Width-1 ) begin next = Stop; Data_Send_next = 0; end
   else if(count == 15) begin Data_Send_next = Data_Send + 1; next = Data; end
   else next = Data;
   end
    
    Stop: begin if(count == 15) next = Idle;
                else next = Stop;   end
    default: begin next = Idle;  end
    endcase
    end
  
    //Output Logic
   always@(*)
   begin
   case(curr)
   Idle : begin xmit_active = 0; xmit_doneH=1;uart_XMIT_dataH = 1; end
   Start : begin xmit_active = 1;xmit_doneH=0;uart_XMIT_dataH = 0; end
   Data : begin xmit_active = 1;xmit_doneH=0;uart_XMIT_dataH = xmit_dataH_temp[Data_Send]; end
   Stop : begin xmit_active = 1;xmit_doneH=0;uart_XMIT_dataH = 1; end
   default:begin xmit_active = 0; xmit_doneH=1;uart_XMIT_dataH = 1; end
   endcase 
   end
endmodule

