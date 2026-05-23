// Parameterizable synchronous circular-buffer FIFO
// Default: 16 words deep x 32 bits wide
// Parameters : DATA_WIDTH  : width of each data word        (default 32)
//              DEPTH       : number of entries (must be 2^N)(default 16)
//              ADDR_WIDTH  : log2(DEPTH)                    (default 4)

`timescale 1ns/1ps

module fifo #(
    parameter DATA_WIDTH = 32,
    parameter DEPTH      = 16,
    parameter ADDR_WIDTH = $clog2(DEPTH)   // 4 for DEPTH=16
)(
    // Clock & Reset
    input  wire                  clk,
    input  wire                  rst_n,     // active-low synchronous reset

    // Write port
    input  wire                  wr_en,
    input  wire [DATA_WIDTH-1:0] wr_data,

    // Read port
    input  wire                  rd_en,
    output reg  [DATA_WIDTH-1:0] rd_data,

    // Status flags
    output wire                  full,
    output wire                  empty,
    output wire [ADDR_WIDTH:0]   fill_level  // 0 .. DEPTH
);

    // Internal storage & pointers
    reg [DATA_WIDTH-1:0] mem [0:DEPTH-1];

    // Pointers are one bit wider than the address to distinguish full vs empty
    // Technique: Gray-code-safe binary wrap-around comparison
    reg [ADDR_WIDTH:0] wr_ptr;   // MSB = wrap bit
    reg [ADDR_WIDTH:0] rd_ptr;

    // Status logic : empty : pointers are equal (same wrap parity, same address)
    //                full  : MSBs differ (wrap bits differ) but lower bits are equal
    assign empty      = (wr_ptr == rd_ptr);
    assign full       = (wr_ptr[ADDR_WIDTH]   != rd_ptr[ADDR_WIDTH]) &&
                        (wr_ptr[ADDR_WIDTH-1:0] == rd_ptr[ADDR_WIDTH-1:0]);
    assign fill_level = wr_ptr - rd_ptr;   // unsigned subtraction wraps correctly

    // Write logic
    always @(posedge clk) begin
        if (!rst_n) begin
            wr_ptr <= {(ADDR_WIDTH+1){1'b0}};
        end else if (wr_en && !full) begin
            mem[wr_ptr[ADDR_WIDTH-1:0]] <= wr_data;
            wr_ptr <= wr_ptr + 1'b1;
        end
    end

    // Read logic  (registered / synchronous read infers BRAM on FPGAs/ASICs)
    always @(posedge clk) begin
        if (!rst_n) begin
            rd_ptr  <= {(ADDR_WIDTH+1){1'b0}};
            rd_data <= {DATA_WIDTH{1'b0}};
        end else if (rd_en && !empty) begin
            rd_data <= mem[rd_ptr[ADDR_WIDTH-1:0]];
            rd_ptr  <= rd_ptr + 1'b1;
        end
    end

endmodule
