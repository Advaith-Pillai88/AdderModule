module result_buffer import calculator_pkg::*; (
    input logic clk_i,
    input logic rst_i,
    input logic [DATA_W-1:0] result_i,
    input logic loc_sel,
    output logic [MEM_WORD_SIZE-1:0] buffer_o
);

logic [MEM_WORD_SIZE-1:0] internal_buffer;

always_ff @(posedge clk_i) begin
    if (rst_i) internal_buffer <= '0;
    else begin
        if (loc_sel == 1'b0) internal_buffer[31:0]   <= result_i;
        else                 internal_buffer[63:32] <= result_i;
    end
end

assign buffer_o = internal_buffer;

endmodule
