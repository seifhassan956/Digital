`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/22/2025 05:22:35 AM
// Design Name: 
// Module Name: LRU_FIFO
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: LRU/FIFO replacement for cache
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////

module LRU_FIFO #(
    parameter SETS_WIDTH = 32,
    parameter WAYS_WIDTH = 8
)(
    input wire clk,
    input wire rst_n,
    
    input wire [SETS_WIDTH-1:0] set_index,         
    input wire [WAYS_WIDTH-1:0] address_in, 

    input wire                   write_enable, 
    input wire                   rd_en,      

    // Output - which way to replace
    output wire [WAYS_WIDTH-1:0] replace_way
);

    reg [WAYS_WIDTH-1:0] fifo_mem [0:2**SETS_WIDTH-1][0:2**WAYS_WIDTH-1];
    reg [WAYS_WIDTH-1:0] WR_ptr [0:2**SETS_WIDTH-1];
    reg [WAYS_WIDTH-1:0] RD_ptr [0:2**SETS_WIDTH-1];

    reg full [0:2**SETS_WIDTH-1];

    initial begin
        for (i = 0; i < 2**SETS_WIDTH; i = i + 1) begin
            WR_ptr[i] <= 0;
            RD_ptr[i] <= 0;
            full[i] <= 0;
        end
    end

    integer i;
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            for (i = 0; i < 2**SETS_WIDTH; i = i + 1) begin
                WR_ptr[i] <= 0;
                RD_ptr[i] <= 0;
                full[i] <= 0;
            end

        end else if (write_enable) begin
            if (full[set_index]) begin
                RD_ptr[set_index] <= RD_ptr[set_index] + 1'b1;
            
                if (RD_ptr[set_index] == 2**WAYS_WIDTH-1) begin
                    RD_ptr[set_index] <= 0;
                end
            end


            fifo_mem[set_index][WR_ptr[set_index]] <= address_in;

            WR_ptr[set_index] <= WR_ptr[set_index] + 1'b1;
            
            if (WR_ptr[set_index] == 2**WAYS_WIDTH-1) begin
                WR_ptr[set_index] <= 0;
                full[set_index] <= 1'b1;
            end
        end
    end

    assign replace_way = fifo_mem[set_index][RD_ptr[set_index]];

endmodule