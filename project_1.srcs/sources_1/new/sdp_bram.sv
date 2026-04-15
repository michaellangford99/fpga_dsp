// Simple Dual-Port Block RAM with One Clock
// File: sdp_bram.sv

module sdp_bram #(parameter SIZE=1024,
                  parameter WIDTH=16 ) 
                 (
                  input  logic                     clk,
                  input  logic                     ena,
                  input  logic                     enb,
                  input  logic                     wea,
                  input  logic [$clog2(SIZE)-1:0]  addra,
                  input  logic [$clog2(SIZE)-1:0]  addrb,
                  input  logic [WIDTH-1:0]         dia,
                  output logic [WIDTH-1:0]         dob
                );

    (* ram_style = "block" *) logic [WIDTH-1:0] ram [SIZE-1:0];

    always @(posedge clk) begin
        if (ena) begin
            if (wea) begin
                ram[addra] <= dia;
            end
        end
    end

    always @(posedge clk) begin
        if (enb) begin
            dob <= ram[addrb];
        end
    end

endmodule
