`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 04/14/2026 09:28:20 PM
// Design Name: 
// Module Name: systolic_fir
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


module systolic_fir #(
    parameter DATA_WIDTH=32,
    parameter N_TAPS=10)
    (
    input clk,
    input n_rst,
    input [15:0] in_data,
    output in_ready,//TODO: use
    input in_valid,
    output [15:0] out_data,
    output out_valid,
    input out_ready
    );

// TODO: handle complex multiplication
// TODO: handle bit growth

logic signed [DATA_WIDTH-1:0] accumulator_out [N_TAPS-1:0];
logic signed [DATA_WIDTH-1:0] multiply_out [N_TAPS-1:0];

logic signed [DATA_WIDTH-1:0] data_reg [N_TAPS-1:0];
logic signed [DATA_WIDTH-1:0] data_reg_z1 [N_TAPS-1:0];

logic signed [DATA_WIDTH-1:0] h_taps [N_TAPS-1:0];

initial begin
    foreach (h_taps[i]) begin
      // Assigns values like 1, 2, 3, 4...
      h_taps[i] = 1; 
    end
end

assign out_data = accumulator_out[N_TAPS-1];

always_ff @(posedge clk or negedge n_rst) begin
        if (!n_rst) begin
            // zero out values
            accumulator_out <= '{default: 0};
            multiply_out <= '{default: 0};
            data_reg <= '{default: 0};
            data_reg_z1 <= '{default: 0};
        end else begin

            if (in_valid) begin

                accumulator_out[0] <= multiply_out[0];
                for (int i = 1; i < N_TAPS; i++) begin
                    accumulator_out[i] <= multiply_out[i] + accumulator_out[i-1];
                end

                for (int i = 0; i < N_TAPS; i++) begin
                    multiply_out[i] <= h_taps[i] * data_reg_z1[i];
                end

                // delay value gets last,
                // and reg values gets delay vals but shifted in.
                data_reg_z1 <= data_reg;
                data_reg <= {data_reg[N_TAPS-2:0], in_data};

                for (int i = 0; i < N_TAPS; i++) begin
                    multiply_out[i] <= h_taps[i] * data_reg_z1[i];
                end

            end
        end
    end

endmodule
