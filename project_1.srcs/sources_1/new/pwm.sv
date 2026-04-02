`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 04/01/2026 09:28:29 PM
// Design Name: 
// Module Name: pwm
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

//samples_per_sec = 100e3
//cycles_per_sample = 1000
//cycles_per_second = 100e6

module pwm #(
    // parameter CYCLES_PER_SAMPLE=(
    parameter DATA_WIDTH=32)
    (
    input clk,
    input rst,
    input [DATA_WIDTH-1:0] data,
    output pwm_out
    );
    
    logic[DATA_WIDTH-1:0] counter;
    logic pwm_out_reg;

    assign pwm_out = pwm_out_reg;

    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            counter <= 0;
        end else begin
            counter <= counter + 1'b1;
            // naturally let roll over.
            // LATER: allow other than power of 2 cycles per sample
        end
    end
    
    // use another FF to reduce slack
    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            pwm_out_reg <= 0;
        end else begin
            pwm_out_reg <= (counter < data);
        end
    end
    
endmodule
