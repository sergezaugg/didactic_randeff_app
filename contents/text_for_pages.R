# ---------------------------
# Description : text to be used in pages
# Author : Serge Zaugg
# ---------------------------

ptext <- list(
  
  about_tx_1 = "
    Clustered data are common in real-world applications, such as repeated measurements, 
    cluster-randomized trials, or ecological data collected across regions.
    A widely used statistical approach for analysing such data is the 
    linear mixed-effects model (LMM). However, its underlying principles can be difficult to grasp, 
    particularly for those without a statistical background.  
    This app aims to bridge that gap by providing an intuitive, interactive way to explore 
    clustered data, experiment with different data structures, and understand how 
    LMMs behave. It also allows users to compare their results with those from 
    linear models using Ordinary Least Squares (OLS), which do not account for clustering and are 
    generally inappropriate for this type of data. They are 
    included for educational purposes, to illustrate why accounting for clustering matters.
    ",
  
  about_tx_2 = "
    We first simulate clustered data using predefined true parameters. Users can specify the 
    between-cluster variance, residual variance, 
    and the true difference in means between groups A and B.
    For simplicity, the number of observations per cluster is fixed and equal across all clusters.
    The simulated data are then analysed using both a mixed-effects model (LMM) and an 
    ordinary regression model (OLS). The results are compared in terms of estimated group differences, 
    p-values, and confidence intervals.
    ",
  
  
  quick_guide_tx_0 = "When you hit Re-run, a new dataset is simulated, with random realizations 
  of the between- and within-cluster variability. You can examine how the p-values and CIs behave for that particular dataset.
  Hit Re-run several times to get an intuitive understanding of how the models behave.
  ",
  
  quick_guide_tx_1 = "Panel 1: Set true values from which to simulate datasets",
  quick_guide_tx_2 = "Panel 5: See realization of dataset (RE-RUN to simulate new)",
  quick_guide_tx_3 = "Panel 2 & 3: See effect etimates (95%-CIs) from LMM & OLS",
  quick_guide_tx_4 = "Panel 6: Visually compare etimates (95%-CIs) to null hypothesis",  
  
  quick_guide_tx_5a = "Initial scenario has groups A and B with same mean, so the true effect is zero. 
  Under this scenario, a well-calibrated model should rarely* produce 
  p-values below 0.05 or 95%-CIs entirely above or below zero.
  " ,
  
  quick_guide_tx_5b = "
  * Approximately 5 out of every 100 simulations.
  "   
    
  
)

