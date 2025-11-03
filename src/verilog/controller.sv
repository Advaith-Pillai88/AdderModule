module controller import calculator_pkg::*;(
    input logic clk_i,
    input logic rst_i,

    // Memory Access
    input logic [ADDR_W-1:0] read_start_addr,
    input logic [ADDR_W-1:0] read_end_addr,
    input logic [ADDR_W-1:0] write_start_addr,
    input logic [ADDR_W-1:0] write_end_addr,

    // Control
    output logic write,
    output logic [ADDR_W-1:0] w_addr,
    output logic [MEM_WORD_SIZE-1:0] w_data,
    output logic read,
    output logic [ADDR_W-1:0] r_addr,
    input  logic [MEM_WORD_SIZE-1:0] r_data,

    // Buffer Control (1 = upper, 0 = lower)
    output logic buffer_control,

    // These go into adder
    output logic [DATA_W-1:0] op_a,
    output logic [DATA_W-1:0] op_b,
    input  logic [MEM_WORD_SIZE-1:0] buff_result
);

    state_t state, next;
    logic [ADDR_W-1:0] read_addr,  read_addr_next;
    logic [ADDR_W-1:0] write_addr, write_addr_next;

    // Register to hold **valid read data** after 1-cycle SRAM latency
    logic [MEM_WORD_SIZE-1:0] read_data_reg;

    always_ff @(posedge clk_i) begin
        if (rst_i) begin
            state <= S_IDLE;
            read_addr <= '0;
            write_addr <= '0;
            buffer_control <= 1'b0;
            read_data_reg <= '0;
        end else begin
            state <= next;
            read_addr <= read_addr_next;
            write_addr <= write_addr_next;

            // Latch read data **one cycle after read is asserted**
            if (read)
                read_data_reg <= r_data;

            // Toggle buffer_control on transition to S_WRITE
            if (state == S_ADD && next == S_WRITE)
                buffer_control <= ~buffer_control;
        end
    end

    always_comb begin
        // Defaults
        next            = state;
        read            = 0;
        write           = 0;
        r_addr          = read_addr;
        w_addr          = write_addr;
        w_data          = '0;
        op_a            = '0;
        op_b            = '0;
        read_addr_next  = read_addr;
        write_addr_next = write_addr;

        case (state)
            S_IDLE: begin
                read_addr_next  = read_start_addr;
                write_addr_next = write_start_addr;
                next = S_READ;
            end

            S_READ: begin
                read           = 1;
                r_addr         = read_addr;
                read_addr_next = read_addr + 1;
                next           = S_ADD; // next cycle uses latched data
            end

            S_ADD: begin
                // Use registered read data
                op_a = read_data_reg[31:0];
                op_b = read_data_reg[63:32];

                if (buffer_control)
                    next = S_WRITE;
                else
                    next = S_READ;
            end

            S_WRITE: begin
                write           = 1;
                w_addr          = write_addr;
                w_data          = buff_result;
                write_addr_next = write_addr + 1;
                if (w_addr < write_end_addr)
                    next = S_READ;
                else
                    next = S_END;
            end

            S_END: next = S_END;
        endcase
    end
endmodule
