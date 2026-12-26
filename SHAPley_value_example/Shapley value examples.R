library(mvtnorm)
library(ggplot2)
library(patchwork)

################################################################################
### Step 0: Define the necessary functions to do the analysis
################################################################################

logodds <- function(x) log(x/(1-x))
expit <- function(x) exp(x) / (1 + exp(x))
risk_score <- function(p,X){ 
# logit( P(Y=1|X) ) =
logit <- (qlogis(p) + 
          dmvnorm(x=X,mean=mu1,sigma = S1,log=T) - 
          dmvnorm(x=X,mean=mu0,sigma =  S0, log = T)
          )
return(logit)
}

### This uses monte carlo draws to calculate the SHAPley values
shap <- function(datum,bg_X,N){

### Marginal SHAP
marg_shap <- matrix(NA,ncol=ncol(datum),nrow=nrow(datum))
   
### Conditional SHAP
cond_shap <- matrix(NA,ncol=ncol(datum),nrow=nrow(datum))


J<- ncol(datum)
n <- J + 1
Z <- expand.grid(replicate(n, 0:1, simplify = FALSE))
SHAP_matrix <- Z[!(Z[,1]==0),]
SHAP_matrix <- as.matrix(SHAP_matrix)

for( x in 1:nrow(datum)){  
# define the instant to be calculated as h
h <-  datum[x,] 

### Calculate conditional distributions
matrix_list_cond <- list()
for( a in 1:nrow(SHAP_matrix) ){
l <- which(SHAP_matrix[a,-1]==0)
       
if(length(l) == length(SHAP_matrix[a,-1]) ){
### Draw samples of Xj | X_(-j)
Dat <- as.data.frame( bg_X )
colnames(Dat) <- sapply(1:ncol(datum), function(x) paste0("H",x))
}
else if(length(l) == 0 ){
### Draw samples of Xj | X_(-j)
Dat <- as.data.frame(matrix(h,nrow=1))
colnames(Dat) <- sapply(1:ncol(datum), function(x) paste0("H",x))
}
else{
Dat <- t( replicate(n=N, c(h) ) )
Y0_cond1 <- rmvnorm(n=N,mean= mu0[l] + S0[l,-l] %*% chol2inv(chol(S0[-l,-l])) %*% (h-mu0)[-l],sigma= S0[l,l]-S0[l,-l] %*% chol2inv(chol(S0[-l,-l])) %*% S0[-l,l] )

### Replace columns in this matrix with
Dat[,l] <- Y0_cond1
Dat <- as.data.frame(Dat)
colnames(Dat) <- sapply(1:ncol(datum), function(x) paste0("H",x))
}
matrix_list_cond[[a]] <- Dat
}
     
### Calculate marginal distributions
matrix_list_marg <- list()
for( a in 1:nrow(SHAP_matrix) ){
l <- which(SHAP_matrix[a,-1]==0)
       
if(length(l) == length(SHAP_matrix[a,-1]) ){
Dat <- bg_X
Dat <- as.data.frame(Dat)
colnames(Dat) <- sapply(1:ncol(datum), function(x) paste0("H",x))
}
else if(length(l) == 0 ){
### Draw samples of Xj | X_(-j)
Dat <- h 
Dat <- as.data.frame(matrix(Dat,nrow=1))
colnames(Dat) <- sapply(1:ncol(datum), function(x) paste0("H",x))
}
else{
Dat <- t( replicate(n=nrow(bg_X),c(h) ) )
         
### Replace columns in this matrix with
Dat[,l] <- bg_X[,l]
Dat <- as.data.frame(Dat)
colnames(Dat) <- sapply(1:ncol(datum), function(x) paste0("H",x))
}
matrix_list_marg[[a]] <- Dat
}
     
### Create the response vectors
SHAP_y_cond <- c()
SHAP_y_marg <- c()
     
### Calculation of response vector for shapley values 
for( a in 1:nrow(SHAP_matrix)){

### Calculation of E[s(X_{a},x_{-a})|X_{-a}=x_{-a},Y=0] for conditional shap
SHAP_y_cond[a] <- mean( risk_score(p=p,X=matrix_list_cond[[a]] ) ) 
       
### Calculation of E[s(X_{a},x_{-a})|Y=0] for marginal shap
SHAP_y_marg[a] <- mean( risk_score(p=p,X=matrix_list_marg[[a]] ) )
}
     
# KernelSHAP weights
SHAP_wts <- sapply(rowSums(SHAP_matrix)-1,function(j) (J-1)/( choose(n=J,k=j)*j*(J-j) )  )     
### shapley value weight matrix W
SHAP_wts[c(1,length(SHAP_wts))] <- 1e9
SHAP_W <- diag(SHAP_wts)

### SHAP calculation
condy <- solve(t(SHAP_matrix) %*% SHAP_W %*% SHAP_matrix) %*% t(SHAP_matrix) %*% SHAP_W %*% SHAP_y_cond
margy <- solve(t(SHAP_matrix) %*% SHAP_W %*% SHAP_matrix) %*% t(SHAP_matrix) %*% SHAP_W %*% SHAP_y_marg

### Store information
cond_shap[x,] <- condy[-1]
marg_shap[x,] <- margy[-1]
}
info <- list(marginal = marg_shap,conditional = cond_shap)
return(info) 
}

