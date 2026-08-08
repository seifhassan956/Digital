`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/21/2025 01:08:00 PM
// Design Name: Cache with LRU replacement
// Module Name: cache
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: Synthesizable cache module
// 
//////////////////////////////////////////////////////////////////////////////////

module cache #(
    parameter ADDR_WIDTH  = 32,
    parameter DATA_WIDTH  = 32,
    parameter ways_width  = 2,    
    parameter sets_width  = 4,  
    parameter TAG_WIDTH   = ADDR_WIDTH - sets_width - ways_width
)(
    input  wire clk,

    input  wire CPU_WR,
    input  wire CPU_RD,

    input  wire [TAG_WIDTH-1:0] tag,
    input  wire [sets_width-1:0] set_index,
    input  wire [ways_width-1:0] ways_index,

    input  wire [DATA_WIDTH-1:0] data_in,
    output reg  [DATA_WIDTH-1:0] data_out,

    output reg hit,
    output reg read_miss
);

    localparam NUM_SETS = 2**sets_width;
    localparam NUM_WAYS = 2**ways_width;

    reg [TAG_WIDTH + DATA_WIDTH-1:0] cache_mem [0:NUM_SETS-1][0:NUM_WAYS-1];
    reg valid [0:NUM_SETS-1][0:NUM_WAYS-1];


    wire [ways_width-1:0] replace_cache_address;
    wire write_enable;
    assign write_enable = CPU_WR | read_miss;

    LRU_FIFO #(
        .SETS_WIDTH(sets_width),
        .WAYS_WIDTH(ways_width)
    ) fifo_inst (
        .clk(clk),
        .rst_n(1'b1),
        .write_enable(write_enable),
        .set_index(set_index),
        .address_in(ways_index),
        .replace_way(replace_cache_address)
    );

    reg found;

    integer i, j;
    initial begin
        for (i = 0; i < NUM_SETS; i = i + 1) begin
            for (j = 0; j < NUM_WAYS; j = j + 1) begin
                valid[i][j] = 1'b0;
            end
        end

        read_miss <= 1'b0;
        data_out <= 0;
    end

    integer w;
    always @(posedge clk) begin
        found = 1'b0;
        hit <= 1'b0;

        // Write operation or handling previous read miss
        if (read_miss || CPU_WR) begin

            // Search for empty entry in set
            for (w = 0; w < NUM_WAYS; w = w + 1) begin
                if (~valid[set_index][w] && ~found) begin

                    cache_mem[set_index][w] <= {tag, data_in};
                    valid[set_index][w] <= 1'b1;

                    found = 1'b1;
                    hit <= 1'b1;
                end
            end

            // No empty entry: replace using LRU
            if (found == 1'b0) begin
                cache_mem[set_index][replace_cache_address] <= {tag, data_in};
            end

            data_out <= data_in;
            
            // Write
            if (read_miss) begin
                read_miss <= 1'b0;
            end
        end

        // Read operation
        else if (CPU_RD) begin
            read_miss <= 1'b1;
            for (w = 0; w < NUM_WAYS; w = w + 1) begin
                if (valid[set_index][w] && 
                    cache_mem[set_index][w][TAG_WIDTH+DATA_WIDTH-1 : DATA_WIDTH] == tag) begin
                        
                    data_out <= cache_mem[set_index][w][DATA_WIDTH-1:0];

                    read_miss <= 1'b0;
                    hit <= 1'b1;
                end
            end
        end
    end

endmodule
