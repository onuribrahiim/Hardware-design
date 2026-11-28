`timescale 1ns / 1ps

// ============================================================================
// Module: fpip_new
// Description: AXI4-Stream wrapper and FSM controller for a Floating-Point IP
//              core. Latches input operands and operation mode, manages
//              TVALID/TREADY handshakes across three slave channels, and
//              monitors result completion.
// ============================================================================
module fpip_new #(
    parameter DATA_WIDTH = 32
)(
    input  wire                  clk            , // System clock
    input  wire                  reset          , // Active-low asynchronous reset
    input  wire [DATA_WIDTH-1:0] data_1         , // First floating-point operand (A)
    input  wire [DATA_WIDTH-1:0] data_2         , // Second floating-point operand (B)
    input  wire                  axis_operation , // Operation select (0: Add, 1: Subtract)
    input  wire                  start_ip_sytem , // Start trigger to initiate transaction
    output wire                  done_signal    , // High when IP output result is valid
    output wire [DATA_WIDTH-1:0] data_out         // Floating-point computation result
);

    // ------------------------------------------------------------------------
    // Internal Registers & AXI4-Stream Handshake Wires
    // ------------------------------------------------------------------------
    // Operand A channel signals
    reg                  a_tvalid;
    reg [DATA_WIDTH-1:0] r_data_1;
    wire                 a_tready; 
    
    // Operand B channel signals
    reg                  b_tvalid;
    reg [DATA_WIDTH-1:0] r_data_2;
    wire                 b_tready;
    
    // Operation channel & result valid signals
    reg  r_axis_operation;
    reg  op_tvalid       ;
    wire op_tready       ;
    wire result_valid    ;

    // ------------------------------------------------------------------------
    // Floating-Point IP Core Instantiation (AXI4-Stream Interface)
    // ------------------------------------------------------------------------
    floating_point_0 fp_ip_DUT (
        .aclk                    (clk                     ), // System clock
        
        // Slave Channel A: First input operand
        .s_axis_a_tvalid         (a_tvalid                ), // Operand A data is valid
        .s_axis_a_tready         (a_tready                ), // IP is ready to accept Operand A
        .s_axis_a_tdata          (r_data_1                ), // Latched Operand A data
        
        // Slave Channel B: Second input operand
        .s_axis_b_tvalid         (b_tvalid                ), // Operand B data is valid
        .s_axis_b_tready         (b_tready                ), // IP is ready to accept Operand B
        .s_axis_b_tdata          (r_data_2                ), // Latched Operand B data
        
        // Slave Operation Channel: Defines arithmetic operation to execute
        .s_axis_operation_tvalid (op_tvalid               ), // Operation opcode is valid
        .s_axis_operation_tready (op_tready               ), // IP is ready to accept opcode
        .s_axis_operation_tdata  ({7'd0, r_axis_operation}), // 8-bit opcode (0 = Add, 1 = Subtract)
        
        // Master Result Channel: Outputs computed result from the IP
        .m_axis_result_tvalid    (result_valid            ), // IP indicates result is valid
        .m_axis_result_tready    (1'b1                    ), // Downstream always ready to receive
        .m_axis_result_tdata     (data_out                )  // Computed floating-point output
    );

    // ------------------------------------------------------------------------
    // FSM State Definitions & Output Assignment
    // ------------------------------------------------------------------------
    reg [1:0] state;
    assign done_signal = result_valid;

    localparam START = 2'b00; // Idle state: waiting for start trigger
    localparam LOAD  = 2'b01; // Handshake state: transferring operands & opcode to IP
    localparam WAIT  = 2'b10; // Execution state: waiting for IP latency to complete
    localparam DONE  = 2'b11; // Cleanup state: clearing registers and returning to START

    // ------------------------------------------------------------------------
    // Sequential Control FSM & Datapath Registers
    // ------------------------------------------------------------------------
    always @(posedge clk or negedge reset) begin
        if (!reset) begin
            // Active-low reset: initialize all registers to prevent X/Z propagation
            a_tvalid         <= 0; 
            r_data_1         <= 0;
            
            b_tvalid         <= 0;
            r_data_2         <= 0;
            
            r_axis_operation <= 0;
            op_tvalid        <= 0;
            
            state            <= 0;
        end else begin
            case (state)
                // Latch inputs and assert TVALID across all input channels
                START: begin
                    if (start_ip_sytem) begin
                        r_data_1         <= data_1;
                        r_data_2         <= data_2;
                        r_axis_operation <= axis_operation;
                        
                        a_tvalid         <= 1;
                        b_tvalid         <= 1;
                        op_tvalid        <= 1;
                        
                        state            <= LOAD;
                    end
                end
                
                // AXI4-Stream Handshake: complete transfer when TVALID & TREADY are both high
                LOAD: begin
                    if (a_tvalid && a_tready) begin
                        a_tvalid <= 0;
                    end
                    
                    if (b_tvalid && b_tready) begin
                        b_tvalid <= 0;
                    end
                    
                    if (op_tvalid && op_tready) begin
                        op_tvalid <= 0;
                    end
                    
                    // Proceed to WAIT once all three channels have completed handshaking
                    if (!a_tvalid && !b_tvalid && !op_tvalid) begin
                        state <= WAIT;
                    end
                end
                
                // Wait for the Floating-Point IP to assert result_valid
                WAIT: begin
                    if (result_valid) begin
                        state <= DONE;
                    end
                end
                
                // Clear latched input registers and return to idle
                DONE: begin
                    r_data_1 <= 0;
                    r_data_2 <= 0;
                    state    <= START;
                end
                
                // Safe fallback to START state
                default: begin
                    state <= START;
                end
            endcase
        end
    end

endmodule
