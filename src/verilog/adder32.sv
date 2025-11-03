/*
* Module describing a 32-bit ripple carry adder, with no carry output or input
*/

import calculator_pkg::*;

module adder32 (
    input logic [DATA_W - 1 : 0] a_i,
    input logic [DATA_W - 1 : 0] b_i,
    output logic [DATA_W - 1 : 0] sum_o
);


    //Loop Variable
    genvar i;

    //Create Carry Array and set carry[0] to 0
    logic [DATA_W:0] carry;
    assign carry[0] = 1'b0;

    //TODO: use a generate block to chain together 32 full adders. 
    // Imagine you are connecting 32 single-bit adder modules together. 
    generate

        //Create For Loop
        for (i = 0; i < DATA_W; i = i + 1) begin

            full_adder fa (

                //Set Inputs and Outputs
                .a(a_i[i]),
                .b(b_i[i]),
                .cin(carry[i]),
                .s(sum_o[i]),
                .cout(carry[i+1])
            );

        end
        
    endgenerate

endmodule