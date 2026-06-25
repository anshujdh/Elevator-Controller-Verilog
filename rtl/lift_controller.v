`timescale 1ns/1ps

module lift_controller(
    input clk,
    input reset,
    input [3:0] floor_req,
    input emergency_stop,

    output reg move_up,
    output reg move_down,
    output reg motor_stop,
    output reg [1:0] current_floor
);

    
    // State Encoding
    
    parameter IDLE      = 2'b00,
              MOVE_UP   = 2'b01,
              MOVE_DOWN = 2'b10,
              EMERGENCY = 2'b11;

    reg [1:0] current_state, next_state;
    reg [1:0] target_floor;

    
    // Decode Floor Request
    
    always @(*) begin
        target_floor = current_floor;

        case(floor_req)
            4'b0001: target_floor = 2'd0;
            4'b0010: target_floor = 2'd1;
            4'b0100: target_floor = 2'd2;
            4'b1000: target_floor = 2'd3;
            default: target_floor = current_floor;
        endcase
    end

   
    // State Register
    
    always @(posedge clk or posedge reset) begin
        if(reset)
            current_state <= IDLE;
        else
            current_state <= next_state;
    end

    
    // next state 
    
    always @(*) begin

        next_state = current_state;

        if(emergency_stop)
            next_state = EMERGENCY;

        else begin

            case(current_state)

                IDLE:
                begin
                    if(target_floor > current_floor)
                        next_state = MOVE_UP;

                    else if(target_floor < current_floor)
                        next_state = MOVE_DOWN;

                    else
                        next_state = IDLE;
                end

                MOVE_UP:
                begin
                    if(current_floor + 1 >= target_floor)
                        next_state = IDLE;
                    else
                        next_state = MOVE_UP;
                end

                MOVE_DOWN:
                begin
                    if(current_floor - 1 <= target_floor)
                        next_state = IDLE;
                    else
                        next_state = MOVE_DOWN;
                end

                EMERGENCY:
                begin
                    if(emergency_stop)
                        next_state = EMERGENCY;
                    else
                        next_state = IDLE;
                end

                default:
                    next_state = IDLE;

            endcase

        end

    end

    
    // Floor Counter
    
    always @(posedge clk or posedge reset) begin

        if(reset)
            current_floor <= 2'd0;

        else begin

            case(current_state)

                MOVE_UP:
                begin
                    if(current_floor < target_floor)
                        current_floor <= current_floor + 1;
                end

                MOVE_DOWN:
                begin
                    if(current_floor > target_floor)
                        current_floor <= current_floor - 1;
                end

                default:
                    current_floor <= current_floor;

            endcase

        end

    end

    
    // Output 
   
    always @(*) begin

        move_up = 0;
        move_down = 0;
        motor_stop = 1;

        case(current_state)

            MOVE_UP:
            begin
                move_up = 1;
                motor_stop = 0;
            end

            MOVE_DOWN:
            begin
                move_down = 1;
                motor_stop = 0;
            end

            EMERGENCY:
            begin
                move_up = 0;
                move_down = 0;
                motor_stop = 1;
            end

            default:
            begin
                move_up = 0;
                move_down = 0;
                motor_stop = 1;
            end

        endcase

    end

endmodule