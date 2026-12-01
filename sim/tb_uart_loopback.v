`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/20/2026 02:20:24 PM
// Design Name: 
// Module Name: tb_uart_loopback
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


module tb_uart_loopback;

    reg clk;
    reg rst_n;
    reg tx_start;
    reg [7:0] tx_data;
    wire tx;
    wire tx_busy;
    wire tx_done;
    wire [7:0] rx_data;
    wire rx_done;
    
    integer i;
    
    uart_tx #(
        .CLK_FREQ_HZ(1_000_000),
        .BAUD_RATE(100_000)
    ) transmitter (
        .clk(clk),
        .rst_n(rst_n),
        .tx_start(tx_start),
        .tx_data(tx_data),
        .tx(tx),
        .tx_busy(tx_busy),
        .tx_done(tx_done)
    );
    
    uart_rx #(
        .CLK_FREQ_HZ(1_000_000),
        .BAUD_RATE(100_000)
    ) receiver (
        .clk(clk),
        .rst_n(rst_n),
        .rx(tx),
        .rx_data(rx_data),
        .rx_done(rx_done)
    );
    
    initial begin
        clk = 1'b0;
        forever #500 clk = ~clk;
    end
    
    task loopback_test;
        input [7:0] data;
        
        begin
            $display("Starting transmission of byte: %h", data);
            wait(tx_busy == 1'b0);
            @(negedge clk);
            tx_data = data;
            tx_start = 1'b1;
            
            @(negedge clk);
            tx_start = 1'b0;
            
            $display("Transmission started");
            
            wait (rx_done == 1'b1);
            #1;
            
            $display("Receiver completed");
            
            if(rx_data !== data) begin
                $fatal(1,
                    "FAIL: Sent %h, Received %h",
                    data, rx_data
                );
            end
            
            $display("PASS: Sent %h, Received %h", data, rx_data);
            
            wait (tx_done == 1'b1);
            $display("Transmitter completed");
            
            @(posedge clk);
            #1;
        end
    endtask
    
    initial begin
        rst_n = 1'b0;
        tx_start = 1'b0;
        tx_data = 8'h00;
        
        repeat (5) @(negedge clk);
        rst_n = 1'b1;
        
        $display("==============================");
        $display("Starting UART LOOPBACK tests");
        $display("==============================");
        
        loopback_test(8'h00);
        loopback_test(8'hFF);
        loopback_test(8'h3C);
        loopback_test(8'hA5);
        
        $display("==============================");
        $display("ALL LOOPBACK TESTS PASSED");
        $display("==============================");
        
        #100;
        $finish;
    end
    
    initial begin
        #1000000;
        $fatal(1, "FAIL: Simulation timed out");
    end

endmodule