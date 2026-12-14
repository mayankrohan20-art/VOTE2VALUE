
module dcf_engine_tb;

    logic clk;
    logic rst;
    logic start;

    logic signed [31:0] fcf_1;
    logic signed [31:0] fcf_2;
    logic signed [31:0] fcf_3;
    logic signed [31:0] fcf_4;
    logic signed [31:0] fcf_5;

    logic signed [31:0] discount_rate;
    logic signed [31:0] growth_rate;

    logic signed [31:0] intrinsic_value;
    logic busy;
    logic done;
    logic invalid;

    dcf_engine dut (
        .clk(clk),
        .rst(rst),
        .start(start),

        .fcf_1(fcf_1),
        .fcf_2(fcf_2),
        .fcf_3(fcf_3),
        .fcf_4(fcf_4),
        .fcf_5(fcf_5),

        .discount_rate(discount_rate),
        .growth_rate(growth_rate),

        .intrinsic_value(intrinsic_value),
        .busy(busy),
        .done(done),
        .invalid(invalid)
    );

    always #5 clk = ~clk;

    // Reset the engine between test cases.
    task automatic reset_engine;
        begin
            @(negedge clk);
            rst = 1'b1;
            start = 1'b0;

            repeat (2) @(negedge clk);

            rst = 1'b0;
        end
    endtask

    // Start one valuation transaction.
    task automatic launch_engine;
        begin
            @(negedge clk);
            start = 1'b1;

            @(negedge clk);
            start = 1'b0;
        end
    endtask

    // Wait for completion or rejection.
    task automatic wait_for_result;
        begin
            wait (done || invalid);
        end
    endtask

    // Common valid inputs.
    task automatic set_valid_inputs;
        begin
            fcf_1 = 32'sd6553600;
            fcf_2 = 32'sd6553600;
            fcf_3 = 32'sd6553600;
            fcf_4 = 32'sd6553600;
            fcf_5 = 32'sd6553600;

            discount_rate = 32'sd6554;
            growth_rate = 32'sd1966;
        end
    endtask

    initial begin

        clk = 1'b0;
        rst = 1'b1;
        start = 1'b0;

        set_valid_inputs();

        repeat (2) @(negedge clk);
        rst = 1'b0;

        // ==========================================
        // TEST 1: VALID DCF VALUATION
        // ==========================================

        $display("\nTEST 1: Valid DCF valuation");

        launch_engine();
        wait_for_result();

        if (invalid)
            $fatal(1, "TEST 1 FAILED: Valid inputs rejected");

        if (busy)
            $fatal(1, "TEST 1 FAILED: Busy not cleared");

        if (intrinsic_value < 32'sd84600000 ||
            intrinsic_value > 32'sd84800000)
            $fatal(1, "TEST 1 FAILED: Incorrect intrinsic value");

        $display("Raw intrinsic value: %0d", intrinsic_value);
        $display("Intrinsic value: %f",
                 $itor(intrinsic_value) / 65536.0);
        $display("PASS: Valid DCF valuation");

        // ==========================================
        // TEST 2: ZERO DISCOUNT RATE
        // ==========================================

        $display("\nTEST 2: Zero discount rate");

        reset_engine();
        set_valid_inputs();

        discount_rate = 32'sd0;
        growth_rate = 32'sd0;

        launch_engine();
        wait_for_result();

        if (!invalid)
            $fatal(1, "TEST 2 FAILED: Zero discount rate accepted");

        if (busy)
            $fatal(1, "TEST 2 FAILED: Busy not cleared");

        $display("PASS: Zero discount rate rejected");

        // ==========================================
        // TEST 3: GROWTH RATE >= DISCOUNT RATE
        // ==========================================

        $display("\nTEST 3: Invalid rate relationship");

        reset_engine();
        set_valid_inputs();

        discount_rate = 32'sd1311;
        growth_rate = 32'sd1966;

        launch_engine();
        wait_for_result();

        if (!invalid)
            $fatal(1, "TEST 3 FAILED: Invalid rate relationship accepted");

        $display("PASS: Growth rate greater than discount rate rejected");

        // ==========================================
        // TEST 4: NEGATIVE FREE CASH FLOW
        // ==========================================

        $display("\nTEST 4: Negative free cash flow");

        reset_engine();
        set_valid_inputs();

        fcf_3 = -32'sd6553600;

        launch_engine();
        wait_for_result();

        if (!invalid)
            $fatal(1, "TEST 4 FAILED: Negative FCF accepted");

        $display("PASS: Negative FCF rejected");

        // ==========================================
        // TEST 5: ARITHMETIC OVERFLOW
        // ==========================================

        $display("\nTEST 5: Arithmetic overflow");

        reset_engine();
        set_valid_inputs();

        // Large positive raw Q16.16 cash flows.
        fcf_1 = 32'sd1000000000;
        fcf_2 = 32'sd1000000000;
        fcf_3 = 32'sd1000000000;
        fcf_4 = 32'sd1000000000;
        fcf_5 = 32'sd1000000000;

        launch_engine();
        wait_for_result();

        if (!invalid)
            $fatal(1, "TEST 5 FAILED: Arithmetic overflow not rejected");

        if (intrinsic_value != 32'sd0)
            $fatal(1, "TEST 5 FAILED: Invalid result was not cleared");

        $display("PASS: Arithmetic overflow rejected");

        // ==========================================
        // TEST 6: RESET DURING OPERATION
        // ==========================================

        $display("\nTEST 6: Reset during operation");

        reset_engine();
        set_valid_inputs();

        launch_engine();

        if (!busy)
            $fatal(1, "TEST 6 FAILED: Engine did not enter busy state");

        @(negedge clk);
        rst = 1'b1;

        @(negedge clk);
        rst = 1'b0;

        if (busy)
            $fatal(1, "TEST 6 FAILED: Busy not cleared by reset");

        if (done)
            $fatal(1, "TEST 6 FAILED: Done should be cleared by reset");

        if (invalid)
            $fatal(1, "TEST 6 FAILED: Invalid should be cleared by reset");

        if (intrinsic_value != 32'sd0)
            $fatal(1, "TEST 6 FAILED: Intrinsic value not reset");

        $display("PASS: Reset during operation");

        // ==========================================
        // FINAL RESULT
        // ==========================================

        $display("\n--------------------------------");
        $display("ALL DCF ROBUSTNESS TESTS PASSED");
        $display("--------------------------------");

        $finish;
    end

    initial begin
        #2000;
        $fatal(1, "DCF engine testbench timeout");
    end

endmodule
