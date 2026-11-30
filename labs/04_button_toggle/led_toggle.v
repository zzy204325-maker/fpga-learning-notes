module led_toggle #(
    parameter integer DEBOUNCE_CYCLES = 4_000_000
) (
    input  wire sys_clk_p,
    input  wire sys_clk_n,
    input  wire pl_key,
    output wire pl_led
);

    wire sys_clk;

    IBUFDS u_clk_buf (
        .I(sys_clk_p),
        .IB(sys_clk_n),
        .O(sys_clk)
    );

    // Synchronize the asynchronous button input to the FPGA clock.
    (* ASYNC_REG = "TRUE" *) reg key_meta = 1'b1;
    (* ASYNC_REG = "TRUE" *) reg key_sync = 1'b1;

    always @(posedge sys_clk) begin
        key_meta <= pl_key;
        key_sync <= key_meta;
    end

    localparam integer COUNT_WIDTH =
        (DEBOUNCE_CYCLES > 1) ? $clog2(DEBOUNCE_CYCLES) : 1;

    reg [COUNT_WIDTH-1:0] debounce_count = 0;
    reg key_stable = 1'b1;
    reg led_on = 1'b0;

    always @(posedge sys_clk) begin
        if (key_sync == key_stable) begin
            debounce_count <= 0;
        end else if (debounce_count == DEBOUNCE_CYCLES - 1) begin
            debounce_count <= 0;
            key_stable <= key_sync;

            // Toggle once when a stable press is detected.
            if (key_sync == 1'b0)
                led_on <= ~led_on;
        end else begin
            debounce_count <= debounce_count + 1'b1;
        end
    end

    // D16 is active-low on your board.
    assign pl_led = ~led_on;

endmodule
