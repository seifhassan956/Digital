`timescale 1ns / 1ps

module cache_controller_tb;

    // Parameters
    localparam ADDR_WIDTH = 16;
    localparam DATA_WIDTH = 32;

    // DUT signals
    reg clk;
    reg CPU_WR;
    reg CPU_RD;
    reg [ADDR_WIDTH-1:0] mem_addr;
    reg [DATA_WIDTH-1:0] data_in;

    wire [DATA_WIDTH-1:0] data_out;
    wire hit;
    wire read_miss;

    // Clock generation 
    initial clk = 0;
    always #5 clk = ~clk;

    // Instantiate DUT
    cache_controller #(
        .ADDR_WIDTH(ADDR_WIDTH),
        .DATA_WIDTH(DATA_WIDTH),
        .cache_entries(256),
        .Num_Ways(4)
    ) uut (
        .clk(clk),
        .CPU_WR(CPU_WR),
        .CPU_RD(CPU_RD),
        .mem_addr(mem_addr),
        .data_in(data_in),
        .data_out(data_out),
        .hit(hit),
        .read_miss(read_miss)
    );

    task print_table_header;
        begin
            $display("\n+--------+------+-------+-----------+-----------+-----------+-----+------+");
            $display("| Time   | OP   | ADDR  | DATA_IN   | DATA_OUT  | RAM_DATA  | HIT | MISS |");
            $display("+--------+------+-------+-----------+-----------+-----------+-----+------+");
        end
    endtask

    task print_table_footer;
        begin
            $display("+--------+------+-------+-----------+-----------+-----------+-----+------+");
        end
    endtask

    always @(posedge clk) begin
        if (CPU_WR || CPU_RD) begin
            #1; 
            $display("| %6t | %s | %5h | %9h | %9h | %9h |  %b  |  %b   |",
                     $time,
                     CPU_WR ? "WR" : "RD",
                     mem_addr,
                     data_in,
                     data_out,
                     uut.ram_inst.ram_mem[mem_addr],
                     hit,
                     read_miss);
        end
    end

    // RAM Memory Display
    task display_ram_table;
        input [ADDR_WIDTH-1:0] start_addr;
        input [ADDR_WIDTH-1:0] end_addr;
        integer i;
        begin
            $display("\n+-------------+-------------+");
            $display("| RAM Address | RAM Data    |");
            $display("+-------------+-------------+");
            for (i = start_addr; i <= end_addr; i = i + 1) begin
                $display("| 0x%08h  | 0x%08h  |", i, uut.ram_inst.ram_mem[i]);
            end
            $display("+-------------+-------------+");
        end
    endtask

    // Test sequence
    initial begin
        // Init
        CPU_WR   = 0;
        CPU_RD   = 0;
        mem_addr = 0;
        data_in  = 0;

        #20;

        // MULTIPLE READS
        $display("\n=== TEST 1: Multiple Reads ===");
        print_table_header;

        mem_addr = 16'h0010;
        CPU_RD = 1;
        #10 CPU_RD = 0;
        #20;

        mem_addr = 16'h0014;
        CPU_RD = 1;
        #10 CPU_RD = 0;
        #20;

        mem_addr = 16'h0018;
        CPU_RD = 1;
        #10 CPU_RD = 0;
        #20;

        print_table_footer;

        // CACHE MISS
        $display("\n=== TEST 2: Cache Miss (Same Set, Different Tag) ===");
        print_table_header;

        mem_addr = 16'h0010;
        CPU_RD   = 1;
        #10 CPU_RD = 0;
        #30;

        print_table_footer;

        // MULTIPLE WRITES
        $display("\n=== TEST 3: Multiple Writes ===");
        print_table_header;

        mem_addr = 16'h0010;
        data_in  = 32'hAAAA1111;
        CPU_WR   = 1;
        #10 CPU_WR = 0;
        #20;

        mem_addr = 16'h0020;
        data_in  = 32'hBBBB2222;
        CPU_WR   = 1;
        #10 CPU_WR = 0;
        #20;

        mem_addr = 16'h0030;
        data_in  = 32'hCCCC3333;
        CPU_WR   = 1;
        #10 CPU_WR = 0;
        #20;

        print_table_footer;

        // READ AFTER WRITE
        $display("\n=== TEST 4: Read After Write ===");
        print_table_header;

        mem_addr = 16'h0010;
        CPU_RD   = 1;
        #10 CPU_RD = 0;
        #20;

        mem_addr = 16'h0020;
        CPU_RD   = 1;
        #10 CPU_RD = 0;
        #20;

        mem_addr = 16'h0030;
        CPU_RD   = 1;
        #10 CPU_RD = 0;
        #20;

        print_table_footer;

        // FINAL MISS
        $display("\n=== TEST 5: Final Cache Miss ===");
        print_table_header;

        mem_addr = 16'h011f;
        CPU_RD   = 1;
        #10 CPU_RD = 0;
        #40;

        print_table_footer;

        // RAM MEMORY DUMP
        $display("\n=== RAM MEMORY CONTENTS ===");
        display_ram_table(16'h0000, 16'h003F);

        $display("\n=== SIMULATION COMPLETE ===\n");
        $stop;
    end

endmodule