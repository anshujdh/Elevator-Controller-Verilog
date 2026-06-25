`timescale 1ns/1ps

module lift_tb;

    // Input signals
    reg clk;
    reg reset;
    reg [3:0] floor_req;
    reg emergency_stop;

    // Output signals
    wire move_up;
    wire move_down;
    wire motor_stop;
    wire [1:0] current_floor;

    // Instantiate the elevator controller
    lift_controller dut (
        .clk(clk),
        .reset(reset),
        .floor_req(floor_req),
        .emergency_stop(emergency_stop),
        .move_up(move_up),
        .move_down(move_down),
        .motor_stop(motor_stop),
        .current_floor(current_floor)
    );

    // Generate a 10 ns clock
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // Generate waveform dump
    initial begin
        $dumpfile("lift.vcd");
        $dumpvars(0, lift_tb);
    end

    // Apply stimulus
    initial begin

        // Initialize inputs
        reset = 1;
        floor_req = 4'b0000;
        emergency_stop = 0;

        // Release reset
        #20;
        reset = 0;

        // Request floor 2
        floor_req = 4'b0100;
        #20;
        floor_req = 4'b0000;

        #60;

        // Request floor 0
        floor_req = 4'b0001;
        #20;
        floor_req = 4'b0000;

        #60;

        // Request floor 3
        floor_req = 4'b1000;
        #20;
        floor_req = 4'b0000;

        #80;

        // Multiple floor requests
        floor_req = 4'b1010;
        #20;
        floor_req = 4'b0000;

        #80;

        // Assert emergency stop
        floor_req = 4'b0100;
        #20;

        emergency_stop = 1;
        #30;

        // Release emergency stop
        emergency_stop = 0;
        floor_req = 4'b0000;

        #50;

        // Request the current floor
        floor_req = 4'b0001;
        #20;
        floor_req = 4'b0000;

        #40;

        $finish;

    end

    // Display simulation results
    initial begin

     
        $display("Time\tFloor\tReq\tUP\tDOWN\tSTOP\tEMG");
       
        $monitor("%0t\t%0d\t%b\t%b\t%b\t%b\t%b",
                 $time,
                 current_floor,
                 floor_req,
                 move_up,
                 move_down,
                 motor_stop,
                 emergency_stop);

    end

endmodule