
module investor_agent (

    input vote2value_pkg::strategy_t strategy,

    input vote2value_pkg::q16_t sentiment,
    input vote2value_pkg::q16_t price_momentum,
    input vote2value_pkg::q16_t valuation_gap,

    output vote2value_pkg::action_t action

);

    import vote2value_pkg::*;

    localparam q16_t THRESHOLD = 32'sd6554;
    localparam q16_t STRONG_THRESHOLD = 32'sd32768;

    always_comb begin

        action = HOLD;

        case (strategy)

            // Strategy 1: Momentum
            MOMENTUM: begin

                if ((price_momentum > THRESHOLD) &&
                    (sentiment > Q16_ZERO))
                    action = BUY;

                else if ((price_momentum < -THRESHOLD) &&
                         (sentiment < Q16_ZERO))
                    action = SELL;

            end

            // Strategy 2: Contrarian
            CONTRARIAN: begin

                if (sentiment < -THRESHOLD)
                    action = BUY;

                else if (sentiment > THRESHOLD)
                    action = SELL;

            end

            // Strategy 3: Fear-driven
            FEAR_DRIVEN: begin

                if (sentiment > STRONG_THRESHOLD)
                    action = BUY;

                else if (sentiment < -STRONG_THRESHOLD)
                    action = SELL;

            end

            // Strategy 4: Fundamentals-aware
            FUNDAMENTALS_AWARE: begin

                if (valuation_gap > THRESHOLD)
                    action = BUY;

                else if (valuation_gap < -THRESHOLD)
                    action = SELL;

            end

            default: begin
                action = HOLD;
            end

        endcase

    end

endmodule
