`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/19/2026 10:18:45 PM
// Design Name: 
// Module Name: tb_uart_rx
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


module tb_uart_rx;

    reg clk;
    reg rst_n;
    reg rx;
    
    wire [7:0] rx_data;
    wire rx_done;
    
    integer i;
    
    uart_rx #(
        .CLK_FREQ_HZ(1_000_000),
        .BAUD_RATE(100_000)
    ) dut (
        .clk(clk),
        .rst_n(rst_n),
        .rx(rx),
        .rx_data(rx_data),
        .rx_done(rx_done)
    );
   
    initial begin
        clk = 1'b0;
        forever #500 clk =~clk;
    end
    
    task send_byte;
        input[7:0] data;
        integer j;
        begin
            rx = 1'b1;
            @(negedge clk);
            rx = 1'b0;
            repeat (10) @(posedge clk);
            
            for (j = 0; j < 8; j = j+1) begin
                @(negedge clk);
                rx = data[j];
                repeat (10) @(posedge clk);
            end
            
            @(negedge clk);
            rx = 1'b1;
            wait (rx_done === 1'b1);
            #1;
            if(rx_data !== data) begin
                $fatal(1,
                    "FAIL: Expected %h, got %h",
                    data, rx_data);
            end
            
            $display("PASS: Byte %h received correctly", data);
            
            @(posedge clk);
            #1;
            
            if(rx_done !== 1'b0) begin
                $fatal(1, "FAIL: rx_done did not clear");
            end
        end       
    endtask
    
    initial begin 
        rst_n = 1'b0;
        rx = 1'b1;
        
        repeat (5) @(negedge clk);
        rst_n = 1'b1;
               
        $display("============================");
        $display("Starting UART RX tests");
        $display("============================");
        
        send_byte(8'h00);
        send_byte(8'hFF);        
        send_byte(8'h3C);     
        send_byte(8'hA5);
               
        $display("============================");
        $display("ALL UART RX TESTS PASSED");
        $display("============================");
        
        #100;
        $finish;
     end
     
     initial begin
        #1000000;
        $fatal(1, "FAIL: Simulation timed out");
     end

endmodule