`timescale 1ns / 1ps

module tb_led_breathe;
    reg  sys_clk_p = 1'b0;
    wire sys_clk_n = ~sys_clk_p;
    reg  rst_n = 1'b0;
    wire pl_led;

    // 5 ns 一个时钟周期，即 200 MHz
    always #2.5 sys_clk_p = ~sys_clk_p;

    led_breathe #(
        .STEP_CYCLES(10)
    ) dut (
        .sys_clk_p(sys_clk_p),
        .sys_clk_n(sys_clk_n),
        .rst_n(rst_n),
        .pl_led(pl_led)
    );

    initial begin
        #12 rst_n = 1'b1;
        #26000;
        $finish;
    end
endmodule
