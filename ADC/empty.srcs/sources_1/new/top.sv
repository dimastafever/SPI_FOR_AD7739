`timescale 1ns / 1ps

module top(
    input  logic        GCLK,
    input  logic        OTG_RESETN,
    
    output logic        JB1,
    output logic        JB2,
    output logic        JB3,
    input logic        JB4,
    input logic        BTND,
    output logic        JA1,
    input logic         JB7
    );
//assign JA1 = 1'b1;
logic sys_reset;
assign sys_reset= ~BTND;
 SPI INST(
    .clk(GCLK),
    .reset_n(sys_reset),
    .sclk(JB1),       
    .cs_n(JB2),       
    .din(JB3),
           
    .dout(JB4),      
    .ready(JB7)

    );
endmodule
