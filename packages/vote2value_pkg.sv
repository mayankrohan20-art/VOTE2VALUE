package vote2value_pkg;

    // ==========================================
    // VOTE2VALUE: Common Hardware Definitions
    // ==========================================

    // Signed Q16.16 fixed-point data type
    typedef logic signed [31:0] q16_t;

    // Fixed-point constants

    localparam q16_t Q16_ZERO = 32'sd0;

    // Investor strategies
    typedef enum logic [1:0] {
        MOMENTUM,
        CONTRARIAN,
        FEAR_DRIVEN,
        FUNDAMENTALS_AWARE
    } strategy_t;

    // Investor decisions
    typedef enum logic [1:0] {
        HOLD,
        BUY,
        SELL
    } action_t;

        // Fixed-point arithmetic operations
    typedef enum logic [1:0] {
        Q16_ADD,
        Q16_SUB,
        Q16_MUL,
        Q16_RESERVED
    } q16_op_t;

    // Integer to Q16.16 conversion
    function automatic q16_t q16_from_int(
        input logic signed [15:0] value
    );
        q16_from_int = {value, 16'b0};
    endfunction

endpackage
