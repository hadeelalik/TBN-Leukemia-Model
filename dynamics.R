# May 2025
# dynamics.R takes the formula associated to the random boolean network and computes the dynamics

library('BoolNet')
library('calculus') 
library('knitr') 

suppressPackageStartupMessages(library(dplyr))

# --- Start timing ---
start_time <- Sys.time()

# Get command line arguments
args <- commandArgs(trailingOnly = TRUE)
cat("Usage: Rscript dynamics.R <in_filename> <out_filename_fp> <out_filename_lc>\n")

# Check if the correct number of arguments is provided
if (length(args) < 4) {
    stop("Usage: Rscript script.R <in_filename> <out_filename_fp> <out_filename_lc>")
}
in_filename  <- args[1]
out_filename_fp <- args[2]
out_filename_lc <- args[3]
out_filename_fdata <- args[4]
cat("in_filename = ", in_filename, "\n")
cat("out_filename_fp = ", out_filename_fp, "\n")
cat("out_filename_lc = ", out_filename_lc, "\n")
cat("out_filename_fdata = ", out_filename_fdata, "\n")


inputs <- 13
inside <- 36
fdata <- data.frame(col1 = character(), stringsAsFactors = FALSE)
B_ALL <- loadNetwork(in_filename)
initia1 <- as.matrix(expand.grid(replicate(inputs, 0:1, simplify = FALSE)))
fdata <- data.frame(col1 = character(), stringsAsFactors = FALSE)

for (i in 1:2^inputs){

    string <- character()
    state <-  c(initia1[i,],rep(0,inside))
    dataattr<- getAttractors(B_ALL, method ="chosen", startStates = list(state))
    attr_seq<- getAttractorSequence(dataattr,1)

    if (nrow(attr_seq)==1){
        fdata[i,1]<- substring(paste0(attr_seq,collapse = ""),inputs+1)
    }else{
        for (j in 1:nrow(attr_seq)){
            row <- substring(paste0(attr_seq[j,], collapse = ""),inputs+1)
            string<- c(string,row)
        }
        fdata[i,1]<- paste(string,collapse = ", ")
    }
}
attr_data <- fdata %>%
    distinct(col1, .keep_all = FALSE)

attr_data_fp <- filter(attr_data, !grepl(",", col1))  
attr_data_lc <- filter(attr_data, grepl(",", col1))
combined_df<- cbind(apply(initia1, 1, paste0, collapse = ""), fdata)

cat(attr_data_fp$col1, file = out_filename_fp, sep = "\n")
cat(attr_data_lc$col1, file = out_filename_lc , sep = "\n")
write.table(
  combined_df,
  file = out_filename_fdata,
  sep = "\t",           
  row.names = FALSE,
  col.names = FALSE,
  quote = FALSE
)



# --- End timing and print result ---
end_time <- Sys.time()
time_taken <- end_time - start_time

cat("\n") # Add a newline after any progress updates
cat("dynamics.R execution time: ", format(time_taken, digits = 3), "\n\n")
