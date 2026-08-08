`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/21/2025 12:56:58 PM
// Design Name: 
// Module Name: RAM
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module RAM #(parameter ADDRESS_WIDTH = 16 , parameter DATA_WIDTH = 32)(
    input clk,

    input WE, RE,

    input [DATA_WIDTH - 1:0] Data_In,

    input [ADDRESS_WIDTH - 1:0] Address_Write,
    input [ADDRESS_WIDTH - 1:0] Address_Read,

    output reg [DATA_WIDTH - 1:0] Data_Out
    );

    reg [DATA_WIDTH - 1:0] ram_mem [2**ADDRESS_WIDTH - 1:0];

    initial begin
        $readmemh("E:/digital/vivado_projects/CA_project/CA_project.srcs/sources_1/new/RAM.mem", ram_mem);
    end

    always @ (posedge clk) begin
        if(WE) begin
            ram_mem[Address_Write] <= Data_In;
        end
        if (RE) begin
            Data_Out <= ram_mem[Address_Read];
        end
    end
    

endmodule