### This calculates the SHAPley values by hand since we have a nice DGP
shap_analytic <- function(x,r){
  
  # Marginal SHAP
  marg_shap <- x/(1+2*r)
  
  # Conditional SHAP
  adjustment <- ( r/2*(3+2*r)/((1+r)*(1+2*r)) )
  cond_shap <- marg_shap+adjustment*(x-rowMeans(x))
  info <- list(marginal = marg_shap,conditional = cond_shap)
  return(info) 
}

################################################################################
### Step 1: Define the necessary functions to do the analysis
################################################################################

p <- 0.5 # prevalence
J <- 3 # covariate size
corr <- c(0,0.1,0.3,0.5,0.7,0.9) # correlations to explore

Z <- matrix(c(3,0.50,0.25,-0.25,1.5,2.5,1.25,1.5,1,0,0,0), nrow=4, byrow=T)

shap_values <- list()
probs <- list()
for(j in 1:6){
### Define the data X|Y

mu1 <- rep(1, J) # E[X|Y=1]
mu0 <- rep(0, J) # E[X|Y=0]

rho <- corr[j] #correlation

# Covariance matrices
S0 <- S1 <- matrix(rho, nrow = J, ncol = J)
diag(S0) <- diag(S1) <- 1

probs[[j]] <- expit( risk_score(p=p,X=Z) ) #probability vector for Z
shap_values[[j]] <- shap_analytic(x=Z,r=rho) #shapley values for each Z
}

################################################################################
### Step 2: Plot the SHAPley values
################################################################################

x_text_size <- 11
SHAP_plots <- list()

tracker_matrix <- cbind( patient = rep(1:2,times=3), corr = rep(c(1,3,4),each=2) )
corr_labels <- rep(c("\u03c1 = 0","\u03c1 = 0.30","\u03c1 = 0.50"),each=2)

for( s in 1:6){
a <- tracker_matrix[s,1]
e <- tracker_matrix[s,2]

df <- data.frame( x = c( shap_values[[e]][["conditional"]][a,],
                         shap_values[[e]][["marginal"]][a,]),
                  
                  covs =  c(sapply(1:3, function(x) paste0("X",x," = ",Z[a,x])),
                            sapply(1:3, function(x) paste0("X",x," = ",Z[a,x]))),
                  
                  group = rep(c("Conditional","Marginal"),each=3)  )

df$covs <- factor(df$covs,levels= c(sapply(c(3,2,1), function(x) paste0("X",x," = ",Z[a,x]))) )
df$title <- paste("Risk score:", round(logodds(probs[[e]][a]),2))
AA <- ggplot(data=df, aes(x=covs, y=x, fill = group)) +
  geom_bar(stat="identity", position=position_dodge())+
  facet_grid(.~title)+
  theme(axis.line = element_line(colour = "black",linewidth=2),
        text = element_text(size=16),
        axis.text = element_text(colour = "black",size = 16),
        axis.title = element_text(size = 20),
        axis.ticks.length=unit(.25, "cm"),
        axis.text.x = element_text(size=x_text_size),
        axis.text.y = element_text(vjust = 0.5, hjust=1,size=14),
        axis.ticks = element_line(colour = "black", linewidth = 1.5))+
  scale_fill_manual(name = "Sampling Method",
                    values = c(Marginal = "blue", 
                               Conditional = "green"),
                    labels = c(Marginal = "Marginal", 
                               Conditional = "Conditional "))+
  scale_x_discrete(name = "",
                     labels = c(bquote(X[3]==.(Z[a,3])),
                                bquote(X[2]==.(Z[a,2])),
                                bquote(X[1]==.(Z[a,1])) ) )+
  coord_flip(ylim=c(-1,3))+
  ggtitle(corr_labels[s])+
  xlab("")+
  ylab(if(s > 4) "SHAP value" else "")

SHAP_plots[[s]] <- AA
}

# Small plots used as row labels
rho_label <- function(value) {
  ggplot() +
    annotate(
      "text", x = 0, y = 0,
      label = paste0("rho == ", value),
      parse = TRUE, size = 7
    ) +
    xlim(-1, 1) +
    ylim(-1, 1) +
    theme_void()
}

# Remove the repeated correlation titles.
# Existing facet strips, including risk scores, remain.
panels <- lapply(SHAP_plots, function(p) p +labs(title = NULL) )

# Column headings
heading <- function(label) {
  ggplot() +
    annotate("text", x = 0, y = 0,
             label = label, fontface = "bold", size = 5.5) +
    theme_void()
}

combined <- wrap_plots(
  plot_spacer(),  heading("Patient A"), heading("Patient B"),
  rho_label(0),   panels[[1]],          panels[[2]],
  rho_label(0.3), panels[[3]],          panels[[4]],
  rho_label(0.5), panels[[5]],          panels[[6]],
  ncol = 3,
  widths = c(0.18, 1, 1),
  heights = c(0.12, 1, 1, 1),
  guides = "collect"
) &
  theme(legend.position = "bottom",
        legend.text = element_text(size = 14),
        legend.title = element_text(size = 16))

combined
ggsave("Figure 2.png", combined,width = 13.5, height = 9, dpi = 300)
