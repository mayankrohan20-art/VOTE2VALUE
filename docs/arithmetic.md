# VOTE2VALUE — Fixed-Point Arithmetic

## 1. Overview

VOTE2VALUE uses signed Q16.16 fixed-point representation for financial values and arithmetic operations.

This provides deterministic fixed-point calculations without requiring floating-point hardware.

## 2. Q16.16 Representation

Each value occupies 32 bits:

| Field | Width |
|---|---:|
| Sign and integer portion | 16 bits |
| Fractional portion | 16 bits |
| Total | 32 bits |

The scale factor is 2^16 = 65,536.

Fixed-point value = Real value × 65,536

Real value = Fixed-point value / 65,536

## 3. Examples

| Decimal value | Q16.16 raw value |
|---:|---:|
| 0.5 | 32,768 |
| 1.0 | 65,536 |
| 2.0 | 131,072 |
| 10.0 | 655,360 |
| 100.0 | 6,553,600 |

## 4. Addition and Subtraction

Addition and subtraction operate directly on raw signed values.

The result retains the Q16.16 scale. The ALU includes saturation handling for values outside the signed 32-bit range.

## 5. Multiplication

Multiplying two Q16.16 values produces a result with 32 fractional bits.

The result must be scaled back:

Result = (A × B) / 65,536

The implementation uses a wider intermediate result before scaling and checking the output range.

## 6. Division

Division requires scaling the numerator before integer division:

Result = (A × 65,536) / B

The divider detects division by zero and output overflow.

## 7. Range and Precision

The approximate representable range is:

- Minimum: -32768.0
- Maximum: +32767.9999847412

The fractional resolution is approximately 0.0000152588.

## 8. Saturation

Where implemented, saturation clamps an out-of-range result to the nearest signed 32-bit boundary:

- Maximum raw value: 2,147,483,647
- Minimum raw value: -2,147,483,648

Saturation prevents wraparound but does not make an overflowed financial result mathematically valid.

## 9. Design Considerations

- Use wider intermediate signals for multiplication and division.
- Check division-by-zero conditions.
- Detect overflow before accepting results.
- Keep financial inputs in consistent Q16.16 units.
- Convert to decimal only for display and testbench reporting.

## 10. Limitations

Fixed-point arithmetic has finite precision. Repeated operations can accumulate quantization error.

The implementation is intended for educational hardware simulation and should not be used for production financial calculations without further numerical analysis and validation.
