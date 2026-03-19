# May 2025
# generate.R generates a random boolean threshold network

library('BoolNet')
library('calculus') #used
library('knitr') #used

# --- Start timing ---
start_time <- Sys.time()

# Define the default filename
default_random_seed <- 12345
default_out_filename <- "_mat"

# Get command line arguments
args <- commandArgs(trailingOnly = TRUE)
cat("Usage: Rscript generate.R <random_seed> <out_filename>\n")

# Check if the user input is empty
if (length(args) == 0)
{
  random_seed <- default_random_seed
  out_filename <- paste0(default_out_filename, "_", random_seed, ".out")

  cat(sprintf("Using default random_seed: %s\n", random_seed))
  cat(sprintf("Using default out_filename: %s\n", out_filename))

} else {
  if (length(args) < 2) {
    # stop("Usage: Rscript generate.R <random_seed> <out_filename>", call. = FALSE)
    stop("Usage: Rscript generate.R <random_seed> <out_filename>")
  }
  random_seed  <- as.numeric(args[1])
  out_filename <- sprintf("%s_%d.out",args[2], random_seed)

  cat(sprintf("Using random_seed: %s\n", random_seed))
  cat(sprintf("Using out_filename: %s\n", out_filename))
}


# define the reference network

matrix_52x52 <- matrix(0, nrow = 49, ncol = 49)
# Loop through the first 15 rows
for (i in 1:13) {
  # Set the diagonal entry to 1
  matrix_52x52[i, i] <- 1
}
#14 IL7R
matrix_52x52[14,37] <- 1 #SPI1
matrix_52x52[14,38] <- 1 #FOXO1
matrix_52x52[14,47] <- 1 #STAT5
matrix_52x52[14,39] <- 1 #EBF1
matrix_52x52[14,40] <- -1 #CEBPA
matrix_52x52[14,31] <- -1 #Irf4

#15 BCR, SPI1 | TCF3 | Irf4 |EBF1 |FOXO1 |BCR & !(STAT5|SPL65|NFkB)
matrix_52x52[15,37] <- 1 #SPI1
matrix_52x52[15,49] <- 1 #TFC3
matrix_52x52[15,31] <- 1 #Irf4
matrix_52x52[15,39] <- 1 #EBF1
matrix_52x52[15,38] <- 1 #FOXO1
matrix_52x52[15,15] <- 1 #BCR
matrix_52x52[15,47] <- -1 #STAT5
matrix_52x52[15,43] <- -1 #SPL65
matrix_52x52[15,22] <- -1 #NFkB

#16 VCAM1, (PI3K | NFkB) & ! Bcatenin
matrix_52x52[16,23] <- 1 #PI3K
matrix_52x52[16,22] <- 1 #NFkB
matrix_52x52[16,37] <- 1 #SPI1
matrix_52x52[16,41] <- 1 #SPI1_2
matrix_52x52[16,17] <- -1 #Bcatenin
matrix_52x52[16,48] <- -1 #IKZF1

#17 Bcatenin, !(GSK3B|FOXO3a|NFkB)
matrix_52x52[17,19] <- -1 #GSK3B
matrix_52x52[17,20] <- -1 #FOXO3a
matrix_52x52[17,22] <- -1 #NFkB

#18 ROS, (TLR | TLR4 | IL1) & !FOXO3a
matrix_52x52[18,3] <- 1 #TLR
matrix_52x52[18,8] <- 1 #TLR4
matrix_52x52[18,28] <- 1 #IL1
matrix_52x52[18,20] <- -1 #FOXO3a

#19 GSK3B, !PI3K
matrix_52x52[19,23] <- -1 #PI3K

#20 FOXO3a, ROS|Bcatenin & !(BCRABL|ERK|PI3K)
matrix_52x52[20,18] <- 1 #ROS
matrix_52x52[20,17] <- 1 #Bcatenin
matrix_52x52[20,6] <- -1 #BCRABL
matrix_52x52[20,21] <- -1 #ERK
matrix_52x52[20,23] <- -1 #PI3K

#21 ERK, ROS|PI3K|GCSF|TLR|GSK3B|Gifi1|BCR|CXCR7|VLA4&!FOXO3a
matrix_52x52[21,18] <- 1 #ROS
matrix_52x52[21,23] <- 1 #PI3K
matrix_52x52[21,7] <- 1 #GCSF
matrix_52x52[21,3] <- 1 #TLR
matrix_52x52[21,19] <- 1 #GSK3B
matrix_52x52[21,36] <- 1 #Gfi1
matrix_52x52[21,15] <- 1 #BCR
matrix_52x52[21,26] <- 1 #CXCR7
matrix_52x52[21,27] <- 1 #VLA4
matrix_52x52[21,20] <- -1 #FOXO3a

