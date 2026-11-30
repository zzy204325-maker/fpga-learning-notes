`timescale 1ns / 1ps

module tb_led_toggle;
    reg  sys_clk_p = 1'b0;
    wire sys_clk_n = ~sys_clk_p;
    reg  pl_key = 1'b1;
    wire pl_led;

    // 200 MHz differential clock: one period is 5 ns.
    always #2.5 sys_clk_p = ~sys_clk_p;

    led_toggle #(
        .DEBOUNCE_CYCLES(4)
    ) dut (
        .sys_clk_p(sys_clk_p),
        .sys_clk_n(sys_clk_n),
        .pl_key(pl_key),
        .pl_led(pl_led)
    );

    task check_led;
        input expected;
        begin
            if (pl_led !== expected) begin
                $display("FAIL at %0t: pl_led=%b, expected=%b",
                         $time, pl_led, expected);
                $stop;
            end
        end
    endtask

    initial begin
        #20;
        check_led(1'b1);  // Initially off.

        // Brief bouncing: no stable press yet.
        pl_key = 1'b0; #5;
        pl_key = 1'b1; #5;
        pl_key = 1'b0; #5;
        pl_key = 1'b1; #30;
        check_led(1'b1);

        // First stable press: LED turns on.
        pl_key = 1'b0; #60;
        check_led(1'b0);

        // Release: LED stays on.
        pl_key = 1'b1; #60;
        check_led(1'b0);

        // Second stable press: LED turns off.
        pl_key = 1'b0; #60;
        check_led(1'b1);

        $display("PASS: one toggle per stable press");
        $finish;
    end
endmodule
