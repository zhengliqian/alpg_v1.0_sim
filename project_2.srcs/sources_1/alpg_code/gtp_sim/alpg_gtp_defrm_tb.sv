`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company               : 
// Engineer              : 
// 
// Create Date           : 2025-12-27
// Module Name           : alpg_gtp_defrm_tb
// Project Name          : 
// Target Devices        : 
// Tool Versions         : Vivado 2020.2
// Description           : Testbench for alpg_gtp_defrm module with two lanes
// 
// Dependencies          : 
// 
// Revision              :
//                        Revision v0.01 - File Created
// Additional Comments   :
// 
//////////////////////////////////////////////////////////////////////////////////

module alpg_gtp_defrm_tb;

// Parameters
parameter CLK_PERIOD = 8; // 125MHz clock
parameter RX_DW = 32;
parameter RX_NUM_DW = 16;
parameter RX_DFX_DW = 4;
parameter RX_BYTE_NUM = RX_DW/8;

// Signals for both lanes
reg                               rst;
reg                               clk;
reg                               gt_tran_rdy;
reg        [RX_NUM_DW-1:0]        cfg_rx_data_num;

// Lane 0 signals
reg        [RX_DW-1:0]            rx_data_0;
reg        [RX_BYTE_NUM-1:0]      rx_charisk_0;
wire       [RX_DW-1:0]            rx_dfrm_data_0;
wire                              rx_dfrm_data_vld_0;
wire                              rx_start_0;
wire                              rx_done_0;
wire       [RX_DFX_DW-1:0]        dfx_rx_err_0;

// Lane 1 signals
reg        [RX_DW-1:0]            rx_data_1;
reg        [RX_BYTE_NUM-1:0]      rx_charisk_1;
wire       [RX_DW-1:0]            rx_dfrm_data_1;
wire                              rx_dfrm_data_vld_1;
wire                              rx_start_1;
wire                              rx_done_1;
wire       [RX_DFX_DW-1:0]        dfx_rx_err_1;

// Test variables
reg [31:0] test_count = 0;
reg [31:0] lane0_data_count = 0;
reg [31:0] lane1_data_count = 0;

// Clock generation
initial begin
    clk = 0;
    forever #(CLK_PERIOD/2) clk = ~clk;
end

// Reset generation
initial begin
    rst = 1;
    #100;
    rst = 0;
end

// Instantiate lane 0
alpg_gtp_defrm #(
    .RX_DW       (RX_DW),
    .RX_NUM_DW   (RX_NUM_DW),
    .RX_DFX_DW   (RX_DFX_DW),
    .RX_BYTE_NUM (RX_BYTE_NUM)
) u_alpg_gtp_defrm_0 (
    .rst            (rst),
    .clk            (clk),
    .gt_tran_rdy    (gt_tran_rdy),
    .cfg_rx_data_num(cfg_rx_data_num),
    .rx_data        (rx_data_0),
    .rx_charisk     (rx_charisk_0),
    .rx_dfrm_data   (rx_dfrm_data_0),
    .rx_dfrm_data_vld(rx_dfrm_data_vld_0),
    .rx_start       (rx_start_0),
    .rx_done        (rx_done_0),
    .dfx_rx_err     (dfx_rx_err_0)
);

// Instantiate lane 1
alpg_gtp_defrm #(
    .RX_DW       (RX_DW),
    .RX_NUM_DW   (RX_NUM_DW),
    .RX_DFX_DW   (RX_DFX_DW),
    .RX_BYTE_NUM (RX_BYTE_NUM)
) u_alpg_gtp_defrm_1 (
    .rst            (rst),
    .clk            (clk),
    .gt_tran_rdy    (gt_tran_rdy),
    .cfg_rx_data_num(cfg_rx_data_num),
    .rx_data        (rx_data_1),
    .rx_charisk     (rx_charisk_1),
    .rx_dfrm_data   (rx_dfrm_data_1),
    .rx_dfrm_data_vld(rx_dfrm_data_vld_1),
    .rx_start       (rx_start_1),
    .rx_done        (rx_done_1),
    .dfx_rx_err     (dfx_rx_err_1)
);

// Test sequence
initial begin
    // Initialize signals
    gt_tran_rdy = 0;
    cfg_rx_data_num = 8; // Expect 8 data words
    rx_data_0 = 'hbcbcbcbc;
    rx_charisk_0 = 'hf;
    rx_data_1 = 'hbcbcbcbc;
    rx_charisk_1 = 'hf;
    
    #150;
    
    // Enable transmission
    gt_tran_rdy = 1;
    
    // Wait for reset to complete
    #100;
    
    // Test case 1: Lane 0 starts first, Lane 1 starts later (different sync)
    $display("\n=== Test Case 1: Lane 0 starts first, Lane 1 starts later ===");
    test_count = 1;
    
    // Lane 0: Send frame with byte alignment 0
    send_lane0_frame(0, 0);
    
    // Lane 1: Send frame after a delay (different sync)
    #(CLK_PERIOD * 5);
    send_lane1_frame(0, 10);
    
    // Wait for both lanes to complete
    wait (rx_done_0 && rx_done_1);
    #100;
    
    // Test case 2: Different byte alignment for each lane, starting at the same time
    $display("\n=== Test Case 2: Different byte alignment for each lane, simultaneous start ===");
    test_count = 2;
    
    // Reset both lanes to idle
    rx_data_0 = 'hbcbcbcbc;
    rx_charisk_0 = 'hf;
    rx_data_1 = 'hbcbcbcbc;
    rx_charisk_1 = 'hf;
    repeat(5) @(posedge clk);
    
    // Both lanes: Start alignment sequence simultaneously but with different alignment
    // Using concurrent signal updates instead of fork-join
    
    // Send start alignment pattern - both lanes
    rx_data_0 = 'hbcbcbcbc;
    rx_charisk_0 = 'hf;
    rx_data_1 = 'hbcbcbcbc;
    rx_charisk_1 = 'hf;
    @(posedge clk);
    
    // Alignment pattern - different for each lane
    rx_data_0 = 'h1c1c1c1c; // Lane 0: alignment 0
    rx_charisk_0 = 'hf;
    rx_data_1 = 'h1c1cbcbc; // Lane 1: alignment 2
    rx_charisk_1 = 'hf;
    @(posedge clk);
    
    // Send frame header - both lanes
    rx_data_0 = 'h3c3c3c3c;
    rx_charisk_0 = 'hf;
    rx_data_1 = 'h3c3c3c3c;
    rx_charisk_1 = 'hf;
    @(posedge clk);
    
    rx_data_0 = 'h55aa55aa;
    rx_charisk_0 = 'h0;
    rx_data_1 = 'h55aa55aa;
    rx_charisk_1 = 'h0;
    @(posedge clk);
    
    // Send data - both lanes
    integer data_cnt;
    data_cnt = 0;
    while (data_cnt < 8) begin
        rx_data_0 = data_cnt * 32'h11111111 + 32'h00000001;
        rx_charisk_0 = 'h0;
        rx_data_1 = data_cnt * 32'h22222222 + 32'h00000001;
        rx_charisk_1 = 'h0;
        @(posedge clk);
        data_cnt = data_cnt + 1;
    end
    
    // Send frame end - both lanes
    rx_data_0 = 'hbfbfbfbf;
    rx_charisk_0 = 'h0;
    rx_data_1 = 'hbfbfbfbf;
    rx_charisk_1 = 'h0;
    @(posedge clk);
    
    // Back to idle - both lanes
    rx_data_0 = 'hbcbcbcbc;
    rx_charisk_0 = 'hf;
    rx_data_1 = 'hbcbcbcbc;
    rx_charisk_1 = 'hf;
    
    // Wait for both lanes to complete
    wait (rx_done_0 && rx_done_1);
    #100;
    
    // Test case 3: Lane 0 has data error, Lane 1 is correct
    $display("\n=== Test Case 3: Lane 0 has data error, Lane 1 is correct ===");
    test_count = 3;
    
    // Lane 0: Send frame with wrong data count
    send_lane0_frame_error(0, 0);
    
    // Lane 1: Send correct frame
    send_lane1_frame(0, 0);
    
    // Wait for both lanes to complete
    wait (rx_done_0 && rx_done_1);
    #100;
    
    // End of test
    $display("\n=== All tests completed ===");
    $finish;
end

// Task to send a complete frame on lane 0
// alignment: 0-3 (byte alignment)
// delay: number of clock cycles to delay before sending
 task send_lane0_frame;
    input [1:0] alignment;
    input [7:0] delay;
    
    integer i;
    
    begin
        // Delay if specified
        if (delay > 0) begin
            repeat(delay) @(posedge clk);
        end
        
        // Send idle pattern
        rx_data_0 = 'hbcbcbcbc;
        rx_charisk_0 = 'hf;
        repeat(5) @(posedge clk);
        
        // Send start alignment pattern (shifted based on alignment)
        case(alignment)
            0: begin
                rx_data_0 = 'hbcbcbcbc;
                rx_charisk_0 = 'hf;
                @(posedge clk);
                rx_data_0 = 'h1c1c1c1c;
                rx_charisk_0 = 'hf;
            end
            1: begin
                rx_data_0 = 'hbcbcbcbc;
                rx_charisk_0 = 'hf;
                @(posedge clk);
                rx_data_0 = 'h1c1c1cbc;
                rx_charisk_0 = 'hf;
            end
            2: begin
                rx_data_0 = 'hbcbcbcbc;
                rx_charisk_0 = 'hf;
                @(posedge clk);
                rx_data_0 = 'h1c1cbcbc;
                rx_charisk_0 = 'hf;
            end
            3: begin
                rx_data_0 = 'hbcbcbcbc;
                rx_charisk_0 = 'hf;
                @(posedge clk);
                rx_data_0 = 'h1cbcbcbc;
                rx_charisk_0 = 'hf;
            end
        endcase
        @(posedge clk);
        
        // Send frame header
        rx_data_0 = 'h3c3c3c3c;
        rx_charisk_0 = 'hf;
        @(posedge clk);
        rx_data_0 = 'h55aa55aa;
        rx_charisk_0 = 'h0;
        @(posedge clk);
        
        // Send data
        for (i = 0; i < 8; i = i + 1) begin
            rx_data_0 = i * 32'h11111111 + 32'h00000001;
            rx_charisk_0 = 'h0;
            @(posedge clk);
        end
        
        // Send frame end
        rx_data_0 = 'hbfbfbfbf;
        rx_charisk_0 = 'h0;
        @(posedge clk);
        
        // Back to idle
        rx_data_0 = 'hbcbcbcbc;
        rx_charisk_0 = 'hf;
    end
endtask

// Task to send a complete frame on lane 1
// alignment: 0-3 (byte alignment)
// delay: number of clock cycles to delay before sending
 task send_lane1_frame;
    input [1:0] alignment;
    input [7:0] delay;
    
    integer i;
    
    begin
        // Delay if specified
        if (delay > 0) begin
            repeat(delay) @(posedge clk);
        end
        
        // Send idle pattern
        rx_data_1 = 'hbcbcbcbc;
        rx_charisk_1 = 'hf;
        repeat(5) @(posedge clk);
        
        // Send start alignment pattern (shifted based on alignment)
        case(alignment)
            0: begin
                rx_data_1 = 'hbcbcbcbc;
                rx_charisk_1 = 'hf;
                @(posedge clk);
                rx_data_1 = 'h1c1c1c1c;
                rx_charisk_1 = 'hf;
            end
            1: begin
                rx_data_1 = 'hbcbcbcbc;
                rx_charisk_1 = 'hf;
                @(posedge clk);
                rx_data_1 = 'h1c1c1cbc;
                rx_charisk_1 = 'hf;
            end
            2: begin
                rx_data_1 = 'hbcbcbcbc;
                rx_charisk_1 = 'hf;
                @(posedge clk);
                rx_data_1 = 'h1c1cbcbc;
                rx_charisk_1 = 'hf;
            end
            3: begin
                rx_data_1 = 'hbcbcbcbc;
                rx_charisk_1 = 'hf;
                @(posedge clk);
                rx_data_1 = 'h1cbcbcbc;
                rx_charisk_1 = 'hf;
            end
        endcase
        @(posedge clk);
        
        // Send frame header
        rx_data_1 = 'h3c3c3c3c;
        rx_charisk_1 = 'hf;
        @(posedge clk);
        rx_data_1 = 'h55aa55aa;
        rx_charisk_1 = 'h0;
        @(posedge clk);
        
        // Send data
        for (i = 0; i < 8; i = i + 1) begin
            rx_data_1 = i * 32'h22222222 + 32'h00000001;
            rx_charisk_1 = 'h0;
            @(posedge clk);
        end
        
        // Send frame end
        rx_data_1 = 'hbfbfbfbf;
        rx_charisk_1 = 'h0;
        @(posedge clk);
        
        // Back to idle
        rx_data_1 = 'hbcbcbcbc;
        rx_charisk_1 = 'hf;
    end
endtask

// Task to send a frame with error on lane 0
 task send_lane0_frame_error;
    input [1:0] alignment;
    input [7:0] delay;
    
    integer i;
    
    begin
        // Delay if specified
        if (delay > 0) begin
            repeat(delay) @(posedge clk);
        end
        
        // Send idle pattern
        rx_data_0 = 'hbcbcbcbc;
        rx_charisk_0 = 'hf;
        repeat(5) @(posedge clk);
        
        // Send start alignment pattern
        rx_data_0 = 'hbcbcbcbc;
        rx_charisk_0 = 'hf;
        @(posedge clk);
        rx_data_0 = 'h1c1c1c1c;
        rx_charisk_0 = 'hf;
        @(posedge clk);
        
        // Send frame header
        rx_data_0 = 'h3c3c3c3c;
        rx_charisk_0 = 'hf;
        @(posedge clk);
        rx_data_0 = 'h55aa55aa;
        rx_charisk_0 = 'h0;
        @(posedge clk);
        
        // Send only 6 data words (should be 8)
        for (i = 0; i < 6; i = i + 1) begin
            rx_data_0 = i * 32'h11111111 + 32'h00000001;
            rx_charisk_0 = 'h0;
            @(posedge clk);
        end
        
        // Send frame end
        rx_data_0 = 'hbfbfbfbf;
        rx_charisk_0 = 'h0;
        @(posedge clk);
        
        // Back to idle
        rx_data_0 = 'hbcbcbcbc;
        rx_charisk_0 = 'hf;
    end
endtask

// Monitor lane 0 output
always @(posedge clk) begin
    if (rx_dfrm_data_vld_0) begin
        lane0_data_count <= lane0_data_count + 1;
        $display("Test %d - Lane 0: Data received: 0x%08h, Count: %d", 
                 test_count, rx_dfrm_data_0, lane0_data_count);
    end
    
    if (rx_start_0) begin
        lane0_data_count <= 0;
        $display("Test %d - Lane 0: Frame start detected", test_count);
    end
    
    if (rx_done_0) begin
        $display("Test %d - Lane 0: Frame end detected", test_count);
        if (dfx_rx_err_0[0]) begin
            $display("Test %d - Lane 0: ERROR - Header error", test_count);
        end
        if (dfx_rx_err_0[1]) begin
            $display("Test %d - Lane 0: ERROR - Data count error", test_count);
        end
        if (dfx_rx_err_0 == 0) begin
            $display("Test %d - Lane 0: Frame received successfully", test_count);
        end
    end
end

// Monitor lane 1 output
always @(posedge clk) begin
    if (rx_dfrm_data_vld_1) begin
        lane1_data_count <= lane1_data_count + 1;
        $display("Test %d - Lane 1: Data received: 0x%08h, Count: %d", 
                 test_count, rx_dfrm_data_1, lane1_data_count);
    end
    
    if (rx_start_1) begin
        lane1_data_count <= 0;
        $display("Test %d - Lane 1: Frame start detected", test_count);
    end
    
    if (rx_done_1) begin
        $display("Test %d - Lane 1: Frame end detected", test_count);
        if (dfx_rx_err_1[0]) begin
            $display("Test %d - Lane 1: ERROR - Header error", test_count);
        end
        if (dfx_rx_err_1[1]) begin
            $display("Test %d - Lane 1: ERROR - Data count error", test_count);
        end
        if (dfx_rx_err_1 == 0) begin
            $display("Test %d - Lane 1: Frame received successfully", test_count);
        end
    end
end

// VCD dump for waveform analysis
initial begin
    $dumpfile("alpg_gtp_defrm_tb.vcd");
    $dumpvars(0, alpg_gtp_defrm_tb);
end

endmodule