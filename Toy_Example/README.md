The simulations evaluates the eta, $E[s(X_j,x_{-j})\mid X_{-j}=x_{-j},Y=0]$ from the manuscript for Model 4 described below:

{\bf Model 4:  Lognormal covariate.}

We assume that $[X_1 \mid X_2, X_3, Y]$ is distributed as a log normal distribution, 
$[X_2 \mid X_3,Y]$ is Bernoulli, and $[X_3 \mid Y]$ is normal, according to
the following parameterizations:  
\begin{equation}
\lsq X_3 \cond Y=y \rsq &\sim& N(\mu_y=\frac{y}{2},\sigma^2=1), \\ \\
\lsq X_2 \cond X_3 , Y \rsq  &\sim& \text{Ber}( \pi(X_3,Y) ),\\
\text{logit}( \pi(X_3,Y) ) &=& \alpha_0 + \alpha_1 X_3 + \alpha_2 log(1+|X_3|)\\
& & \mbox{} +Y   \left( \beta_0 + \beta_1 X_3 + \beta_2 log(1+|X_3|)  \right)\\
\pi(X_3,Y) &=& Pr(X_2=1 \cond X_3, Y)\\
\boldsymbol{alpha} &=& (-1,0.8,0.5)\\
\boldsymbol{beta} &=& (2,0,0) \\ \\
\lsq X_1 \cond X_2,X_3,Y \rsq &\sim& \text{log-Normal}( \mu = \nu(X_2,X_3,Y),\sigma^2 = 0.25),\\
\nu(X_2,X_3,Y) &=& E[log(X_1) \cond X_2,X_3,Y]\\
&=& \gamma_0 + \gamma_1 X_2 +  \gamma_2 X_3 + \gamma_3 sin(X_2+1.5X^2_3) + \gamma_4 X_2 X_3 \\
& & \mbox{} + Y  \left( \delta_0 +\delta_1 X_2 +  \delta_2 X_3 + \delta_3 sin(X_2+1.5X^2_3) + \delta_4 X_2 X_3  \right)\\
\boldsymbol{gamma} &=& (-0.20,0.80,0.20,0.50,0.10)\\
\boldsymbol{delta} &=& (0.50,0,0,0,0)
\end{equation}
