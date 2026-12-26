This section deals with the illustrative SHAPley value example presented in the explanation section 4.4 and Figure 2. This section also provides code for the example as well as code for the illustrative figure as well.

## Requirements

Install the R packages used by the scripts:

```r
install.packages(c("mvtnorm", "ggplot2", "patchwork"))
```

The scripts were checked with R 4.4.1 and these direct dependency versions:
`mvtnorm` 1.1-3, `ggplot2` 3.4.0, and `patchwork` 1.1.2. 

## Details

Specifically we aim to describe a logistic regression of the form,

$$
\begin{align}
logit( Pr(Y=1|X) ) &= \beta_0 + \beta_1 X_1 + \beta_2 X_2 + \beta_3 X_3
\end{align}
$$

We fit three of these models. One where the DGP has correlation $\rho \in \{0,0.25,0.50\}$.

We calculate the marginal SHAP by sampling from the distributions $P(X_j \mid Y=0)$ and conditional SHAP by sampling from the distributions $P(X_j \mid X_{-j}=x_{-j},Y=0)$ in order to show where there is agreement and disagreement. This illustrative example goes to demonstrate the importance of accounting for covariate dependence when performing local variable importance methods.

Under this DGP the marginal SHAPley values and the conditional SHAPley values have elegant forms. Specifically, let $\nu_M(x_j)$ denote the marginal SHAPley value and $\nu_C(x_j)$ denote the conditional SHAPley value. They take the form,

$$
\begin{align}
\nu_C(x_j) &= \nu_M(x_j) + \frac{\rho(3+2\rho)}{2(1+\rho)(1+2\rho)}(x_j - \bar{x})\\
\nu_M(x_j) &= \frac{x_j}{1+2\rho}
\end{align}
$$
