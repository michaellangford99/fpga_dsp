`timescale 1ns / 10ps

module tb_led();

  // Define local parameters used by the test bench
  localparam  CLK_PERIOD                = 10;
  localparam  FLEX_COUNTER_NUM_CNT_BITS = 4;
  localparam  ROLLOVER_FLAG_RESET_VALUE = 1;
  
    // Declare DUT portmap signals
  logic tb_clk;
  logic tb_n_rst;
  logic tb_rst;
  logic tb_clear;
  logic tb_count_enable;
  logic[(FLEX_COUNTER_NUM_CNT_BITS-1):0] tb_rollover_val;
  logic[(FLEX_COUNTER_NUM_CNT_BITS-1):0] tb_count_out;
  logic tb_rollover_flag;
  
  logic [15:0] tb_data;
  
  logic        tb_valid;
  
  // Declare test bench signals
  integer tb_test_num;
  string tb_test_case;
  integer tb_stream_test_num;
  string tb_stream_check_tag;
  
  assign tb_rst = !tb_n_rst;
  
  // Task for standard DUT reset procedure
  task reset_dut;
  begin
    // Activate the reset
    tb_n_rst = 1'b0;

    // Maintain the reset for more than one cycle
    @(posedge tb_clk);
    @(posedge tb_clk);

    // Wait until safely away from rising edge of the clock before releasing
    @(negedge tb_clk);
    tb_n_rst = 1'b1;

    // Leave out of reset for a couple cycles before allowing other stimulus
    // Wait for negative clock edges, 
    // since inputs to DUT should normally be applied away from rising clock edges
    @(negedge tb_clk);
    @(negedge tb_clk);
  end
  endtask
  
  initial
  begin
    reset_dut();

    @(posedge tb_clk);
    @(posedge tb_clk);
    @(posedge tb_clk);
    @(posedge tb_clk);

    tb_data = 1;
    tb_valid = 1;
    
    @(posedge tb_clk);

    tb_data = 0;

  end

  always
  begin
    // Start with clock low to avoid false rising edge events at t=0
    tb_clk = 1'b0;
    // Wait half of the clock period before toggling clock value (maintain 50% duty cycle)
    #(CLK_PERIOD/2.0);
    tb_clk = 1'b1;
    // Wait half of the clock period before toggling clock value via rerunning the block (maintain 50% duty cycle)
    #(CLK_PERIOD/2.0);
  end

  // DUT Port map
  //top DUT(.CLK100MHZ(tb_clk), .ck_rst(tb_rst));

  systolic_fir DUT(.clk(tb_clk),
                   .n_rst(tb_n_rst),
                   .in_data(tb_data),
                   .in_valid(tb_valid));

endmodule