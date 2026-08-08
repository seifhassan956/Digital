`timescale 1ns / 1ps

module cache_controller #(
    parameter ADDR_WIDTH   = 16,
    parameter DATA_WIDTH   = 32,
    parameter cache_entries = 256,
    parameter Num_Ways     = 4
)(
    input  wire                  clk,
    
    input  wire                  CPU_WR,        
    input  wire                  CPU_RD,      

    input  wire [ADDR_WIDTH-1:0] mem_addr, 

    input  wire [DATA_WIDTH-1:0] data_in,  
    output wire [DATA_WIDTH-1:0] data_out,

    output wire                  hit,
    output wire                  read_miss
);

    // Parameter Calculations
    parameter WAYS_WIDTH  = $clog2(Num_Ways);
    parameter SET_WIDTH   = $clog2(cache_entries);
    parameter TAG_WIDTH   = ADDR_WIDTH - SET_WIDTH - WAYS_WIDTH;

    // RAM Interface Signals
    reg  ram_wr;
    wire [DATA_WIDTH-1:0] ram_data_out;
    wire [DATA_WIDTH-1:0] ram_data_in;

    assign ram_data_in = data_out; // write-through

    RAM #(
        .ADDRESS_WIDTH(ADDR_WIDTH),
        .DATA_WIDTH(DATA_WIDTH)
    ) ram_inst (
        .clk(clk),
        .WE(ram_wr),
        .RE(1'b1), 
        .Data_In(ram_data_in),
        .Address_Write(mem_addr),
        .Address_Read(mem_addr),
        .Data_Out(ram_data_out)
    );

    // Address Decoding 
    wire [TAG_WIDTH-1:0] tag;
    wire [SET_WIDTH-1:0] index;
    wire [WAYS_WIDTH-1:0] offset;

    assign tag    = mem_addr[ADDR_WIDTH-1 : ADDR_WIDTH-TAG_WIDTH];
    assign index  = mem_addr[ADDR_WIDTH-TAG_WIDTH-1 : WAYS_WIDTH];
    assign offset = mem_addr[WAYS_WIDTH-1:0];

    // Cache Interface
    wire cache_read_miss;
    wire [DATA_WIDTH-1:0] cache_data_in;
    
    // On read miss, provide data from RAM; otherwise use CPU data
    assign cache_data_in = cache_read_miss ? ram_data_out : data_in;

    cache #(
        .ADDR_WIDTH(ADDR_WIDTH),
        .DATA_WIDTH(DATA_WIDTH),
        .ways_width(WAYS_WIDTH),
        .sets_width(SET_WIDTH),
        .TAG_WIDTH(TAG_WIDTH)
    ) cache_inst (
        .clk(clk),
        .CPU_WR(CPU_WR),
        .CPU_RD(CPU_RD),
        .tag(tag),
        .set_index(index),
        .ways_index(offset),
        .data_in(cache_data_in),
        .data_out(data_out),
        .hit(hit),
        .read_miss(cache_read_miss)
    );

    // RAM Write Control Logic
    always @(posedge clk) begin
        ram_wr <= 1'b0;

        // Only write to RAM on CPU write (write-through policy)
        if (!cache_read_miss && CPU_WR) begin
            ram_wr <= 1'b1;
        end
    end

    // Output Assignment
    assign read_miss = cache_read_miss;

endmodule