#22 NFkB, ERK | ROS| PI3K| TLR| CD40 | RAG |SPL65|EBF1|FOXO1 &!(SPL65|NFkB|FOXO3a)
matrix_52x52[22,21] <- 1 #ERK
matrix_52x52[22,18] <- 1 #ROS
matrix_52x52[22,23] <- 1 #PI3K
matrix_52x52[22,3] <- 1 #TLR
matrix_52x52[22,10] <- 1 #CD40
matrix_52x52[22,35] <- 1 #RAG
matrix_52x52[22,43] <- 1 #SPL65
matrix_52x52[22,39] <- 1 #EBF1
matrix_52x52[22,38] <- 1 #FOXO1
matrix_52x52[22,22] <- -1 #NFkB
matrix_52x52[22,20] <- -1 #FOXO3a

#23 PI3K, (BCRABL | ROS | GCSF | TLR | TLR4 | CXCR4 | RAS | CXCR7 | VLA4) & !FOXO3a
matrix_52x52[23,6] <- 1 #BCRABL
matrix_52x52[23,18] <- 1 #ROS
matrix_52x52[23,7] <- 1 #GCSF
matrix_52x52[23,3] <- 1 #TLR
matrix_52x52[23,8] <- 1 #TLR4
matrix_52x52[23,25] <- 1 #CXCR4
matrix_52x52[23,42] <- 1 #RAS
matrix_52x52[23,26] <- 1 #CXCR7
matrix_52x52[23,27] <- 1 #VLA4
matrix_52x52[23,16] <- 1 #VCAM1
matrix_52x52[23,47] <- 1 #STAT5
matrix_52x52[23,20] <- -1 #FOXO3a
matrix_52x52[23,40] <- -1 #CEBPA
matrix_52x52[23,43] <- -1 #SPL65

#24 CXCL12, (CX43 | Notch) & !(Bcatenin | NFkB)
matrix_52x52[24,2] <- 1 #CX43
matrix_52x52[24,1] <- 1 #Notch
matrix_52x52[24,17] <- -1 #Bcatenin
matrix_52x52[24,22] <- -1 #NFkB

#25 CXCR4, (CXCL12 | Notch | TCF3 | Irf4) & !(GCSF | CXCR7 | Gfil)
matrix_52x52[25,24] <- 1 #CXCL12
matrix_52x52[25,1] <- 1 #Notch
matrix_52x52[25,49] <- 1 #TCF3
matrix_52x52[25,31] <- 1 #Irf4
matrix_52x52[25,7] <- -1 #GCSF
matrix_52x52[25,26] <- -1 #CXCR7
matrix_52x52[25,36] <- -1 #Gfi1

#26 CXCR7, (CXCL12 | Gifi1 | NFkB) & !Irf4
matrix_52x52[26,24]<- 1 #CXCL12
matrix_52x52[26,36]<- 1 #Gfi1
matrix_52x52[26,22]<- 1 #NFkB
matrix_52x52[26,31]<- -1 #Irf4

#27 VLA4, (CXCR4 | VCAM1)
matrix_52x52[27,25]<- 1 #CXCR4
matrix_52x52[27,16]<- 1 #VCAM1

#28 IL1, (ROS | NFkB) & !PI3K
matrix_52x52[28,18]<- 1 #ROS
matrix_52x52[28,22]<- 1 #NFkB
matrix_52x52[28,23]<- -1 #PI3K

#29 BCL6, (PAX5 | STAT6 | BCL6 | STAT5) & !(ERK | Blimp1)
matrix_52x52[29,44]<- 1 #PAX5
matrix_52x52[29,32]<- 1 #STAT6
matrix_52x52[29,29]<- 1 #BCL6
matrix_52x52[29,47]<- 1 #STAT5
matrix_52x52[29,21]<- -1 #ERK
matrix_52x52[29,30]<- -1 #Blimp1

#30 Blimp1, (Irf4 | ERK | STAT3) & !(PAX5 | BCL6 | Bach2)
matrix_52x52[30,31]<- 1 #Irf4
matrix_52x52[30,21]<- 1 #ERK
matrix_52x52[30,34]<- 1 #STAT3
matrix_52x52[30,44]<- -1 #PAX5
matrix_52x52[30,29]<- -1 #BCL6
matrix_52x52[30,33]<- -1 #Bach2

