The simulations evaluates the $\eta_0(x_{-j})$ function, $E[s(X_j,x_{-j})\mid X_{-j}=x_{-j},Y=0]$ from the manuscript for Model 4 described below:

{\bf Model 4:  Lognormal covariate.}

## Requirements

Install the R packages used by the scripts:

```r
install.packages(c(
  "dbarts", "splines", "data.table", "mvtnorm", "dplyr", "tidyr",
  "ggplot2"
```
The scripts were checked with R 4.4.1 and these direct dependency versions:
`boot` 1.3-30, `mixtools` 2.0.0.1, `coda` 0.19-4.1, `dplyr` 1.1.4,
`MCMCpack` 1.7-1, `DirichletReg` 0.7-2, `mvtnorm` 1.3-3,
`MASS` 7.3-60.2, `scales` 1.4.0, `invgamma` 1.2,
`truncnorm` 1.0-9, and `sn` 2.1.1. Exact seeded draws may depend on the
R and package versions and numerical libraries.

## Details
We assume that $[X_1 \mid X_2, X_3, Y]$ is distributed as a log normal distribution, 
$[X_2 \mid X_3,Y]$ is Bernoulli, and $[X_3 \mid Y]$ is normal, according to
the following parameterizations:  

$$
\begin{aligned}
X_3 \mid Y &\sim \mathcal{N}(Y/2,1) \\
X_2 \mid X_3,Y &\sim \text{Ber}(\pi(X_3,Y))\\
X_1 \mid X_2,X_3,Y &\sim \text{log-Normal}( \mu = \nu(X_2,X_3,Y),\sigma^2 = 0.25)
\end{aligned}
$$

For reproducibility the simulation seed is set to 100. The file does several things. Firstly the function provides the user the option of inputting their own data instance $x = (x_1,x_2,x_3)$ in order to compare the three $eta_0$ values across the three competing methods. The folder also allows one to customize the number of training and test samples as well as change the parameters of the model to see how these change as well. The other portions of the code allow one to gauge other accuracry measures such as (i) the sign agreement between the method and the oracle, (ii) how many times a specific method was closest, and (iii) the RMSE on the test set. Individually each is not very valuable information but altogether the use case is obvious.
