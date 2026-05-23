// Self-checking testbench for the parameterizable circular FIFO
//
// Test plan:
//   TC1  - Reset verification
//   TC2  - Single write then single read
//   TC3  - Burst write until FULL, verify full flag
//   TC4  - Burst read until EMPTY, verify data integrity
//   TC5  - Simultaneous write & read (same cycle)
//   TC6  - Write to full, attempt overflow (should be silently dropped)
//   TC7  - Read from empty, attempt underflow (rd_data must not change)
//   TC8  - Wrap-around pointer test (fill → drain → fill again)
//   TC9  - fill_level counter verification
//   TC10 - Random stimulus with golden model comparison

`timescale 1ns/1ps

module fifo_tb;

    // Parameters – must match DUT defaults
    localparam DATA_WIDTH = 32;
    localparam DEPTH      = 16;
    localparam ADDR_WIDTH = $clog2(DEPTH);
    localparam CLK_PERIOD = 10;  // 100 MHz

    // DUT connections
    reg                   clk;
    reg                   rst_n;
    reg                   wr_en;
    reg  [DATA_WIDTH-1:0] wr_data;
    reg                   rd_en;
    wire [DATA_WIDTH-1:0] rd_data;
    wire                  full;
    wire                  empty;
    wire [ADDR_WIDTH:0]   fill_level;

    // Instantiate DUT
    fifo #(
        .DATA_WIDTH (DATA_WIDTH),
        .DEPTH      (DEPTH),
        .ADDR_WIDTH (ADDR_WIDTH)
    ) dut (
        .clk        (clk),
        .rst_n      (rst_n),
        .wr_en      (wr_en),
        .wr_data    (wr_data),
        .rd_en      (rd_en),
        .rd_data    (rd_data),
        .full       (full),
        .empty      (empty),
        .fill_level (fill_level)
    );

    // Clock generator
    initial clk = 0;
    always #(CLK_PERIOD/2) clk = ~clk;

    // Golden-model queue (for random-stimulus comparison)
    reg [DATA_WIDTH-1:0] golden_q [0:DEPTH-1];
    integer              golden_head, golden_tail, golden_count;

    task golden_reset;
        integer i;
        begin
            golden_head  = 0;
            golden_tail  = 0;
            golden_count = 0;
            for (i = 0; i < DEPTH; i = i+1)
                golden_q[i] = 0;
        end
    endtask

    task golden_write;
        input [DATA_WIDTH-1:0] d;
        begin
            if (golden_count < DEPTH) begin
                golden_q[golden_tail] = d;
                golden_tail = (golden_tail + 1) % DEPTH;
                golden_count = golden_count + 1;
            end
        end
    endtask

    function [DATA_WIDTH-1:0] golden_read;
        input dummy;
        begin
            if (golden_count > 0) begin
                golden_read  = golden_q[golden_head];
                golden_head  = (golden_head + 1) % DEPTH;
                golden_count = golden_count - 1;
            end else begin
                golden_read = {DATA_WIDTH{1'bx}};
            end
        end
    endfunction

    // Scoreboard & test tracking
    integer pass_cnt, fail_cnt, tc;
    reg [DATA_WIDTH-1:0] expected;

    task check;
        input [DATA_WIDTH-1:0] got;
        input [DATA_WIDTH-1:0] exp;
        input [127:0]          msg;
        begin
            if (got === exp) begin
                $display("  [PASS] TC%0d %s | got=0x%08h", tc, msg, got);
                pass_cnt = pass_cnt + 1;
            end else begin
                $display("  [FAIL] TC%0d %s | got=0x%08h  exp=0x%08h", tc, msg, got, exp);
                fail_cnt = fail_cnt + 1;
            end
        end
    endtask

    task check1;
        input       got;
        input       exp;
        input [127:0] msg;
        begin
            if (got === exp) begin
                $display("  [PASS] TC%0d %s | got=%b", tc, msg, got);
                pass_cnt = pass_cnt + 1;
            end else begin
                $display("  [FAIL] TC%0d %s | got=%b  exp=%b", tc, msg, got, exp);
                fail_cnt = fail_cnt + 1;
            end
        end
    endtask

    // helper tasks
    task do_write;
        input [DATA_WIDTH-1:0] d;
        begin
            @(negedge clk);
            wr_en   = 1;
            wr_data = d;
            rd_en   = 0;
            @(posedge clk); #1;
            wr_en   = 0;
        end
    endtask

    task do_read;
        begin
            @(negedge clk);
            rd_en = 1;
            wr_en = 0;
            @(posedge clk); #1;
            rd_en = 0;
        end
    endtask

    task do_reset;
        begin
            @(negedge clk);
            rst_n   = 0;
            wr_en   = 0;
            rd_en   = 0;
            wr_data = 0;
            repeat(3) @(posedge clk);
            @(negedge clk);
            rst_n = 1;
            @(posedge clk); #1;
        end
    endtask

    // Main test sequence
    integer i;
    reg [DATA_WIDTH-1:0] rdata_prev;

    initial begin
        pass_cnt = 0;
        fail_cnt = 0;
        golden_reset;

        // TC1 – Reset verification
        tc = 1;
        $display("\n=== TC%0d: Reset Verification ===", tc);
        do_reset;
        check1(empty, 1, "empty after reset");
        check1(full,  0, "not full after reset");
        check(fill_level, 0, "fill_level==0 after reset");

        // TC2 – Single write then single read
        tc = 2;
        $display("\n=== TC%0d: Single Write / Read ===", tc);
        do_write(32'hDEAD_BEEF);
        check1(empty, 0, "not empty after 1 write");
        check(fill_level, 1, "fill_level==1");
        do_read;
        check(rd_data, 32'hDEAD_BEEF, "rd_data correct");
        check1(empty, 1, "empty after read");

        // TC3 – Burst write to FULL
        tc = 3;
        $display("\n=== TC%0d: Burst Write to FULL ===", tc);
        for (i = 0; i < DEPTH; i = i+1)
            do_write(i);
        check1(full,  1, "full flag asserted");
        check1(empty, 0, "not empty when full");
        check(fill_level, DEPTH, "fill_level==DEPTH");

        // TC4 – Burst read until EMPTY, check data integrity
        tc = 4;
        $display("\n=== TC%0d: Burst Read & Data Integrity ===", tc);
        for (i = 0; i < DEPTH; i = i+1) begin
            do_read;
            check(rd_data, i, "sequential read data");
        end
        check1(empty, 1, "empty after full drain");
        check1(full,  0, "not full after drain");

        // TC5 – Simultaneous Write & Read (same clock edge)
        tc = 5;
        $display("\n=== TC%0d: Simultaneous Write & Read ===", tc);
        // Pre-load one word
        do_write(32'hCAFE_0001);
        // Now drive wr+rd together
        @(negedge clk);
        wr_en   = 1;
        wr_data = 32'hCAFE_0002;
        rd_en   = 1;
        @(posedge clk); #1;
        wr_en = 0; rd_en = 0;
        // rd_data should hold the word that was in the FIFO before this cycle
        check(rd_data, 32'hCAFE_0001, "simultaneous: rd sees old head");
        // Now read the second word
        do_read;
        check(rd_data, 32'hCAFE_0002, "simultaneous: second word correct");
        check1(empty, 1, "empty after sim-rd drain");

        // TC6 – Overflow protection (write to full FIFO, must be dropped)
        tc = 6;
        $display("\n=== TC%0d: Overflow Protection ===", tc);
        for (i = 0; i < DEPTH; i = i+1)
            do_write(32'hAAAA_0000 + i);
        // Attempt one extra write
        do_write(32'hBAD_BAAAD);
        check1(full,  1, "still full after overflow attempt");
        check(fill_level, DEPTH, "fill_level unchanged");
        // Drain and verify no corruption
        for (i = 0; i < DEPTH; i = i+1) begin
            do_read;
            check(rd_data, 32'hAAAA_0000 + i, "post-overflow data intact");
        end
        check1(empty, 1, "empty after drain");

        // TC7 – Underflow protection (read from empty, rd_data must not change)
        tc = 7;
        $display("\n=== TC%0d: Underflow Protection ===", tc);
        // Write and read one word to set rd_data
        do_write(32'hFACE_CAFE);
        do_read;
        rdata_prev = rd_data;
        // Now try reading from empty
        do_read;
        check(rd_data, rdata_prev, "rd_data unchanged on underflow");
        check1(empty, 1, "still empty after underflow attempt");

        // TC8 – Wrap-around pointer test
        tc = 8;
        $display("\n=== TC%0d: Pointer Wrap-around ===", tc);
        // Fill half, drain half (advance pointers into upper half)
        for (i = 0; i < DEPTH/2; i = i+1) do_write(32'h1000 + i);
        for (i = 0; i < DEPTH/2; i = i+1) do_read;
        // Now fill again – pointers must wrap correctly
        for (i = 0; i < DEPTH; i = i+1) do_write(32'h2000 + i);
        check1(full,  1, "full after wrap fill");
        for (i = 0; i < DEPTH; i = i+1) begin
            do_read;
            check(rd_data, 32'h2000 + i, "wrap-around data correct");
        end
        check1(empty, 1, "empty after wrap drain");

        // TC9 – fill_level tracking
        tc = 9;
        $display("\n=== TC%0d: fill_level Tracking ===", tc);
        for (i = 1; i <= DEPTH; i = i+1) begin
            do_write(i);
            check(fill_level, i, "fill_level increments");
        end
        for (i = DEPTH-1; i >= 0; i = i-1) begin
            do_read;
            check(fill_level, i, "fill_level decrements");
        end

        // TC10 – Random stimulus vs golden model
        tc = 10;
        $display("\n=== TC%0d: Random Stimulus vs Golden Model ===", tc);
        do_reset;
        golden_reset;
        begin : rand_test
            integer seed;
            reg [DATA_WIDTH-1:0] rval, exp_val;
            reg do_wr, do_rd;
            seed = 42;
            repeat (200) begin
                // Random decision
                do_wr = ($random(seed) % 3 != 0);  // ~67% write
                do_rd = ($random(seed) % 3 != 0);  // ~67% read
                rval  = $random(seed);

                if (do_wr && !full) begin
                    golden_write(rval);
                    @(negedge clk);
                    wr_en = 1; wr_data = rval; rd_en = 0;
                    @(posedge clk); #1;
                    wr_en = 0;
                end

                if (do_rd && !empty && golden_count > 0) begin
                    exp_val = golden_read(0);
                    @(negedge clk);
                    rd_en = 1; wr_en = 0;
                    @(posedge clk); #1;
                    rd_en = 0;
                    check(rd_data, exp_val, "random: data matches golden");
                end

                // Cross-check flags
                if (golden_count == 0)
                    check1(empty, 1, "random: empty flag matches golden");
                if (golden_count == DEPTH)
                    check1(full, 1, "random: full flag matches golden");
                check(fill_level, golden_count, "random: fill_level matches golden");
            end
        end

        // Summary
        $display("  TEST COMPLETE: %0d PASSED  /  %0d FAILED", pass_cnt, fail_cnt);
        if (fail_cnt == 0)
            $display("  *** ALL TESTS PASSED – RTL READY FOR SYNTHESIS ***\n");
        else
            $display("  *** FAILURES DETECTED – FIX RTL BEFORE SYNTHESIS ***\n");

        $finish;
    end

    // Timeout watchdog
    initial begin
        #500000;
        $display("[WATCHDOG] Simulation timeout!");
        $finish;
    end

    // Optional: waveform dump for GTKWave
    initial begin
        $dumpfile("fifo_tb.vcd");
        $dumpvars(0, fifo_tb);
    end

endmodule