#31 Irf4, (Irf4 | Blimp1 | NFkB) & !BCL6
matrix_52x52[31,31]<- 1 #Irf4
matrix_52x52[31,30]<- 1 #Blimp1
matrix_52x52[31,22]<- 1 #NFkB
matrix_52x52[31,39]<- 1 #EBF1
matrix_52x52[31,47]<- -1 #STAT5
matrix_52x52[31,29]<- -1 #BCL6

#32 STAT6, (BCRABL | PAX5 | Notch | IL4R) & !JAK2
matrix_52x52[32,6]<- 1 #BCRABL
matrix_52x52[32,44]<- 1 #PAX5
matrix_52x52[32,1]<- 1 #Notch
matrix_52x52[32,12]<- 1 #IL4R
matrix_52x52[32,45]<- -1 #JAK2

#33 Bach2, PAX5 & !Blimp1
matrix_52x52[33,44]<- 1 #PAX5
matrix_52x52[33,30]<- -1 #Blimp1 

#34 STAT3, (BCRABL | PAX5 | IL21R | JAK2 | Notch)
matrix_52x52[34,6]<- 1 #BCRABL
matrix_52x52[34,44]<- 1 #PAX5
matrix_52x52[34,11]<- 1 #IL21R
matrix_52x52[34,45]<- 1 #JAK2
matrix_52x52[34,1]<- 1 #Notch

#35 RAG, (EBF1 | FOXO1) & !NFkB
matrix_52x52[35,39]<- 1 #EBF1
matrix_52x52[35,38]<- 1 #FOXO1
matrix_52x52[35,22]<- -1 #NFkB

#36 Gfi1, (GCSF | TLR4)
matrix_52x52[36,8]<- 1 #TLR4
matrix_52x52[36,48]<- 1 #IKZF1
matrix_52x52[36,39]<- 1 #EBF1
matrix_52x52[36,40]<- 1 #CEBPA

#37 SPI1, RUNX1 | TCF3 | IKZF1 & !CEBPA
matrix_52x52[37,46]<- 1 #ETV6RUNX1
matrix_52x52[37,49]<- 1 #TCF3
matrix_52x52[37,48]<- 1 #IKZF1
matrix_52x52[37,36]<- 1 #Gfi1
matrix_52x52[37,40]<- -1 #CEBPA

#38 FOXO1, (TCF3 | EBF1) & !(PI3K | NFkB | SPL65 | CEBPA)
matrix_52x52[38,49]<- 1 #TCF3
matrix_52x52[38,39]<- 1 #EBF1
matrix_52x52[38,23]<- -1 #PI3K
matrix_52x52[38,22]<- -1 #NFkB
matrix_52x52[38,43]<- -1 #SPL65
matrix_52x52[38,40]<- -1 #CEBPA

#39 EBF1, RUNX1 | EBF1 | SPI1 | STAT5 | PAX5
matrix_52x52[39,46]<- 1 #ETV6RUNX1
matrix_52x52[39,39]<- 1 #EBF1
matrix_52x52[39,37]<- 1 #SPI1
matrix_52x52[39,47]<- 1 #STAT5
matrix_52x52[39,44]<- 1 #PAX5
matrix_52x52[39,38]<- 1 #FOXO1
matrix_52x52[39,49]<- 1 #TCF3
matrix_52x52[39,40]<- -1 #CEBPA

#40 CEBPA, (RUNX1 | SPI1 | SPI1_2) & !(FOXO1 | EBF1 | IKZF1)
matrix_52x52[40,46]<- 1 #ETV6RUNX1
matrix_52x52[40,37]<- 1 #SPI1
matrix_52x52[40,41]<- 1 #SPI1_2
matrix_52x52[40,38]<- -1 #FOXO1
matrix_52x52[40,39]<- -1 #EBF1
matrix_52x52[40,48]<- -1 #IKZF1

#41 SPI1_2, RUNX1 | SPI1_2 & !(Gfil | TCF3 | IKZF1)
matrix_52x52[41,46]<- 1 #ETV6RUNX1
matrix_52x52[41,41]<- 1 #SPI1_2
matrix_52x52[41,36]<- -1 #Gfil
matrix_52x52[41,49]<- -1 #TCF3
matrix_52x52[41,48]<- -1 #IKZF1

#42 RAS, (BCRABL | JAK2 | GEFS) & !GTP
matrix_52x52[42,6]<- 1 #BCRABL
matrix_52x52[42,45]<- 1 #JAK2
matrix_52x52[42,5]<- 1 #GEFS
matrix_52x52[42,36]<- 1 #Gfil
matrix_52x52[42,4]<- -1 #GTP

