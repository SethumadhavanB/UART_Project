`timescale 1ns / 1ps
`default_nettype none
module u_rec #(parameter D_Width = 8)(
    input wire uart_REC_dataH,
    input wire u_clk,
    input wire sys_rst_l,
    output reg rec_readyH,
    output reg rec_busy,
    output reg [D_Width-1:0] rec_dataH
    );
    reg [D_Width-1:0] Rec_Data;
    
    localparam Idle = 0;
    localparam Start = 1;
    localparam Data = 2;
    localparam Stop = 3;
    
    reg Reg1,Reg2;
    reg Start_ok,Stop_ok;
    reg [1:0] curr ,next;
    reg [3:0] count;
    reg [$clog2(D_Width)-1:0] Data_Send,Data_Send_next;
    
    // counter logic
    always@(posedge u_clk or negedge sys_rst_l)
    begin
        if(!sys_rst_l || count == 15 || curr == Idle ) count <= 0; 
        else  count <= count +1;
    end

    // Data Transfer
    always @(posedge u_clk or negedge sys_rst_l) begin
        if (!sys_rst_l)
            Data_Send <= 0;
        else
            Data_Send <= Data_Send_next;
    end
    
    //Synchronizer 
    always@(posedge u_clk or negedge sys_rst_l)
    begin
    if(!sys_rst_l) begin Reg1 <= 1; Reg2 <= 1 ; end
    else begin Reg1 <= uart_REC_dataH; Reg2 <= Reg1; end
    end
    
   
    //Current State Logic
    always@(posedge u_clk or negedge sys_rst_l)
    begin
        if(!sys_rst_l) begin curr <= Idle; end
        else curr <= next;
    end
    
    // Check Start And Stop Bit 
    always @(posedge u_clk or negedge sys_rst_l)
    begin
        if(!sys_rst_l)
            Start_ok <= 1'b0;
            
        else if(curr != Start)
        Start_ok <= 1'b0;    

        else if(curr == Start && count == 7)
            Start_ok <= (Reg2 == 1'b0);
        
    end
    always @(posedge u_clk or negedge sys_rst_l)
    begin
        if(!sys_rst_l)
            Stop_ok <= 1'b0;
           
        else if(curr != Stop)
             Stop_ok <= 1'b0;

        else if(curr == Stop && count == 7)
            Stop_ok <= (Reg2 == 1'b1);
    end
    
    // Next State logic
    always@(*) 
    begin
    next = curr;
    Data_Send_next = Data_Send;
    case(curr)
    
    Idle: begin 
    if(Reg2 == 0) next=Start;
    else next = Idle;
    end
   
    Start : 
    begin
    if (count == 15) begin 
        if(Start_ok) next = Data;
        else next = Idle; end 
    else next = Start;
    end
    
    Data :begin
    if(count == 15 ) begin
        if(Data_Send == D_Width-1)  begin next = Stop;Data_Send_next = 0; end
        else begin next = Data ;Data_Send_next = Data_Send + 1;end
    end
    else next = Data;
end
 
    Stop :begin
    if(count == 15)
    begin
        if(Stop_ok) next = Idle;
        else next = Idle;
    end
    else next = Stop;
end
    
    default: begin next = Idle;end
    endcase
    end
    
    // Data Sample 
    always@(posedge u_clk or negedge sys_rst_l)
    begin
    if(!sys_rst_l) Rec_Data <= 0;
    else
    begin
        if(curr == Data && count == 5) Rec_Data[Data_Send] <= Reg2; 
    end 
    end
    //Ouput Register
    // Output Register
always @(posedge u_clk or negedge sys_rst_l)
begin
    if(!sys_rst_l)
    begin
        rec_dataH  <= 0;
        rec_busy   <= 0;
        rec_readyH <= 1;
    end
    else
    begin
        // Next start bit detected
        if(curr == Idle && uart_REC_dataH == 1'b0)
        begin
            rec_busy   <= 1;
            rec_readyH <= 0;
        end
        
        else if(curr == Stop && count == 5 && Reg2 == 1'b1)
        begin
            rec_dataH  <= Rec_Data;
            rec_readyH <= 1;
            rec_busy   <= 0;
        end
    end
end
endmodule

