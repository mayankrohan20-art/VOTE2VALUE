
module vote2value_top #(
    parameter int NUM_AGENTS = 16
) (
    input  logic clk,
    input  logic rst,

    // Market inputs
    input  logic enable,
    input  vote2value_pkg::q16_t sentiment,
    input  vote2value_pkg::q16_t price_momentum,
    input  vote2value_pkg::q16_t valuation_gap,
    input  vote2value_pkg::strategy_t strategies [NUM_AGENTS],

    // DCF inputs
    input  logic start_dcf,
    input  logic signed [31:0] fcf_1,
    input  logic signed [31:0] fcf_2,
    input  logic signed [31:0] fcf_3,
    input  logic signed [31:0] fcf_4,
    input  logic signed [31:0] fcf_5,
    input  logic signed [31:0] discount_rate,
    input  logic signed [31:0] growth_rate,

    // Market outputs
    output logic [7:0] buy_count,
    output logic [7:0] sell_count,
    output logic [7:0] hold_count,
    output logic signed [8:0] net_demand,
    output logic signed [31:0] market_price,

    // DCF outputs
    output logic signed [31:0] intrinsic_value,
    output logic dcf_busy,
    output logic dcf_done,
    output logic dcf_invalid,

    // Final valuation outputs
    output logic signed [31:0] premium_discount_pct,
    output logic [1:0] valuation_status,
    output logic valuation_invalid,
    output logic valuation_overflow
);

    // Market subsystem
    market_subsystem #(
        .NUM_AGENTS(NUM_AGENTS)
    ) market_unit (
        .clk(clk),
        .rst(rst),
        .enable(enable),
        .sentiment(sentiment),
        .price_momentum(price_momentum),
        .valuation_gap(valuation_gap),
        .strategies(strategies),
        .buy_count(buy_count),
        .sell_count(sell_count),
        .hold_count(hold_count),
        .net_demand(net_demand),
        .market_price(market_price)
    );

    // DCF valuation engine
    dcf_engine dcf_unit (
        .clk(clk),
        .rst(rst),
        .start(start_dcf),
        .fcf_1(fcf_1),
        .fcf_2(fcf_2),
        .fcf_3(fcf_3),
        .fcf_4(fcf_4),
        .fcf_5(fcf_5),
        .discount_rate(discount_rate),
        .growth_rate(growth_rate),
        .intrinsic_value(intrinsic_value),
        .busy(dcf_busy),
        .done(dcf_done),
        .invalid(dcf_invalid)
    );

    // Market versus intrinsic value analyzer
    valuation_analyzer analyzer_unit (
        .market_price(market_price),
        .intrinsic_value(intrinsic_value),
        .premium_discount_pct(premium_discount_pct),
        .valuation_status(valuation_status),
        .invalid(valuation_invalid),
        .overflow(valuation_overflow)
    );

endmodule
