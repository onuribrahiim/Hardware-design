`timescale 1ns / 1ps

//------------------------------------------------------------------------------
// Module : fpip_sqrt
// Brief  : Wrapper around the Xilinx Floating-Point IP (square root, single
//          precision). An FSM drives the AXI4-Stream handshake on the IP's
//          input channel, captures the result, and reports completion with a
//          one-cycle done pulse aligned with valid output data.
//
// Usage  : 1) Put the operand on data_in and assert start_sytem.
//          2) Wait for done_signal; data_out is valid in that same cycle and
//             is held until the next result is captured.
//          3) Deassert start_sytem after the result. If it stays high, the
//             module immediately starts a new operation (continuous mode).
//
// Reset  : Asynchronous, active-low.
//------------------------------------------------------------------------------
module fpip_sqrt #(
    parameter DATA_WIDTH = 32                  // IEEE 754 single precision
)(
    input  wire                  clk         , // System clock
    input  wire                  reset       , // Asynchronous reset, active-low
    input  wire                  start_sytem , // Start request (level-sensitive)
    input  wire [DATA_WIDTH-1:0] data_in     , // Operand (floating-point)
    output wire                  done_signal , // One-cycle pulse: result is valid
    output wire [DATA_WIDTH-1:0] data_out      // Square root result (registered)
);

// ---------------------------------------------------------------------------
// Internal signals
// ---------------------------------------------------------------------------
reg                   a_tvalid     ;  // AXI-Stream input valid (to IP)
reg  [DATA_WIDTH-1:0] r_data_in    ;  // Registered operand sent to the IP
wire                  a_tready     ;  // AXI-Stream input ready (from IP)
wire                  result_valid ;  // IP output valid
wire [DATA_WIDTH-1:0] w_data_out   ;  // Raw IP result
reg  [DATA_WIDTH-1:0] r_data_out   ;  // Registered result (output stage)
reg                   r_done_signal;  // Registered done pulse

// ---------------------------------------------------------------------------
// Floating-point IP instance (configured for square root)
// ---------------------------------------------------------------------------
floating_point_0 fpip_sqrt_DUT(
    .aclk                (clk         ),
    .s_axis_a_tvalid     (a_tvalid    ),
    .s_axis_a_tready     (a_tready    ),
    .s_axis_a_tdata      (r_data_in   ),
    .m_axis_result_tvalid(result_valid), // Result is ready and valid
    .m_axis_result_tready(1'b1        ), // Always ready to accept the result
    .m_axis_result_tdata (w_data_out  )
);

// ---------------------------------------------------------------------------
// Output assignments (result and done are driven from registers so that
// data_out and done_signal rise in the same clock cycle)
// ---------------------------------------------------------------------------
assign data_out    = r_data_out   ;
assign done_signal = r_done_signal;

// ---------------------------------------------------------------------------
// Control FSM
// ---------------------------------------------------------------------------
reg [1:0] state;

localparam START = 2'b00;  // Idle: wait for a start request
localparam LOAD  = 2'b01;  // Send operand to the IP (input handshake)
localparam WAIT  = 2'b10;  // Wait for the IP result
localparam DONE  = 2'b11;  // Clear the done pulse, return to idle

always @(posedge clk or negedge reset) begin
    if (!reset) begin
        a_tvalid      <= 0    ;
        r_data_in     <= 0    ;
        r_data_out    <= 0    ;
        r_done_signal <= 0    ;
        state         <= START;
    end else begin
        case (state)

            // Idle: on a start request, latch the operand and raise tvalid
            START : begin
                if (start_sytem) begin
                    r_data_in <= data_in;
                    a_tvalid  <= 1      ;
                    state     <= LOAD   ;
                end
            end

            // Hold tvalid until the IP accepts the data (tvalid && tready)
            LOAD : begin
                if (a_tvalid && a_tready) begin
                    a_tvalid <= 0   ;
                    state    <= WAIT;
                end
            end

            // Wait for the IP result; capture it and raise done in the same cycle
            WAIT : begin
                if (result_valid) begin
                    r_data_out    <= w_data_out;
                    r_done_signal <= 1'b1      ;
                    state         <= DONE      ;
                end
            end

            // Done is high during this state; clear it so it is a one-cycle pulse
            DONE : begin
                r_done_signal <= 1'b0 ;
                state         <= START;
            end

            default : begin
                state <= START;
            end
        endcase
    end
end

endmodule
