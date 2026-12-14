
module dcf_accumulator_tb;

    logic clk;
    logic rst;
    logic start;

    logic fcf_valid;
    logic signed [31:0] free_cash_flow;
    logic signed [31:0] discount_factor;

    logic signed [31:0] present_value;
    logic [2:0] year;

    logic busy;
    logic done;
    logic invalid;

    dcf_accumulator dut (
        .clk(clk),
        .rst(rst),
        .start(start),
        .fcf_valid(fcf_valid),
        .free_cash_flow(free_cash_flow),
        .discount_factor(discount_factor),
        .present_value(present_value),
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
        fcf_valid = 1'b0;

        free_cash_flow = 32'sd0;
        discount_factor = 32'sd65536;

        @(posedge clk);
        #1;
        rst = 1'b0;

        // Start accumulation.
        @(negedge clk);
        start = 1'b1;

        @(negedge clk);
        start = 1'b0;

        // Feed five years of FCF.
        for (int i = 0; i < 5; i++) begin

            @(negedge clk);

            free_cash_flow = 32'sd6553600;
            discount_factor = 32'sd65536;
            fcf_valid = 1'b1;

            @(negedge clk);
            fcf_valid = 1'b0;

        end

        wait(done);
        #1;

        $display("--------------------------------");
        $display("DCF ACCUMULATOR RESULTS");
        $display("--------------------------------");

        $display("Years accumulated: %0d", year);
        $display("Present value raw: %0d", present_value);

        $display(
            "Present value decimal: %f",
            $itor(present_value) / 65536.0
        );

        $display("Busy: %0b", busy);
        $display("Invalid: %0b", invalid);

        if (year != 3'd5)
            $fatal(1, "FAIL: Incorrect year count");

        if (present_value != 32'sd32768000)
            $fatal(1, "FAIL: Incorrect present value");

        if (busy)
            $fatal(1, "FAIL: Busy should be low");

        if (invalid)
            $fatal(1, "FAIL: Unexpected arithmetic overflow");

        $display("--------------------------------");
        $display("ALL DCF ACCUMULATOR TESTS PASSED");
        $display("--------------------------------");

        $finish;

    end

    initial begin
        #2000;
        $fatal(1, "FAIL: Simulation timeout");
    end

endmodule
