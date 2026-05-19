`timescale 1ns / 1ps
`default_nettype none
module u_baud #(parameter baud_rate = 2400, parameter Xtal_clk = 100000000)(
    input wire sys_clk,
    input wire sys_rst_l,
    output reg u_clk
    );
   localparam Count_value = Xtal_clk/(baud_rate *16*2); 
   reg [$clog2(Count_value)-1:0] count;
always @(posedge sys_clk or negedge sys_rst_l) begin
        if (!sys_rst_l) begin
            count <= 0;
            u_clk <= 0;
        end 
        else begin
            if (count == Count_value-1) begin
                count <= 0;
                u_clk <= ~u_clk;   // toggle clock
            end 
            else begin
                count <= count + 1;
            end
        end
    end    
endmodule

