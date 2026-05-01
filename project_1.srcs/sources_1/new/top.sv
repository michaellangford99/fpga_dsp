`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 03/28/2026 11:08:01 AM
// Design Name: 
// Module Name: top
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


module top(
    input CLK100MHZ,
    input ck_rst,
    output led0_b,
    output uart_rxd_out
    );
    
    logic led;
    logic rst;
    logic clk;
    
    assign clk = CLK100MHZ;
    assign rst = ck_rst;
    
    assign led0_b = led;

    // 24-bit counter: 2^24 cycles ~ 0.69 seconds at 24MHz
    logic [24:0] counter;

    wire[4:0] n_fft;

    localparam FFT_POINTS = 1024;
    //`define CP_LEN_WIDTH 10
    localparam SCALE_SCH_WIDTH = int'(2*$ceil($clog2(FFT_POINTS)/2));

    typedef struct packed {
        // logic [4:0] N_FFT;
        // logic [CP_LEN_WIDTH-1:0] CP_LEN;
        logic [4:0] packing;
        logic [SCALE_SCH_WIDTH-1:0] SCALE_SCH;
        logic FWD_INV;
    } fft_config_t;

    typedef struct packed {
        logic [15:0] re;
        logic [15:0] im;
    } fft_data_t;
    
    fft_config_t fft_config;
    assign fft_config.FWD_INV = 0;
    assign fft_config.SCALE_SCH = {2'd2, 2'd2, 2'd2, 2'd2, 2'd2};

    wire [15:0] s_axis_config_tdata;
    wire        s_axis_config_tvalid;

    assign s_axis_config_tdata = fft_config;
    assign s_axis_config_tvalid = 1'b1;

    //----------------

    fft_data_t input_signal;
    
    fft_data_t output_signal;
    
    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            input_signal <= {16'b0, 16'b0};
        end else begin
            input_signal.re <= input_signal.re + 1'b1;
            if (input_signal.re > 16'd256) input_signal.re <= 16'b0;
        end
    end

    wire [31:0] s_axis_data_tdata;
    wire        s_axis_data_tvalid;
    logic        s_axis_data_tlast;
    
    assign s_axis_data_tdata = {'0, input_signal.re[7], 6'b0};
    assign s_axis_data_tvalid = 1'b1;

    logic [10:0] sample_idx;

    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            sample_idx <= 0;
            s_axis_data_tlast <= 1'b0;
        end else begin
            sample_idx <= sample_idx + 1'b1;
            s_axis_data_tlast <= 1'b0;
            if (sample_idx == 16'd2024) begin
                sample_idx <= 16'b0; 
                s_axis_data_tlast <= 1'b1;
            end
        end
    end

    //----------------

    wire m_axis_data_tready;
    assign m_axis_data_tready = 1'b1;
    
    xfft_0 your_instance_name (
      .aclk(clk),                                                // input wire aclk
      .s_axis_config_tdata(s_axis_config_tdata),                  // input wire [15 : 0] s_axis_config_tdata
      .s_axis_config_tvalid(s_axis_config_tvalid),                // input wire s_axis_config_tvalid
      //.s_axis_config_tready(s_axis_config_tready),                // output wire s_axis_config_tready

      .s_axis_data_tdata(s_axis_data_tdata),                      // input wire [31 : 0] s_axis_data_tdata
      .s_axis_data_tvalid(s_axis_data_tvalid),                    // input wire s_axis_data_tvalid
      //.s_axis_data_tready(s_axis_data_tready),                    // output wire s_axis_data_tready
      .s_axis_data_tlast(s_axis_data_tlast),                      // input wire s_axis_data_tlast

      .m_axis_data_tdata(output_signal),                      // output wire [31 : 0] m_axis_data_tdata
      //.m_axis_data_tvalid(m_axis_data_tvalid),                    // output wire m_axis_data_tvalid
      .m_axis_data_tready(m_axis_data_tready)//,                    // input wire m_axis_data_tready
      //.m_axis_data_tlast(m_axis_data_tlast),                      // output wire m_axis_data_tlast
    );
    
    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            counter <= 24'b0;
            //led <= 1'b0;
        end else begin
            counter <= counter + 1'b1;
            // Toggle LED using the most significant bit
            //led <= counter[24];
        end
    end

    pwm #( .DATA_WIDTH(10) ) pwm_output (
        .clk(clk),
        .rst(rst),
        .data(counter[24:15]),
        .pwm_out(led)
    );
    
    uart_tx tx (
        .clk(clk),
        .rst(rst),
        //.data(counter[20:(20-7)]),
        .data(output_signal.re[7:0]),
        .data_valid(1'b1),
        .txd(uart_rxd_out)
    );

    systolic_fir #( .DATA_WIDTH(32) ) fir (
        .clk(clk),
        .n_rst(!rst),
        .in_data(32'($signed({1'b0, s_axis_data_tlast}))),
        .in_valid(1'b1)
    );

endmodule