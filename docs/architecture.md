# VOTE2VALUE — Architecture

## 1. System Overview

VOTE2VALUE combines a behavioral market simulation with a fundamental valuation engine.

Its three major functional blocks are:
1. Market subsystem
2. DCF valuation engine
3. Valuation analyzer

## 2. Top-Level Architecture

    VOTE2VALUE TOP
          |
    +-----+----------------+
    |                      |
    MARKET SUBSYSTEM       DCF ENGINE
    |                      |
    Investor Agents        Projected FCFs
    |                      Discount Rate
    Market Engine          |
    |                      Intrinsic Value
    Net Demand              |
    |                      |
    Price Engine            |
    |                      |
    Market Price            |
    +----------+-----------+
               |
       VALUATION ANALYZER
               |
       Premium / Discount
               |
       Undervalued / Fair / Overvalued

## 3. Market Subsystem

### 3.1 Investor Agent

Each investor agent receives:
- Market sentiment
- Price momentum
- Valuation gap
- Assigned strategy

It produces one action: BUY, SELL, or HOLD.

Four strategies are implemented:

| Strategy | Simplified behavior |
|---|---|
| Momentum | Responds to sentiment and momentum direction. |
| Contrarian | Takes positions against sentiment. |
| Fear-driven | Reacts to strong sentiment. |
| Fundamentals-aware | Responds to valuation gap. |

### 3.2 Market Engine

The market engine instantiates multiple investor agents in parallel.

It aggregates their actions into buy count, sell count, hold count, and net demand.

Net Demand = Buy Count - Sell Count.

Positive demand represents buying pressure. Negative demand represents selling pressure.

### 3.3 Price Engine

The price engine updates on the rising clock edge when enabled.

New Price = Previous Price + (Net Demand × Price Step).

The initial market price is 100.0. The configured price step is approximately 0.01.

When net demand is zero, the price remains unchanged.

## 4. DCF Valuation Engine

The DCF engine estimates intrinsic value using five forecast free cash flows.

Present value of forecast cash flows:

PV = Sum of FCF(t) / (1 + r)^t, for t = 1 to 5.

Terminal value uses the Gordon Growth Model:

TV = FCF(5) × (1 + g) / (r - g).

Intrinsic Value = Forecast Cash Flow PV + Discounted Terminal Value.

Where:
- FCF(t) is free cash flow in year t.
- r is the discount rate.
- g is the perpetual growth rate.

The engine uses a finite-state machine to sequence valuation operations.

Invalid financial assumptions and arithmetic overflow are rejected.

## 5. Valuation Analyzer

The analyzer compares market price with intrinsic value.

Premium or discount:

((Market Price - Intrinsic Value) / Intrinsic Value) × 100.

The current classification uses an approximately ±10% threshold:

- Undervalued: below -10%.
- Fairly valued: between -10% and +10%.
- Overvalued: above +10%.

The analyzer rejects zero or negative intrinsic value and negative market price.

## 6. Data Representation

The system uses signed Q16.16 fixed-point values for financial quantities.

See arithmetic.md for representation and arithmetic details.

## 7. Clocking and Reset

The price engine and DCF engine use sequential logic.

The price engine has a synchronous active-high reset.

The DCF engine uses a finite-state machine to control its calculation sequence.

## 8. Integrated Data Flow

1. Market inputs reach the investor agents.
2. Agents independently generate actions.
3. The market engine aggregates those actions.
4. Net demand drives the price engine.
5. The DCF engine independently calculates intrinsic value.
6. The analyzer compares market price and intrinsic value.
7. The top-level module exposes the resulting signals.

## 9. Verification Scope

The top-level integration test exercises:
- Bullish market behavior.
- Bearish market behavior.
- Neutral market behavior.
- DCF valuation.
- Valuation classification.

Successful simulation confirms tested behavior, not formal correctness for every possible input or operating condition.
