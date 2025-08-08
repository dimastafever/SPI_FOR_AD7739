module SPI (
    input  logic        clk,      
    input  logic        reset_n,    
    output logic        sclk,       
    output logic        cs_n,       
    output logic        din,
           
    input  logic        dout,      
    input  logic        ready
        

);


typedef enum logic [2:0] {
    PRE_STATE,
    IDLE,
    START_CONVERSION,
    SETUP,
    READ_DATA,
    COMPLETE,
    DELAY
} state_t;
localparam READ_NUMBER = 4;
localparam WRIGHT_NUMBER = 3;
logic  [47:0] shift_reg_w;
state_t current_state, next_state;
logic [7:0]  clk_divider;
logic        data_valid ;
logic [31:0] shift_reg_r;
logic [5:0]  bit_counter;
logic        conversion_start;
logic [3:0]  sclk_counter;
logic        rw_flag;
logic [2:0]  tx_counter;
logic [6:0]  delay_counter;
logic        data_ready;
logic        fclk;    
logic        m_ready;
logic [31:0] data_out;
    logic [23:0] data_from_filt ;
    logic [31:0] data;
    logic [7:0]  state;
    ila_0 i_ila_0 (
    .clk(clk),              // input wire        clk
    .probe0(sclk),           // input wire [0:0]  probe0  
    .probe1(reset_n), // input wire [0:0]  probe1 
    .probe2(rw_flag),   // input wire [0:0]  probe2
    .probe3(dout),   // input wire [0:0]  probe2 
    .probe4(ready),    // input wire [63:0] probe3  //ready
    .probe5(data_out), 
    .probe6(data),
    .probe7(state),
    .probe8(current_state),
    .probe9(tx_counter)
);
always_ff @(posedge clk or negedge reset_n) begin
    if (!reset_n) begin
        sclk <= 1'b1;
        clk_divider <= 8'd0;
    end else if (!cs_n) begin
        if (clk_divider == 8'd8) begin
            sclk <= ~sclk;
            clk_divider <= 8'd0;
        end else begin
            clk_divider <= clk_divider + 1;
        end
        
    end else clk_divider <= 8'd0;
end

always_ff @(posedge clk or negedge reset_n) begin
    if (!reset_n) begin
        current_state <= PRE_STATE;
        bit_counter <= 6'd0;
        shift_reg_r <= 32'd0;
        //data_out <= 32'd0;
        data_valid <= 1'b0;
        cs_n <= 1'b1;
        din <= 1'b0;
        shift_reg_w <= 48'h280D0D382E48;//384A4A
        conversion_start <= 1'b0;
        sclk_counter <= 'b0;
        //delay_counter <= 'b0;
    end else begin
        current_state <= next_state;
        
        case (current_state)
        PRE_STATE: begin
            shift_reg_w <= 48'h280D0D382E48;//382626
            tx_counter <=3'b0; //382E2E
            rw_flag <='b0;
        end
            IDLE: begin
                data_valid <= 1'b0;
                conversion_start <= 1'b1;
                if (conversion_start) begin
                    cs_n <= 1'b0;
                    din <= 1'b0; 
                    delay_counter <= 'b0;
                end
            end
            SETUP: begin
            
            end
            START_CONVERSION: begin
                if (!sclk && clk_divider == 8'd5) begin
                    din <= shift_reg_w[47];
                    shift_reg_w <= {shift_reg_w[46:0],1'b0};
                end
                if (sclk && clk_divider == 8'd5) begin
                    sclk_counter <= sclk_counter + 1'b1;
                end
                if (sclk_counter == 6'd9) begin
                    tx_counter += 1'b1;
                end
            end
            
            READ_DATA: begin
                if (sclk && clk_divider == 8'd0) begin
                    if (bit_counter < 6'd32) begin
                        shift_reg_r <= {shift_reg_r[30:0], dout};
                        bit_counter <= bit_counter + 1;
                        sclk_counter <= sclk_counter + 1'b1;             
                    end  
                end
                if (bit_counter == 6'd8) begin
                    tx_counter += 1'b1;
                end
            end
            
            COMPLETE: begin
                data_valid <= 1'b1;
                bit_counter <= 1'b0;
                cs_n <= 1'b1;
                conversion_start <= 1'b0;
                delay_counter <= delay_counter +1'b1;
                sclk_counter <= 'b0;
            end
            DELAY: begin
            if(((tx_counter == 3'b110)&&(!rw_flag))||((tx_counter == 3'b100)&&(rw_flag)))begin //tx_counter == 3'b011
            if (~ready) begin
                tx_counter <=3'b0;
                rw_flag <= 1'b1;
                end
            end
            end
            default: ;
        endcase
        
        if (data_valid) begin
            conversion_start <= 1'b1;
        end
    end
end

always_comb begin
    next_state = current_state;
    
    case (current_state)
        PRE_STATE: begin
            next_state = IDLE;
            data_out = 32'd0;
            data_ready = 1'b0;
            
        end
        
        IDLE: begin
            if (conversion_start) begin
                next_state = SETUP;
                data_ready = 1'b0;
            end
        end
        
        SETUP: begin
        if (rw_flag) begin
            next_state = READ_DATA;
        end else 
            next_state = START_CONVERSION;
        end
        START_CONVERSION: begin
            if (sclk_counter == 6'd9) begin
                next_state = COMPLETE;
            end
        end
        
        READ_DATA: begin
            if (bit_counter == 6'd8) begin
                next_state = COMPLETE;
                //bit_counter = 'b0;
            end
        end
        
        COMPLETE: begin
        if(delay_counter == 7'b1001111)
            next_state = DELAY;
            
        end
        
        DELAY: begin
        if(((tx_counter == 3'b110)&&(!rw_flag))||((tx_counter == 3'b100)&&(rw_flag)))begin //tx_counter == 3'b011
            if (~ready) begin
                next_state = IDLE;
            end if ((tx_counter == 3'b100)&&(rw_flag)) begin
                data_out = shift_reg_r;
                data_ready = 1'b1;
                next_state = DELAY;
                end
            end
            else next_state = IDLE;
        end
        default: next_state = IDLE;
    endcase
end
always_ff @(posedge clk or negedge reset_n) begin
    if (!reset_n) begin
        data_from_filt <= 24'b0;
        state <= 8'b0;
        fclk <= 1'b0;
    end else begin
        fclk <= 1'b0;  
        if (data_ready) begin
            fclk <= 1'b1;
        end
        if (m_ready) begin
            data_from_filt <= data[23:0];
            state <= data[31:24];
        end
    end
end
median_filter filt(
    .clk(clk),
    .rst(reset_n),
    
    .value(data_out),
    .s_valid(fclk),    
    //.s_ready(),   
    
    .value_filt(data),
    .m_valid(),   
    .m_ready(m_ready)
    );

endmodule