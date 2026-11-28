`timescale 1ns / 1ps

// ============================================================================
// Module: tb_fpip_new
// Description: Self-checking testbench for the fpip_new AXI4-Stream Floating-Point
//              IP wrapper. Verifies IEEE 754 single-precision addition,
//              subtraction, negative operands, zero edge cases, and NaN
//              (Not-a-Number) propagation.
// ============================================================================
module tb_fpip_new();

    parameter DATA_WIDTH = 32;

    // ------------------------------------------------------------------------
    // Testbench Stimulus & Response Signals
    // ------------------------------------------------------------------------
    reg                   clk            ;
    reg                   reset          ;
    reg  [DATA_WIDTH-1:0] data_1         ;
    reg  [DATA_WIDTH-1:0] data_2         ;
    reg                   axis_operation ;
    reg                   start_ip_sytem ;
    wire                  done_signal    ;
    wire [DATA_WIDTH-1:0] data_out       ;

    // ------------------------------------------------------------------------
    // Device Under Test (DUT) Instantiation
    // ------------------------------------------------------------------------
    fpip_new #(
        .DATA_WIDTH(DATA_WIDTH)
    ) fpip_new_DUT (
        .clk            (clk            ),
        .reset          (reset          ),
        .data_1         (data_1         ),
        .data_2         (data_2         ),
        .axis_operation (axis_operation ),
        .start_ip_sytem (start_ip_sytem ),
        .done_signal    (done_signal    ),
        .data_out       (data_out       )
    );

    // ------------------------------------------------------------------------
    // Golden Reference Values (IEEE 754 Single-Precision Hex Format)
    // ------------------------------------------------------------------------
    localparam TEST1_sonuc = 32'h40800000; // Expected:  4.00
    localparam TEST2_sonuc = 32'h40400000; // Expected:  3.00
    localparam TEST3_sonuc = 32'h40600000; // Expected:  3.50
    localparam TEST9_sonuc = 32'h3fc00000; // Expected:  1.50

    // ------------------------------------------------------------------------
    // Clock Generation (100 MHz -> 10 ns period)
    // ------------------------------------------------------------------------
    always #5 clk = ~clk;

    // ------------------------------------------------------------------------
    // Watchdog Timer to Prevent Infinite Simulation Hang
    // ------------------------------------------------------------------------
    initial begin
        #100000;    
        $display("------ FP_IP TESTBENCH WATCHDOG ALARM ------");                          
        $display("FAIL: Simulation timeout! 'done_signal' did not assert (AXI4-Stream handshake or IP latency stall).");
        $finish;                              
    end

    // ------------------------------------------------------------------------
    // Main Stimulus & Self-Checking Verification Sequence
    // ------------------------------------------------------------------------
    initial begin
        // Initialize all inputs and assert active-low reset
        clk            = 0;
        reset          = 0;
        data_1         = 0;
        data_2         = 0;
        axis_operation = 0;
        start_ip_sytem = 0;
        
        // Release reset after one clock cycle
        @(posedge clk) #1;
        reset          = 1;
        @(posedge clk) #1;

        // --------------------------------------------------------------------
        // TEST 1: Standard Floating-Point Addition (1.50 + 2.50 = 4.00)
        // --------------------------------------------------------------------
        $display("--------------TEST1-----------");
        $display("-------------TOPLAMA----------");
        start_ip_sytem = 1;
        axis_operation = 0;
        data_1         = 32'h3fc00000; // 1.50
        data_2         = 32'h40200000; // 2.50
        wait(done_signal);
        #1;
        $display("1.50 + 2.50 | 1.veri=%h | 2.veri=%h | beklenen=%h | oluşan=%h | %s",
                 data_1, data_2, TEST1_sonuc, data_out,
                 (TEST1_sonuc === data_out) ? "TRUE" : "FALSE");
        start_ip_sytem = 0;
        repeat(4) @(posedge clk) #1;

        // --------------------------------------------------------------------
        // TEST 2: Standard Floating-Point Subtraction (5.50 - 2.50 = 3.00)
        // --------------------------------------------------------------------
        $display("-------------------------------------------");
        $display("--------------TEST2-----------");
        $display("-------------ÇIKARMA----------");
        start_ip_sytem = 1;
        axis_operation = 1;
        data_1         = 32'h40b00000; // 5.50
        data_2         = 32'h40200000; // 2.50
        wait(done_signal);
        #1;
        $display("5.50 - 2.50 | 1.veri=%h | 2.veri=%h | beklenen=%h | oluşan=%h | %s",
                 data_1, data_2, TEST2_sonuc, data_out,
                 (TEST2_sonuc === data_out) ? "TRUE" : "FALSE");
        start_ip_sytem = 0;
        repeat(4) @(posedge clk) #1;

        // --------------------------------------------------------------------
        // TEST 3: Negative Operand Subtraction (-3.50 - (-7.00) = 3.50)
        // --------------------------------------------------------------------
        $display("-------------------------------------------");
        $display("-------------TEST3-----------");
        $display("--------NEGATİF/ÇIKARMA--------");
        start_ip_sytem = 1;
        axis_operation = 1;
        data_1         = 32'hc0600000; // -3.50
        data_2         = 32'hc0e00000; // -7.00
        wait(done_signal);
        #1;
        $display("-3.50 - (-7.00) | 1.veri=%h | 2.veri=%h | beklenen=%h | oluşan=%h | %s",
                 data_1, data_2, TEST3_sonuc, data_out,
                 (TEST3_sonuc === data_out) ? "TRUE" : "FALSE");
        start_ip_sytem = 0;
        repeat(4) @(posedge clk) #1;

        // --------------------------------------------------------------------
        // TEST 4: NaN Propagation - Addition (NaN + NaN = NaN)
        // Note: IEEE 754 NaN check verifies Exponent == 8'hFF and Mantissa != 0
        // --------------------------------------------------------------------
        $display("-------------------------------------------");
        $display("-------------TEST4-----------");
        $display("--------------NaN / Toplama------------");
        start_ip_sytem = 1;
        axis_operation = 0;
        data_1         = 32'h7fc00000; // Quiet NaN
        data_2         = 32'h7fc00000; // Quiet NaN
        wait(done_signal);
        #1;
        $display("NaN + NaN | 1.veri=%h | 2.veri=%h  | oluşan=%h | %s",
                 data_1, data_2, data_out,
                 (data_out[30:23] == 8'hff && data_out[22:0] != 0) ? "TRUE" : "FALSE");
        start_ip_sytem = 0;
        repeat(4) @(posedge clk) #1;

        // --------------------------------------------------------------------
        // TEST 5: NaN Propagation - Addition with Valid Operand (NaN + 2.75)
        // --------------------------------------------------------------------
        $display("-------------------------------------------");
        $display("-------------TEST5-----------");
        $display("--------------NaN / Toplama------------");
        start_ip_sytem = 1;
        axis_operation = 0;
        data_1         = 32'h7fc00000; // Quiet NaN
        data_2         = 32'h40300000; // 2.75
        wait(done_signal);
        #1;
        $display("NaN + 2.75 | 1.veri=%h | 2.veri=%h |  oluşan=%h | %s",
                 data_1, data_2, data_out,
                 (data_out[30:23] == 8'hff && data_out[22:0] != 0) ? "TRUE" : "FALSE");
        start_ip_sytem = 0;
        repeat(4) @(posedge clk) #1;

        // --------------------------------------------------------------------
        // TEST 6: NaN Propagation - Subtraction with Valid Operand (NaN - 2.75)
        // --------------------------------------------------------------------
        $display("-------------------------------------------");
        $display("-------------TEST6-----------");
        $display("--------------NaN / Çıkarma------------");
        start_ip_sytem = 1;
        axis_operation = 1;
        data_1         = 32'h7fc00000; // Quiet NaN
        data_2         = 32'h40300000; // 2.75
        wait(done_signal);
        #1;
        $display("NaN - 2.75 | 1.veri=%h | 2.veri=%h |  oluşan=%h | %s",
                 data_1, data_2, data_out,
                 (data_out[30:23] == 8'hff && data_out[22:0] != 0) ? "TRUE" : "FALSE");
        start_ip_sytem = 0;
        repeat(4) @(posedge clk) #1;

        // --------------------------------------------------------------------
        // TEST 7: NaN Propagation - Subtraction (NaN - NaN = NaN)
        // --------------------------------------------------------------------
        $display("-------------------------------------------");
        $display("-------------TEST7-----------");
        $display("--------------NaN / Çıkarma------------");
        start_ip_sytem = 1;
        axis_operation = 1;
        data_1         = 32'h7fc00000; // Quiet NaN
        data_2         = 32'h7fc00000; // Quiet NaN
        wait(done_signal);
        #1;
        $display("NaN - NaN | 1.veri=%h | 2.veri=%h |  oluşan=%h | %s",
                 data_1, data_2, data_out,
                 (data_out[30:23] == 8'hff && data_out[22:0] != 0) ? "TRUE" : "FALSE");
        start_ip_sytem = 0;
        repeat(4) @(posedge clk) #1;

        // --------------------------------------------------------------------
        // TEST 8: NaN Propagation - Subtraction with Zero (NaN - 0.0 = NaN)
        // --------------------------------------------------------------------
        $display("-------------------------------------------");
        $display("-------------TEST8-----------");
        $display("--------------NaN / 0 ÇIKARMA------------");
        start_ip_sytem = 1;
        axis_operation = 1;
        data_1         = 32'h7fc00000; // Quiet NaN
        data_2         = 32'h0       ; // 0.0
        wait(done_signal);
        #1;
        $display("NaN - 0 | 1.veri=%h | 2.veri=%h |  oluşan=%h | %s",
                 data_1, data_2, data_out,
                 (data_out[30:23] == 8'hff && data_out[22:0] != 0) ? "TRUE" : "FALSE");
        start_ip_sytem = 0;
        repeat(4) @(posedge clk) #1;

        // --------------------------------------------------------------------
        // TEST 9: Additive Identity Check (1.50 + 0.0 = 1.50)
        // --------------------------------------------------------------------
        $display("--------------TEST9-----------");
        $display("-------------TOPLAMA----------");
        start_ip_sytem = 1;
        axis_operation = 0;
        data_1         = 32'h3fc00000; // 1.50
        data_2         = 32'h0       ; // 0.0
        wait(done_signal);
        #1;
        $display("1.50 + 0 | 1.veri=%h | 2.veri=%h | beklenen=%h | oluşan=%h | %s",
                 data_1, data_2, TEST9_sonuc, data_out,
                 (TEST9_sonuc === data_out) ? "TRUE" : "FALSE");
        start_ip_sytem = 0;
        repeat(4) @(posedge clk) #1;

        // End simulation after all test cases complete
        $finish;
    end 

endmodule
