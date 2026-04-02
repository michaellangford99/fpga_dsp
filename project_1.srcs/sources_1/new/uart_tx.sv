`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 04/01/2026 10:36:05 PM
// Design Name: 
// Module Name: uart_tx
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

// baud = 115200
// clk  = 100e6
// cycles_per_bit = 100e6/115200 = 868

// yeahh we might want a counter to reduce the clock rate here...

module uart_tx #(
    parameter CYCLES_PER_BIT = 868
    )
    (
    input clk,
    input rst,
    input [7:0] data,
    input data_valid,
    output data_ready,
    output logic txd
    );
    
    typedef enum logic [1:0] {
        IDLE   = 2'b00,
        START  = 2'b01,
        DATA   = 2'b10,
        //PARITY = 2'b11, implement later I guess
        STOP   = 2'b11
    } tx_state_t;
    
    tx_state_t tx_state;    // state machine
    tx_state_t next_tx_state;
    logic[3:0] bit_counter; // 8 bits
    logic[$clog2(CYCLES_PER_BIT)-1:0] bit_timer;

    logic[7:0] data_reg;

    assign data_ready = (tx_state == IDLE);
    
    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            tx_state <= IDLE;
        end else begin
            tx_state <= next_tx_state;
        end
    end

    always_comb begin : next_state_logic
        case (tx_state)
            IDLE:
                if (data_valid == 1'b1) begin
                    next_tx_state = START;
                end else begin
                    next_tx_state = IDLE;
                end
            START:
                if (bit_timer == CYCLES_PER_BIT-1) begin
                    next_tx_state = DATA;
                end else begin
                    next_tx_state = START;
                end
            DATA:
                if (bit_timer == CYCLES_PER_BIT-1 && bit_counter == 4'b0111) begin
                    next_tx_state = STOP;
                end else begin
                    next_tx_state = DATA;
                end
            STOP:
                if (bit_timer == CYCLES_PER_BIT-1) begin
                    next_tx_state = IDLE;
                end else begin
                    next_tx_state = STOP;
                end
            default : next_tx_state = IDLE;
        endcase
    end

    // need:
    // counter for bit_timer - always counts when in START/DATA/STOP
    // bit counter: increments every time AFTER bit_timer == max value
    // clock in data to data_reg on data_ready (IDLE) and data_valid
    // shift out data_reg or start/stop to txd on bit_timer == 0

    // counter for bit_timer - always counts when in START/DATA/STOP
    always_ff @(posedge clk, posedge rst) begin
        if (rst) begin
            bit_timer <= 'b0;
        end else begin
            case (tx_state)
                IDLE: bit_timer <= 'b0;
                START, DATA, STOP:
                    begin
                        bit_timer <= bit_timer + 1;
                        if (bit_timer == CYCLES_PER_BIT-1) begin 
                            bit_timer <= 'b0;
                        end
                    end
                default: bit_timer <= 'b0;
            endcase
        end
    end

    //counter for bit counter: increments every time AFTER bit_timer == max value
    always_ff @(posedge clk, posedge rst) begin
        if (rst) begin
            bit_counter <= 'b0;
        end else begin
            case (tx_state)
                IDLE, 
                START,
                STOP: bit_counter <= 'b0;
                DATA:
                    // if timer hits cycle count, start next bit
                    if (bit_timer == CYCLES_PER_BIT-1) begin
                        bit_counter <= bit_counter + 1;
                        if (bit_counter == 4'b0111) bit_counter <= 'b0;
                    end else begin
                        bit_counter <= bit_counter;
                    end
                default: bit_counter <= 'b0;
            endcase
        end
    end

    // shift out data_reg or start/stop to txd on bit_timer == 0
    always_comb begin
        if (rst) begin
            txd = 'b0;
        end else begin
            case (tx_state)
                IDLE:    txd = 1'b1;
                START:   txd = 1'b0;
                DATA:    txd = data_reg[0];
                STOP:    txd = 1'b1;
                default: txd = 1'b10;
            endcase
        end
    end

    // clock in data to data_reg on data_ready (IDLE) and data_valid
    // shift out data_reg or start/stop to txd on bit_timer == 0
    always_ff @(posedge clk, posedge rst) begin
        if (rst) begin
            data_reg <= 'b0;
        end else begin

            // default just keep value
            data_reg <= data_reg;

            if (data_ready && data_valid) begin
                data_reg <= data;
            end else begin
                if (tx_state == DATA && bit_timer == CYCLES_PER_BIT-1) begin
                    data_reg <= {'b0, data_reg[7:1]};
                end
            end
        end
    end
    
endmodule
