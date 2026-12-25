The simulations evaluates the $\eta_0(x_{-j})$ function, $E[s(X_j,x_{-j})\mid X_{-j}=x_{-j},Y=0]$ from the manuscript for Model 4 described below:

{\bf Model 4:  Lognormal covariate.}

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


$$
\begin{aligned}
X_2 \mid X_3,Y &\sim \text{Ber}(\pi(X_3,Y)) \\
\text{logit}(\pi(X_3,Y)) &= \alpha_0 + \alpha_1 X_3
+ \alpha_2 \log(1+|X_3|) \\
&\quad + Y\left(\beta_0 + \beta_1 X_3
+ \beta_2 \log(1+|X_3|)\right) \\
\boldsymbol{\alpha} &= (-1,0.8,0.5) \\
\boldsymbol{\beta} &= (2,0,0)
\end{aligned}
$$
