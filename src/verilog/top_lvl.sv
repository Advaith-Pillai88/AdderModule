module top_lvl import calculator_pkg::*; (
    input logic clk,
    input logic rst,

    // Memory Config
    input logic [ADDR_W-1:0] read_start_addr,
    input logic [ADDR_W-1:0] read_end_addr,
    input logic [ADDR_W-1:0] write_start_addr,
    input logic [ADDR_W-1:0] write_end_addr
);

    // Wires and logic
    logic [DATA_W-1:0] mem_din, mem_dout_A, mem_dout_B;
    logic [ADDR_W-1:0] mem_r_addr, mem_w_addr;
    logic mem_write_enable, mem_read_enable;

    logic [DATA_W-1:0] adder_a, adder_b, adder_result;
    logic [MEM_WORD_SIZE-1:0] resbuf_out; // 64-bit buffer output
    logic resbuf_loc_sel; // control from controller

    // Register to hold stable SRAM output for controller (1-cycle pipeline)
    logic [MEM_WORD_SIZE-1:0] r_data_reg;

    always_ff @(posedge clk) begin
        if (rst)
            r_data_reg <= '0;
        else if (mem_read_enable)
            r_data_reg <= {mem_dout_B, mem_dout_A};
    end

    // Controller instantiation
    controller u_ctrl (
        .clk_i(clk),
        .rst_i(rst),

        // Memory access
        .read_start_addr(read_start_addr),
        .read_end_addr(read_end_addr),
        .write_start_addr(write_start_addr),
        .write_end_addr(write_end_addr),
        .write(mem_write_enable),
        .w_addr(mem_w_addr),
        .w_data(mem_din),
        .read(mem_read_enable),
        .r_addr(mem_r_addr),
        .r_data(r_data_reg), // valid data after 1-cycle latency

        // Buffer control
        .buffer_control(resbuf_loc_sel),

        // Adder operands
        .op_a(adder_a),
        .op_b(adder_b),

        // Adder result back into buffer
        .buff_result(resbuf_out)
    );

    // SRAM A (lower half)
    sky130_sram_2kbyte_1rw1r_32x512_8 sram_A (
    `ifdef USE_POWER_PINS
        .vccd1(vccd1),
        .vssd1(vssd1),
    `endif
        .clk0(clk),
        .csb0(~mem_write_enable),
        .web0(~mem_write_enable),
        .wmask0(4'hF),
        .addr0(mem_w_addr),
        .din0(mem_din),
        .dout0(),
        .clk1(clk),
        .csb1(~mem_read_enable),
        .addr1(mem_r_addr),
        .dout1(mem_dout_A)
    );

    // SRAM B (upper half)
    sky130_sram_2kbyte_1rw1r_32x512_8 sram_B (
    `ifdef USE_POWER_PINS
        .vccd1(vccd1),
        .vssd1(vssd1),
    `endif
        .clk0(clk),
        .csb0(~mem_write_enable),
        .web0(~mem_write_enable),
        .wmask0(4'hF),
        .addr0(mem_w_addr),
        .din0(mem_din),
        .dout0(),
        .clk1(clk),
        .csb1(~mem_read_enable),
        .addr1(mem_r_addr),
        .dout1(mem_dout_B)
    );

    // Adder
    adder32 u_adder (
        .a_i(adder_a),
        .b_i(adder_b),
        .sum_o(adder_result)
    );

    // Result buffer
    result_buffer u_resbuf (
        .clk_i(clk),
        .rst_i(rst),
        .result_i(adder_result),
        .loc_sel(resbuf_loc_sel),
        .buffer_o(resbuf_out)
    );

endmodule
