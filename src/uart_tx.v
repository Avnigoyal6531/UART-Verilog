`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 10/20/2026 07:05:55 PM
// Design Name: 
// Module Name: uart_tx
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


module uart_tx #(
    parameter integer CLK_FREQ_HZ = 50_000_000,
    parameter integer BAUD_RATE = 9600
)(
    input wire clk,
    input wire rst_n,
    input wire tx_start,
    input wire[7:0] tx_data,
    output wire tx,
    output wire tx_busy,
    output reg tx_done
);

localparam integer CLKS_PER_BIT = CLK_FREQ_HZ / BAUD_RATE;
reg[12:0] clk_count;
reg[7:0] shift_reg;
reg[2:0] bit_index;

localparam IDLE = 2'b00,
           START = 2'b01,
           DATA = 2'b10,
           STOP = 2'b11;
reg[1:0] state;

always @(posedge clk or negedge rst_n)
begin 
    if (!rst_n) begin
        clk_count <= 0;
    end 
    else begin
        if (state == IDLE || clk_count == CLKS_PER_BIT - 1)begin
            clk_count <= 0;
        end else begin
            clk_count <= clk_count + 1;
        end
    end
end

always @(posedge clk or negedge rst_n)
begin 
    if (!rst_n) begin
        state <= IDLE;
        shift_reg <= 8'b0;
        bit_index <= 3'b0;
        tx_done <= 1'b0;
    end else begin
        tx_done <= 1'b0;
        case (state)
            IDLE: begin
                if (tx_start) begin
                    shift_reg <= tx_data;
                    bit_index <= 3'b0;
                    state <= START;
                end
            end
            
            START: begin
                if (clk_count == CLKS_PER_BIT - 1) begin
                    state <= DATA;
                end
            end
            
            DATA: begin
                if (clk_count == CLKS_PER_BIT - 1) begin
                    if(bit_index == 3'd7) begin
                        state <= STOP;
                    end else begin 
                        shift_reg <= {1'b0, shift_reg[7:1]};
                        bit_index <= bit_index + 1'b1;
                    end
                end
            end
            
            STOP: begin
                if (clk_count == CLKS_PER_BIT - 1) begin
                    state <= IDLE;
                    tx_done <= 1'b1;
                end
            end
            
            default: begin
                state <= IDLE;
            end
         endcase
      end
end

assign tx = (state == START)? 1'b0 :
            (state == DATA) ? shift_reg[0] :
                                1'b1;
                                
assign tx_busy = (state != IDLE);

endmodule