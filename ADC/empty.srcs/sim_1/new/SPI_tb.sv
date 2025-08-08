`timescale 1ns / 1ps

module SPI_tb();

localparam CLK_PERIOD = 10;


logic        clk;
logic        reset_n;
logic        sclk;
logic        cs_n;
logic        din;
logic        dout;
logic        ready;
logic [31:0] data_out;
logic        data_valid;

logic [31:0] test_data = 32'hFA5B6C71;
logic [5:0]  bit_count;


SPI dut (
    .clk(clk),
    .reset_n(reset_n),
    .sclk(sclk),
    .cs_n(cs_n),
    .din(din),
    .dout(dout),
    .ready(ready)
);

initial begin
    clk = 0;
    forever #(CLK_PERIOD/2) clk = ~clk;
end

initial begin
    reset_n = 0;
    #100 reset_n = 1;
end

always @(negedge clk or negedge reset_n) begin
    if (!reset_n) begin
        ready <= 1;
    end else if (!cs_n) begin
            #12000
            ready <= 0;
            #200 ready <= 1;
    end
end
always @(negedge sclk or negedge reset_n) begin
    if (!reset_n) begin
        dout <= 0;
        bit_count <= 0;
    end else if (!cs_n) begin
        if (bit_count < 32) begin  
            dout <= test_data[31-bit_count];
            bit_count <= bit_count + 1;
        end else begin
            bit_count <= 0;
            #1200;
        end
    end
  end  
initial begin
    dout = 0;
    ready = 1;
    
    #5000;
    
    #500;
    #500;
    #500;
    #5000;
    #5000;
    reset_n = 0;
    #1000 reset_n = 1;
    
    #5000;
    $finish;
end



endmodule