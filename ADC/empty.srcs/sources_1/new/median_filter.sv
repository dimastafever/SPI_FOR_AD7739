`timescale 1ns / 1ps

module median_filter(
    input logic clk,
    input logic rst,
    
    input logic [31:0] value,
    input logic s_valid,    //from fifo 
    output logic s_ready,   
    
    output logic [31:0] value_filt,
    output logic m_valid,   //from AXIS
    output logic m_ready
    );
    
    logic [31:0] val_0;
    logic [31:0] val_1;
    logic [31:0] val_2;
    
    logic flag_0;
    logic flag_1;
    logic flag_2;
    
    
    always_ff @(posedge s_valid or negedge rst) begin
        if (!rst) begin
            val_0 <= 'b0;
            val_1 <= 'b0;
            val_2 <= 'b0;
            flag_0 <= 1'b0;
            flag_1 <= 1'b0;
            flag_2 <= 1'b0;
        end
        else begin
            //if (m_ready & m_valid) m_valid <= 1'b0;
                    s_ready <= 1'b1;
                    flag_0 <= 1'b1;
                    flag_1 <= flag_0;
                    flag_2 <= flag_1;
                    val_0 <= value;
                    val_1 <= val_0;
                    val_2 <= val_1;
                        

        end
    end
    always_comb begin
        if (flag_0 & flag_1 & flag_2) begin
            value_filt = (val_0[23:0] < val_1[23:0]) ? ((val_1[23:0] < val_2[23:0]) ? val_1 : ((val_2[23:0] < val_0[23:0]) ? val_0 : val_2)) : ((val_0[23:0] < val_2[23:0]) ? val_0 : ((val_2[23:0] < val_1[23:0]) ? val_1 : val_2));
            m_ready <= 1'b1;
        end
    
    end
endmodule

