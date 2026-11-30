module led_breathe #(
    parameter integer STEP_CYCLES = 390_625
) (
    input  wire sys_clk_p,
    input  wire sys_clk_n,
    input  wire rst_n,
    output wire pl_led
);

    wire sys_clk;
    reg [7:0]  pwm_counter = 8'd0;//声明一个名为 pwm_counter 的 8 位变量，并将初始值设为 0。[7:0] 表示这个信号包含 8 个二进制位，编号从第 7 位到第 0 位。
    reg [18:0] step_counter = 19'd0;
    reg [7:0]  brightness = 8'd0;
    reg        increasing = 1'b1;

    IBUFDS clk_buffer (
        .I  (sys_clk_p),
        .IB (sys_clk_n),
        .O  (sys_clk)
    );//.I、`.IB`、`.O` 是这个硬件单元规定的端口名；括号里的名字是你定义的信号名。

    always @(posedge sys_clk or negedge rst_n) begin
        if (!rst_n) begin
            pwm_counter  <= 8'd0;
            step_counter <= 19'd0;
            brightness   <= 8'd0;
            increasing   <= 1'b1;
        end else begin
            pwm_counter <= pwm_counter + 1'b1;

            if (step_counter == STEP_CYCLES - 1) begin
                step_counter <= 19'd0;

                if (increasing) begin
                    if (brightness == 8'd255) begin
                        increasing <= 1'b0;
                        brightness <= 8'd254;
                    end else begin
                        brightness <= brightness + 1'b1;
                    end
                end else begin
                    if (brightness == 8'd0) begin
                        increasing <= 1'b1;
                        brightness <= 8'd1;
                    end else begin
                        brightness <= brightness - 1'b1;
                    end
                end
            end else begin
                step_counter <= step_counter + 1'b1;
            end
        end
    end

    // D16 实测为低电平点亮
    assign pl_led = (pwm_counter < brightness) ? 1'b0 : 1'b1;

endmodule
