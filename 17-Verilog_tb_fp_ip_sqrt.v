`timescale 1ns / 1ps

//------------------------------------------------------------------------------
// Testbench : tb_fpip_sqrt
// Brief     : Self-checking testbench for the fpip_sqrt wrapper (Xilinx
//             Floating-Point IP, single-precision square root).
//
// Tests     : 1-5) Normal values and zero, compared bit-exact against the
//                  expected IEEE 754 result (===).
//             6)   NaN input  -> NaN output
//             7)   Negative input (invalid operation) -> NaN output
//
// NaN check : Instead of matching one exact NaN pattern, the result is
//             accepted if exponent bits are all ones and the fraction is
//             non-zero, so any NaN encoding produced by the IP passes.
//
// Protocol  : Each test raises start_sytem with the operand, waits for
//             done_signal, checks data_out, then releases start_sytem.
//------------------------------------------------------------------------------
module tb_fpip_sqrt();

parameter DATA_WIDTH = 32;

// ---------------------------------------------------------------------------
// DUT connections
// ---------------------------------------------------------------------------
reg                   clk         ;  // Clock (driven by testbench)
reg                   reset       ;  // Active-low reset (driven by testbench)
reg                   start_sytem ;  // Start request
reg  [DATA_WIDTH-1:0] data_in     ;  // Operand
wire                  done_signal ;  // Driven by DUT: result valid pulse
wire [DATA_WIDTH-1:0] data_out    ;  // Driven by DUT: square root result

fpip_sqrt #(
    .DATA_WIDTH(DATA_WIDTH)
) fpip_sqrt_DUT (
    .clk         (clk         ),
    .reset       (reset       ),
    .start_sytem (start_sytem ),
    .data_in     (data_in     ),
    .done_signal (done_signal ),
    .data_out    (data_out    )
);

// ---------------------------------------------------------------------------
// Expected results (IEEE 754 single precision)
// ---------------------------------------------------------------------------
localparam TEST1_sonuc = 32'h3f19999a;  // sqrt(0.36) = 0.6
localparam TEST2_sonuc = 32'h3f333333;  // sqrt(0.49) = 0.7
localparam TEST3_sonuc = 32'h40800000;  // sqrt(16)   = 4.0
localparam TEST4_sonuc = 32'h3f666666;  // sqrt(0.81) = 0.9
localparam TEST5_sonuc = 32'h0       ;  // sqrt(0)    = 0

// ---------------------------------------------------------------------------
// Clock generation: 10 ns period (100 MHz)
// ---------------------------------------------------------------------------
always #5 clk = ~clk;

// ---------------------------------------------------------------------------
// Watchdog: ends the simulation if done_signal never asserts
// (e.g. AXI4-Stream handshake or IP latency stall)
// ---------------------------------------------------------------------------
initial begin
    #100000;
    $display("------ FP_IP_SQRT TESTBENCH WATCHDOG ALARM ------");
    $display("FAIL: Simulation timeout! 'done_signal' did not assert (AXI4-Stream handshake or IP latency stall).");
    $finish;
end

// ---------------------------------------------------------------------------
// Main stimulus
// Signals are driven 1 ns after the clock edge (#1) to avoid race conditions
// with the DUT sampling on the same edge.
// ---------------------------------------------------------------------------
initial begin
    // Initial values; DUT starts in reset (reset is active-low)
    clk         = 0;
    reset       = 0;
    start_sytem = 0;
    data_in     = 0;

    // Release reset after one clock edge, then wait one more edge
    @(posedge clk) #1;
    reset = 1;
    @(posedge clk) #1;

    // ---------------- TEST 1: sqrt(0.36) = 0.6 ----------------
    $display("------------------------------");
    $display("------------TEST1-------------");
    start_sytem = 1;                  // Request an operation
    data_in     = 32'h3eb851ec;       // 0.36
    wait(done_signal);                // Wait until the result is valid
    @(posedge clk) #1;                // Sample one cycle later (data_out is held)
    $display("sqrt(0.36)=0.6 ");
    $display(" beklenen islem sonucu=%h | ip sonucu =%h | %s ", TEST1_sonuc, data_out,
             (TEST1_sonuc === data_out) ? "TRUE" : "FAIL");
    start_sytem = 0;                  // Release start before the next test
    repeat(2) @(posedge clk) #1;      // Short idle gap between tests

    // ---------------- TEST 2: sqrt(0.49) = 0.7 ----------------
    $display("------------------------------");
    $display("------------TEST2-------------");
    start_sytem = 1;
    data_in     = 32'h3efae148;       // 0.49
    wait(done_signal);
    @(posedge clk) #1;
    $display("sqrt(0.49)=0.7 ");
    $display(" beklenen islem sonucu=%h | ip sonucu =%h | %s ", TEST2_sonuc, data_out,
             (TEST2_sonuc === data_out) ? "TRUE" : "FAIL");
    start_sytem = 0;
    repeat(2) @(posedge clk) #1;

    // ---------------- TEST 3: sqrt(16) = 4 ----------------
    $display("------------------------------");
    $display("------------TEST3-------------");
    start_sytem = 1;
    data_in     = 32'h41800000;       // 16.0
    wait(done_signal);
    @(posedge clk) #1;
    $display("sqrt(16)=4 ");
    $display(" beklenen islem sonucu=%h | ip sonucu =%h | %s ", TEST3_sonuc, data_out,
             (TEST3_sonuc === data_out) ? "TRUE" : "FAIL");
    start_sytem = 0;
    repeat(2) @(posedge clk) #1;

    // ---------------- TEST 4: sqrt(0.81) = 0.9 ----------------
    $display("------------------------------");
    $display("------------TEST4-------------");
    start_sytem = 1;
    data_in     = 32'h3f4f5c29;       // ~0.81 (not exactly representable)
    wait(done_signal);
    @(posedge clk) #1;
    $display("sqrt(0.81)=0.9 ");
    $display(" beklenen islem sonucu=%h | ip sonucu =%h | %s ", TEST4_sonuc, data_out,
             (TEST4_sonuc === data_out) ? "TRUE" : "FAIL");
    start_sytem = 0;
    repeat(2) @(posedge clk) #1;

    // ---------------- TEST 5: sqrt(0) = 0 (corner case) ----------------
    $display("------------------------------");
    $display("------------TEST5-------------");
    start_sytem = 1;
    data_in     = 32'h0;              // 0.0
    wait(done_signal);
    @(posedge clk) #1;
    $display("sqrt(0)=0 ");
    $display(" beklenen islem sonucu=%h | ip sonucu =%h | %s ", TEST5_sonuc, data_out,
             (TEST5_sonuc === data_out) ? "TRUE" : "FAIL");
    start_sytem = 0;
    repeat(2) @(posedge clk) #1;

    // ---------------- TEST 6: sqrt(NaN) = NaN ----------------
    // Pass condition: exponent all ones AND fraction non-zero (any NaN)
    $display("------------------------------");
    $display("------------TEST6-------------");
    $display("--------------NaN-------------");
    start_sytem = 1;
    data_in     = 32'h7fc00000;       // quiet NaN
    wait(done_signal);
    @(posedge clk) #1;
    $display("sqrt(NaN)=NaN ");
    $display("işlem verisi=%h | ip sonucu =%h | %s ", data_in, data_out,
             (data_out[30:23] == 8'hff && data_out[22:0] != 0) ? "TRUE" : "FALSE");
    start_sytem = 0;
    repeat(2) @(posedge clk) #1;

    // ---------------- TEST 7: sqrt(-25) = NaN (invalid operation) ----------------
    $display("------------------------------");
    $display("------------TEST7-------------");
    $display("-----------NEGATİF------------");
    start_sytem = 1;
    data_in     = 32'hc1c80000;       // -25.0
    wait(done_signal);
    @(posedge clk) #1;
    $display("sqrt(-25)=NaN ");
    $display("işlem verisi=%h   | ip sonucu =%h | %s ", data_in, data_out,
             (data_out[30:23] == 8'hff && data_out[22:0] != 0) ? "TRUE" : "FALSE");
    start_sytem = 0;
    repeat(2) @(posedge clk) #1;

    $finish;                          // End of simulation
end

endmodule
