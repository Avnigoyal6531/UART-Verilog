`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/19/2026 09:50:43 PM
// Design Name: 
// Module Name: uart_rx
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module uart_rx #(
    parameter CLK_FREQ_HZ = 1_000_000,
    parameter BAUD_RATE = 100_000
)( 
    input wire clk,
    input wire rst_n,
    input wire rx,
    output reg[7:0] rx_data,
    output reg rx_done
);

localparam CLKS_PER_BIT = CLK_FREQ_HZ / BAUD_RATE;
localparam IDLE = 2'd0;
localparam START = 2'd1;
localparam DATA = 2'd2;
localparam STOP = 2'd3;

reg[1:0] state;
reg[15:0] clk_count;
reg[2:0] bit_index;
reg[7:0] shift_reg;

reg rx_sync_1;
reg rx_sync_2;

always@(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
        rx_sync_1 <= 1'b1;
        rx_sync_2 <= 1'b1;
    end else begin
        rx_sync_1 <= rx;
        rx_sync_2 <= rx_sync_1;
    end
end

always@(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
        state <= IDLE;
        clk_count <= 16'd0;
        bit_index <= 3'd0;
        shift_reg <= 8'd0;
        rx_data <= 8'd0;
        rx_done <= 1'b0;
    end else begin
        rx_done <= 1'b0;

        case(state)
        
            IDLE: begin
                clk_count <= 16'd0;
                bit_index <= 3'd0;
                
                if(rx_sync_2 == 1'b0)
                    state <= START;
                end
                
            START: begin
                if(clk_count == (CLKS_PER_BIT / 2) - 1) begin
                    clk_count <= 16'd0;
                    if(rx_sync_2 == 1'b0)
                        state <= DATA;
                    else 
                        state <= IDLE;
                end else begin
                    clk_count <= clk_count + 1'b1;
                end
             end
             
             DATA: begin
                if(clk_count == CLKS_PER_BIT - 1) begin
                    clk_count <= 16'd0;
                    shift_reg <= {rx_sync_2, shift_reg[7:1]};
                    
                    if(bit_index == 3'd7) begin
                        bit_index <= 3'd0;
                        state <= STOP;
                    end else begin
                        bit_index<= bit_index + 1'b1;
                    end
                end else begin
                    clk_count <= clk_count + 1'b1;
                end
             end
             
             STOP: begin
                if(clk_count == CLKS_PER_BIT - 1) begin
                    clk_count <= 16'd0;
                    rx_data<= shift_reg;
                    rx_done <= 1'b1;
                    state <= IDLE;
                end else begin
                    clk_count <= clk_count + 1'b1;
                end
             end
             
             default: begin
                state <= IDLE;
                clk_count <= 16'd0;
             end
        endcase
     end
 end

endmodule
