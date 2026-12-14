
module q16_alu_tb;

    import vote2value_pkg::*;

    q16_t a;
    q16_t b;

    q16_op_t operation;

    logic signed [31:0] result;
    logic overflow;

    q16_alu dut (
        .a(a),
        .b(b),
        .operation(operation),
        .result(result),
        .overflow(overflow)
    );

    initial begin

        // Test 1: Addition: 2 + 3 = 5
        a = 32'sd131072;
        b = 32'sd196608;
        operation = Q16_ADD;
        #1;

        if (result !== 32'sd327680 || overflow)
            $fatal(1, "FAIL: Addition");

        $display("PASS: Addition");

        // Test 2: Subtraction: 5 - 2 = 3
        a = 32'sd327680;
        b = 32'sd131072;
        operation = Q16_SUB;
        #1;

        if (result !== 32'sd196608 || overflow)
            $fatal(1, "FAIL: Subtraction");

        $display("PASS: Subtraction");

        // Test 3: Multiplication: 1.5 x 2 = 3
        a = 32'sd98304;
        b = 32'sd131072;
        operation = Q16_MUL;
        #1;

        if (result !== 32'sd196608 || overflow)
            $fatal(1, "FAIL: Multiplication");

        $display("PASS: Multiplication");

        // Test 4: Negative multiplication: -2 x 3 = -6
        a = -32'sd131072;
        b = 32'sd196608;
        operation = Q16_MUL;
        #1;

        if (result !== -32'sd393216 || overflow)
            $fatal(1, "FAIL: Negative multiplication");

        $display("PASS: Negative multiplication");

        // Test 5: Positive saturation
        a = 32'sh7FFFFFFF;
        b = 32'sd1;
        operation = Q16_ADD;
        #1;

        if (result !== 32'sh7FFFFFFF || !overflow)
            $fatal(1, "FAIL: Positive saturation");

        $display("PASS: Positive saturation");

        // Test 6: Negative saturation
        a = 32'sh80000000;
        b = 32'sd1;
        operation = Q16_SUB;
        #1;

        if (result !== 32'sh80000000 || !overflow)
            $fatal(1, "FAIL: Negative saturation");

        $display("PASS: Negative saturation");

        if (Q16_ONE !== 32'sd65536)
    $fatal(1, "FAIL: Q16_ONE constant");

if (Q16_ZERO !== 32'sd0)
    $fatal(1, "FAIL: Q16_ZERO constant");

$display("PASS: Fixed-point constants");

        // Test 7: Reserved operation
        a = 32'sd65536;
        b = 32'sd65536;
        operation = Q16_RESERVED;
        #1;

        if (result !== 32'sd0 || overflow)
            $fatal(1, "FAIL: Reserved operation");

        $display("PASS: Reserved operation");

        $display("------------------------------");
        $display("ALL ALU TESTS PASSED");
        $display("------------------------------");

        $finish;

    end

endmodule
