# Interactive Freight Simulation

[Back to project](../README.md)

## Model integration

The linear regression trained in R (`modelo_linear`, script 07) is reproduced in DAX. Random Forest obtained better test metrics, but linear regression allows transparent, immediate calculation using disconnected What-if parameter tables.

| Term | Coefficient |
|---|---:|
| Intercept | 12.1261763061466 |
| Price (R$) | 0.0196329001894356 |
| Weight (g) | 0.00138185903568966 |
| Volume (cm³) | 0.000171121966774669 |

The coefficients were extracted from the R session using `print(coef(modelo_linear), digits = 15)`. Weight is entered in kg and multiplied by 1000 before prediction.

```dax
Estimated Freight =
VAR WeightKg = SELECTEDVALUE('Simulation Weight'[Simulation Weight])
VAR Volume = [Simulation Volume Value]
VAR Price = [Simulation Price Value]
RETURN
    IF(
        ISBLANK(WeightKg) || ISBLANK(Volume) || ISBLANK(Price),
        BLANK(),
        12.1261763061466 +
        0.0196329001894356 * Price +
        0.00138185903568966 * WeightKg * 1000 +
        0.000171121966774669 * Volume
    )
```

This documented version explicitly handles missing selections. It is not a new trained model.

## Comparable historical reference

The proposed comparison uses records within ±20% of each selected feature simultaneously. The tolerance is a design choice, not a statistically calibrated threshold. A zero input restricts that feature to zero; the cleaned data exclude zero weights. If no comparable observations exist, the historical average and difference should remain blank. Report the comparable record count alongside the average where possible.

## Sensitivity analysis

A disconnected `Sensitivity Range` table with 101 positions (0–100) generates alternative values for the chosen attribute. DAX evaluates the same regression equation while holding the other two inputs constant. Deneb plots the prediction line and highlights the current scenario. The shaded area is decorative, not a confidence interval. A bookmark restores the selected starting values.

## Integration validation

R reference outputs supplied during development:

| Weight (kg) | Volume (cm³) | Price (R$) | R prediction (R$) |
|---:|---:|---:|---:|
| 1 | 10000 | 100 | 17.18255 |
| 5 | 25000 | 500 | 33.12997 |
| 10 | 50000 | 1000 | 54.13377 |
| 0.5 | 5000 | 50 | 14.65436 |
| 20 | 100000 | 2000 | 96.14135 |

For the third scenario the Power BI volume input allowed 50,100 rather than 50,000; the adjusted prediction rounds to R$54.15 and the developer reported matching results. The full five-case Power BI output log was not supplied, so complete integration validation is not claimed.

```r
predict(modelo_linear, newdata = data.frame(
  price = 1000,
  product_weight_g = 10000,
  volume_cm3 = 50100
))
```

Compare the identical inputs in R and Power BI, allowing R$0.01 for display rounding. This verifies equation transfer, not predictive accuracy on new data. The reported linear regression test MAE is R$6.74, RMSE R$11.56 and R² 0.4595.

## Limitations

The simulator is not a live shipping quote. Parameter ranges were selected for interface usability and have not been verified against the complete training domain. Zero weight is outside the cleaned training population. Large or unusual combinations may extrapolate. Historical comparisons can be sparse; the model has no prediction intervals and omits logistics factors such as distance and carrier.
