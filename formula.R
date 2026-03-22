# 21.05.2025
# formula.R takes the random matrix and generates the logical formula

library('BoolNet')  ## Warning: package 'BoolNet' was built under R version 4.2.3
library('calculus') # used ## Warning: package 'calculus' was built under R version 4.2.2
library('knitr')    # used ## Warning: package 'knitr' was built under R version 4.2.1

# --- Start timing ---
start_time <- Sys.time()

# Define the default filename
default_in_filename <- "_mat.out"
default_out_filename <- "_formula.out"

# Get command line arguments
args <- commandArgs(trailingOnly = TRUE)
cat("Usage: Rscript formula <in_filename> <out_filename>\n")

# Check if the user input is empty
if (length(args) == 0)
{
    # Prompt the user for a filename
    # The message will include the default in parentheses
    # user_input <- readline(prompt = paste0("Enter filename (default: ", default_filename, "): "))

    # If empty, use the default filename
    in_filename <- default_in_filename
    out_filename <- default_out_filename
    message(paste("Using default in_filename:", in_filename))
    message(paste("Using default out_filename:", out_filename))
} else {
    # Otherwise, use the user's input
    # filename <- user_input
    # message(paste("Using filename from input:", filename))
    # Check if the correct number of arguments is provided
    if (length(args) < 2) {
        stop("Usage: Rscript script.R <in_filename> <out_filename>", call. = FALSE)
    }
    in_filename  <- args[1]
    out_filename <- args[2]
    cat("in_filename = ", args[1], "\n")
    cat("out_filename = ", args[2], "\n")
}


# function to compute ...
TB_Bnet <- function(fname){
  M <- read.table(fname)
  n<- nrow(M)
  t<-rep(0,n)
  if(n != 49){
    cat("Error in TB_Bnet, n is ", n, "\n" )
    stop()
    }
  genes <-c("Notch","CX43","TLR","GTP","GEFS","BCRABL","GCSF","TLR4","IL2R","CD40","Ag","IL21R","IL4R","SHMT2","IL7R","BCR","VCAM1","Bcatenin","ROS","GSK3B","FOXO3a","ERK","NFkB","PI3K","CXCL12","CXCR4","CXCR7","VLA4","IL1","BCL6","Blimp1","Irf4","STAT6","Bach2","STAT3","RAG","Gfil","SPI1","FOXO1","EBF1","CEBPA","SPI1_2","RAS","SLP65","PAX5","JAK2","ETV6RUNX1","STAT5","IKZF1","TCF3")
  st<- character()
  for (i in 14:n){
    non_zero_k <- which(M[i,] != 0)
    non_zero_indices_row <- M[i, ][M[i, ] != 0]
    states<- as.matrix(expand.grid(replicate(length(non_zero_k), 0:1, simplify = FALSE)))
    f<- character()
    G <- character()
    for (j in 1:2^length(non_zero_k)){
      g1 <- character()
      g2 <- character()
      D <- as.numeric(non_zero_indices_row) %*% as.numeric(states[j,])
      #print(D)
      if(D > t[i]){
        for (k in 1:length(non_zero_k)){
          if(states[j,k]==1 & M[i,non_zero_k[k]]> 0){
            g1 <- c(g1,genes[non_zero_k[k]])
          }else if ( M[i,non_zero_k[k]] < 0 & states[j,][k]==0){
            g2 <-c(g2, paste("!",genes[non_zero_k[k]]))
          }
        }
        G <-c(G,combine_words(c(g1,g2),sep = " & ", and = " "))
      } else if (D == t[i]){
        for (k in 1:length(non_zero_k)){
          if( M[i,non_zero_k[k]] > 0 & states[j,][k]==1){
            g1 <- c(g1,genes[non_zero_k[k]])
          }else if ( M[i,non_zero_k[k]] < 0 & states[j,][k]==0){
            g2 <-c(g2, paste("!",genes[non_zero_k[k]]))
          }
        }
        G <-c(G,combine_words(c(g1,g2,genes[i]), sep = " & ", and = " "))
      }
    }
    f <- combine_words(unique(G),sep = "|", and = " ", before = "(", after = ")")
    if(length(f)==0){
      f <- genes[non_zero_indices_row[i]]
    }
    st[i] <- paste(genes[i], ",", f,"\n")
    #print(st[i])
  }
  cat("targets, factors\n",file=out_filename)
  for(s in 1:13){
    cat(paste(genes[s], ",", genes[s],"\n"),file=out_filename,append=TRUE)
  }
  for (l in 14:n){
    cat(st[l],file=out_filename,append=TRUE)
  }
}

TB_Bnet(in_filename)


# --- End timing and print result ---
end_time <- Sys.time()
time_taken <- end_time - start_time

cat("\n") # Add a newline after any progress updates
cat("formula.R execution time: ", format(time_taken, digits = 3), "\n\n")