#43 SPL65, FOXO1|PAX5
matrix_52x52[43,38]<- 1 #FOXO1
matrix_52x52[43,44]<- 1 #PAX5

#44 PAX5,(PAX5 | STAT5 | SPI1 | FOXO1 | EBF1 | Irf4) & !(ERK | Blimp1 | CEBPA)
matrix_52x52[44,44]<- 1 #PAX5
matrix_52x52[44,47]<- 1 #STAT5
matrix_52x52[44,37]<- 1 #SPI1
matrix_52x52[44,38]<- 1 #FOXO1
matrix_52x52[44,39]<- 1 #EBF1
matrix_52x52[44,31]<- 1 #Irf4
matrix_52x52[44,21]<- -1 #ERK
matrix_52x52[44,30]<- -1 #Blimp1
matrix_52x52[44,40]<- -1 #CEBPA

#45 JAK2, PAX5
matrix_52x52[45,44]<- 1 #PAX5

#46 ETV6RUNX1, !(ERK)
matrix_52x52[46,37]<- 1 #SPI1
matrix_52x52[46,41]<- 1 #SPI1_2
matrix_52x52[46,36]<- 1 #Gfil
matrix_52x52[46,48]<- 1 #IKZF1
matrix_52x52[46,21]<- -1 #ERK

#47 STAT5, IL2R|BCRABL|PAX5|JAK2|Notch|VLA4|VCAM1|IL7R&!SPL65
matrix_52x52[47,9]<- 1 #IL2R
matrix_52x52[47,6]<- 1 #BCRABL
matrix_52x52[47,44]<- 1 #PAX5
matrix_52x52[47,45]<- 1 #JAK2
matrix_52x52[47,1]<- 1 #Notch
matrix_52x52[47,27]<- 1 #VLA4
matrix_52x52[47,16]<- 1 #VCAM1
matrix_52x52[47,14]<- 1 #IL7R
matrix_52x52[47,43]<- -1 #SPL65

#48 IKZF1, RUNX1 & !(JAK2 | STAT3 | STAT6)
matrix_52x52[48,46]<- 1 #ETV6RUNX1
matrix_52x52[48,37]<- 1 #SPI1
matrix_52x52[48,31]<- 1 #Irf4
matrix_52x52[48,45]<- -1 #JAK2
matrix_52x52[48,34]<- -1 #STAT3
matrix_52x52[48,32]<- -1 #STAT6
matrix_52x52[48,40]<- -1 #CEBPA

#49 TCF3, (IKZF1 | SPI1 | PAX5 | EBF1 | Gfil) & !SHMT2
matrix_52x52[49,48]<- 1 #IKZF1
matrix_52x52[49,37]<- 1 #SPI1
matrix_52x52[49,44]<- 1 #PAX5
matrix_52x52[49,39]<- 1 #EBF1
matrix_52x52[49,36]<- 1 #Gfil
matrix_52x52[49,13]<- -1 #SHMT2








generate_random_matrix <- function() {
  
  random_mat <- matrix_52x52
  set.seed(random_seed)

  for (i in 1:nrow(matrix_52x52)) {
    # Get indices of non-zero entries for each row
    non_zero_indices <- which(matrix_52x52[i,] != 0)
    n_non_zero <- length(non_zero_indices)
    
    pos_indices <- which(matrix_52x52[i, non_zero_indices] == 1)
    neg_indices <- which(matrix_52x52[i, non_zero_indices] == -1)
    
    # Assign random values based on the count of non-zero entries
    random_mat[i, non_zero_indices[pos_indices]] <- sample(1:n_non_zero, length(pos_indices), replace = TRUE)
    random_mat[i, non_zero_indices[neg_indices]] <- sample(-1:-n_non_zero, length(neg_indices), replace = TRUE)
  }
  
  return(random_mat)
} # generate_random_matrix





# Create '1' random matrices based on the given matrix
matrix <- generate_random_matrix()
cat("", file = out_filename)
  
for(i in 1:49){
      cat(matrix[i,], file= out_filename, append = TRUE)
      cat("\n", file = out_filename, append = TRUE)
}
cat("results saved on", out_filename,"\n")



# --- End timing and print result ---
end_time <- Sys.time()
time_taken <- end_time - start_time

cat("\n") # Add a newline after any progress updates
cat("generate.R execution time: ", format(time_taken, digits = 3), "\n\n")
