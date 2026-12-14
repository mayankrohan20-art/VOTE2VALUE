
module discount_factor_engine_tb;

    logic clk;
    logic rst;
    logic start;

    logic signed [31:0] discount_rate;
    logic signed [31:0] discount_factor;
    logic [2:0] year;

    logic busy;
    logic done;
    logic invalid;

    discount_factor_engine dut (
        .clk(clk),
        .rst(rst),
        .start(start),
        .discount_rate(discount_rate),
        .discount_factor(discount_factor),
        .year(year),
        .busy(busy),
        .done(done),
        .invalid(invalid)
    );

    initial clk = 1'b0;
    always #5 clk = ~clk;

    initial begin

        rst = 1'b1;
        start = 1'b0;

        // Approximately 10% discount rate.
        discount_rate = 32'sd6554;

        @(posedge clk);
        #1;
        rst = 1'b0;

        @(negedge clk);
        start = 1'b1;

        @(negedge clk);
        start = 1'b0;

        wait(done);
        #1;

        $display("--------------------------------");
        $display("DISCOUNT FACTOR ENGINE RESULTS");
        $display("--------------------------------");

        $display("Year: %0d", year);
        $display("Raw factor: %0d", discount_factor);

        $display(
            "Decimal factor: %f",
            $itor(discount_factor) / 65536.0
        );

        $display("Busy: %0b", busy);
        $display("Invalid: %0b", invalid);

        if (busy)
            $fatal(1, "FAIL: Busy should be low");

        if (invalid)
            $fatal(1, "FAIL: Unexpected invalid flag");

        if (year != 3'd5)
            $fatal(1, "FAIL: Incorrect year count");

        if (
            discount_factor < 32'sd40600 ||
            discount_factor > 32'sd40800
        )
            $fatal(1, "FAIL: Fifth-year discount factor");

        $display("--------------------------------");
        $display("ALL DISCOUNT FACTOR TESTS PASSED");
        $display("--------------------------------");

        $finish;

    end

    initial begin
        #1000;
        $fatal(1, "FAIL: Simulation timeout");
    end

endmodule
