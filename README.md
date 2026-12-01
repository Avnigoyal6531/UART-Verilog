# UART Verilog Implementation

A UART communication protocol implemented in Verilog HDL and verified using Xilinx Vivado behavioral simulation.

## Features

- UART Transmitter
- UART Receiver
- UART Loopback
- 8-bit data
- No parity
- 1 stop bit
- LSB-first transmission
- Parameterized clock frequency
- Parameterized baud rate
- Two-stage RX synchronizer
- FSM-based TX and RX design

## UART Configuration

| Parameter | Value |
|---|---|
| Clock Frequency | 1 MHz |
| Baud Rate | 100,000 |
| Data Bits | 8 |
| Parity | None |
| Stop Bits | 1 |
| Format | 8-N-1 |

## Project Structure

```text
UART/
├── src/
│   ├── uart_tx.v
│   └── uart_rx.v
│
├── sim/
│   ├── tb_uart_tx.v
│   ├── tb_uart_rx.v
│   └── tb_uart_loopback.v
│
├── .gitignore
└── README.md

## Verification

The design was verified using Xilinx Vivado behavioral simulation.

### TX Test

Tested bytes:

```text
00
FF
3C
A5
```

All test cases passed.

### RX Test

Tested bytes:

```text
00
FF
3C
A5
```

All test cases passed.

### Last Verification: Loopback Test

The UART transmitter output was directly connected to the UART receiver input. All tested bytes were transmitted and received correctly:

```text
PASS: Sent 00, Received 00
PASS: Sent ff, Received ff
PASS: Sent 3c, Received 3c
PASS: Sent a5, Received a5

ALL LOOPBACK TESTS PASSED
```

Simulation completed at **413601 ns (413.601 µs)**.

## Tools Used

- Verilog HDL
- Xilinx Vivado
- Git
- GitHub

## Future Work

- FPGA hardware implementation, including board integration and pin constraints
- PC-to-FPGA UART communication using a serial terminal
- UART command interface
- Display received data using LEDs or a seven-segment display
