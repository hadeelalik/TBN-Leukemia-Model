This directory contains the following files:

README.txt     this readme

generate.R	   contains the definition of the network for the B-ALL GRN
formula.R	     takes the random matrix and generates the logical formula
dynamics.R     takes the formula associated to the random boolean network and computes the dynamics

run-all.sh     the bash script to run the ensemble
single-job.sh  the bash scripts to run  single netwrok fo the ensemble using the R scripts above


To run the ensemble do the following (assuming you has R installed hence Rscript)

To run N calculations (i.e., networks) on K cores on a multicore CPU
  run-all.sh -n N -p K

