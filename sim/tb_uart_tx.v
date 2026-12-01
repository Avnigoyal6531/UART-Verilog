`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 10/20/2026 07:06:26 PM
// Design Name: 
// Module Name: tb_uart_tx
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

module tb_uart_tx;

    reg clk;
    reg rst_n;
    reg tx_start;
    reg [7:0] tx_data;

    wire tx;
    wire tx_busy;
    wire tx_done;

    integer i;

    uart_tx #(
        .CLK_FREQ_HZ(1_000_000),
        .BAUD_RATE(100_000)
    ) dut (
        .clk(clk),
        .rst_n(rst_n),
        .tx_start(tx_start),
        .tx_data(tx_data),
        .tx(tx),
        .tx_busy(tx_busy),
        .tx_done(tx_done)
    );

    // Generate 1 MHz clock: 1000 ns period
    initial begin
        clk = 1'b0;
        forever #500 clk = ~clk;
    end

    // Task to transmit and check one byte
    task test_byte;
        input [7:0] data;
        integer j;
        begin
            // Wait until transmitter is idle
            wait (tx_busy === 1'b0);
            @(negedge clk);

            tx_data = data;
            tx_start = 1'b1;

            @(negedge clk);
            tx_start = 1'b0;

            // Wait for transmission to begin
            wait (tx_busy === 1'b1);

            // Check start bit near its middle
            repeat (5) @(posedge clk);
            #1;

            if (tx !== 1'b0)
                $fatal(1, "FAIL: Start bit for data %h", data);

            // Check all 8 data bits, LSB first
            for (j = 0; j < 8; j = j + 1) begin
                repeat (10) @(posedge clk);
                #1;

                if (tx !== data[j])
                    $fatal(1,
                        "FAIL: Data %h, bit %0d, expected %b, got %b",
                        data, j, data[j], tx);
            end

            // Check stop bit
            repeat (10) @(posedge clk);
            #1;

            if (tx !== 1'b1)
                $fatal(1, "FAIL: Stop bit for data %h", data);

            // Wait for frame completion
            wait (tx_done === 1'b1);
            #1;

            $display("PASS: Byte %h transmitted correctly", data);

            // Confirm done returns low
            @(posedge clk);
            #1;

            if (tx_done !== 1'b0)
                $fatal(1, "FAIL: tx_done did not clear after %h", data);

            if (tx_busy !== 1'b0)
                $fatal(1, "FAIL: tx_busy did not clear after %h", data);

            if (tx !== 1'b1)
                $fatal(1, "FAIL: TX not idle-high after %h", data);
        end
    endtask

    // Main test sequence
    initial begin
        rst_n = 1'b0;
        tx_start = 1'b0;
        tx_data = 8'h00;

        repeat (3) @(negedge clk);
        rst_n = 1'b1;

        repeat (2) @(negedge clk);

        $display("================================");
        $display("Starting UART multi-byte tests");
        $display("================================");

        test_byte(8'h00);
        test_byte(8'hFF);
        test_byte(8'h3C);
        test_byte(8'hA5);
        test_byte(8'h01);
        test_byte(8'h80);

        $display("================================");
        $display("ALL UART TESTS PASSED");
        $display("================================");

        $finish;
    end

    // Simulation timeout
    initial begin
        #1000000;
        $fatal(1, "FAIL: Simulation timed out");
    end

endmodule