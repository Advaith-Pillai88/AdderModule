// OpenRAM SRAM model
// Words: 512
// Word size: 32
// Write size: 8

`ifndef SRAM
`define SRAM

module sky130_sram_2kbyte_1rw1r_32x512_8(
`ifdef USE_POWER_PINS
    vccd1,
    vssd1,
`endif
// Port 0: RW
    clk0, csb0, web0, wmask0, addr0, din0, dout0,
// Port 1: R
    clk1, csb1, addr1, dout1
  );

  parameter NUM_WMASKS = 4 ;
  parameter DATA_WIDTH = 32 ;
  parameter ADDR_WIDTH = 9 ;
  parameter RAM_DEPTH = 1 << ADDR_WIDTH;
  parameter DELAY = 1.25;
  parameter VERBOSE = 0 ; 
  parameter T_HOLD = 0 ;

`ifdef USE_POWER_PINS
    inout vccd1;
    inout vssd1;
`endif

  input  clk0;
  input  csb0;
  input  web0;
  input [NUM_WMASKS-1:0] wmask0;
  input [ADDR_WIDTH-1:0] addr0;
  input [DATA_WIDTH-1:0] din0;
  output [DATA_WIDTH-1:0] dout0;

  input  clk1;
  input  csb1;
  input [ADDR_WIDTH-1:0] addr1;
  output [DATA_WIDTH-1:0] dout1;

  reg  csb0_reg, web0_reg;
  reg [NUM_WMASKS-1:0] wmask0_reg;
  reg [ADDR_WIDTH-1:0] addr0_reg;
  reg [DATA_WIDTH-1:0] din0_reg;
  reg [DATA_WIDTH-1:0] dout0;

  reg [DATA_WIDTH-1:0] mem [0:RAM_DEPTH-1];

  always @(posedge clk0) begin
    csb0_reg <= csb0;
    web0_reg <= web0;
    wmask0_reg <= wmask0;
    addr0_reg <= addr0;
    din0_reg <= din0;
    #(T_HOLD) dout0 = 32'bx;
    if (!csb0_reg && web0_reg && VERBOSE)
      $display($time," Reading %m addr0=%b dout0=%b", addr0_reg, mem[addr0_reg]);
    if (!csb0_reg && !web0_reg && VERBOSE)
      $display($time," Writing %m addr0=%b din0=%b wmask0=%b", addr0_reg, din0_reg, wmask0_reg);
  end

  reg csb1_reg;
  reg [ADDR_WIDTH-1:0] addr1_reg;
  reg [DATA_WIDTH-1:0] dout1;

  always @(posedge clk1) begin
    csb1_reg <= csb1;
    addr1_reg <= addr1;
    #(T_HOLD) dout1 = 32'bx;
    if (!csb1_reg && VERBOSE)
      $display($time," Reading %m addr1=%b dout1=%b", addr1_reg, mem[addr1_reg]);
  end

  // Port 0 write
  always @(negedge clk0) begin
    if (!csb0_reg && !web0_reg) begin
        if (wmask0_reg[0]) mem[addr0_reg][7:0] = din0_reg[7:0];
        if (wmask0_reg[1]) mem[addr0_reg][15:8] = din0_reg[15:8];
        if (wmask0_reg[2]) mem[addr0_reg][23:16] = din0_reg[23:16];
        if (wmask0_reg[3]) mem[addr0_reg][31:24] = din0_reg[31:24];
    end
  end

  // Port 0 read
  always @(negedge clk0) begin
    if (!csb0_reg && web0_reg)
       dout0 <= #(DELAY) mem[addr0_reg];
  end

  // Port 1 read
  always @(negedge clk1) begin
    if (!csb1_reg)
      dout1 <= #(DELAY) mem[addr1_reg];
  end

  function [DATA_WIDTH-1:0] read_mem(input logic [ADDR_WIDTH-1:0] addr);
      return mem[addr];
  endfunction

endmodule
`endif
