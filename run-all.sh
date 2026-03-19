#!/bin/bash
# May 2025
#
# Usage: $0 -n <value> [-p <1-32>]
# p = number of parallel runs of ${SCRIPT} (optional, nprocs maximum=32, default=2)
# n = number of total runs 


Rexe='./Rscript.exe'
nprocs=2
nruns=0
MAXPROCS=32


USAGE="Usage: $0 -n <value> [-p <1-32>]" 
while getopts p:n: c
do
  case $c in
  n)  # check if nruns is valid
      nruns=$OPTARG;
      if [ ${nruns} -lt 1 ]
      then
          echo "how many runs?"
          exit;
      fi
      ;;
  p)
      # Check if OPTARG is a valid integer first
      if ! [[ "$OPTARG" =~ ^[0-9]+$ ]]; then
        echo "Error: -p <NPROCS> must be an integer." >&2
        echo ${USAGE} >&2
        exit 1
      fi
      nprocs="$OPTARG" # Assign after validation
      # Now check the range (between 1 and ${MAXPROCS} inclusive)
      if (( ${nprocs} < 1 || ${nprocs} > ${MAXPROCS} )); then
        echo "Error: NPROCS value (${nprocs}) must be between 1 and ${MAXPROCS}." >&2
        echo ${USAGE} >&2
        exit 1
      fi
      ;;
  \?) 
      echo ${USAGE} >&2
      exit 2
      ;;
  esac
done

shift `expr $OPTIND - 1`
if [ $OPTIND -lt 2 ]
then
   echo $USAGE
   exit 1;
fi


# Configuration
NPROCS=${nprocs}           # Number of runs to go concurrently (batch size)
NRUNS=${nruns}             # Total number of simulations to execute
SCRIPT="single-job.sh"     # Path to your simulation script (e.g., single-job.sh)
                           # Make sure this script is executable (chmod +x your_r_script.R)
                           # and returns an exit status (0 for success, non-zero for failure)
timestamp=$(date +%d-%m-%Y_%H-%M-%S)  # get the time stamp to create the results' dir
dir=JOBS-${timestamp}              # name of the results' dir
echo "Creting results dir $dir"
mkdir -p ${dir}

MINRND=1
MAXRND=9999999
RANGERND=$((MAXRND - MINRND + 1))

# --- DO NOT EDIT BELOW THIS LINE UNLESS YOU KNOW WHAT YOU'RE DOING ---
echo "Starting simulation batch processing."
echo "Total simulations: ${NRUNS}"
echo "Concurrent processes (NPROCS): ${NPROCS}"
echo "Executing script: ${SCRIPT}"

# for random number generation
# Get 4 random bytes (32-bit integer) and convert to decimal
# od (octal dump) is used to read and format binary data
# -An: don't show address offset
# -N4: read 4 bytes
# -tu4: interpret as unsigned 4-byte (32-bit) integer
# tr -d ' ': remove spaces from od output

# Note: There's a slight bias with modulo if RAND_MAX isn't a multiple of RANGE.
# For /dev/urandom's large output, this bias is negligible for typical ranges.

completed_sims=0 # Counter for completed simulations
current_run=0    # Counter for the current simulation run number
pids=()          # Array to store process IDs (PIDs) of background jobs

# Function to check for finished jobs and free up slots
check_jobs() {
    # Loop through current PIDs and check their status
    for pid in "${pids[@]}"; do
        if kill -0 "$pid" 2>/dev/null; then
            # Process is still running (0 means success for kill, but here it's checking if process exists)
            : # Do nothing, just a placeholder
        else
            # Process has finished (kill -0 failed, meaning PID doesn't exist)
            echo "Process $pid for run $((completed_sims + 1)) finished." # Informative message
            # echo -n "before: ${pids[@]}     "
            # Remove the PID from the array
            pids=( "${pids[@]/$pid}" ) # put spaces where the pid was in the array
            # Filter out empty strings and re-create the array
            # This works for any type of element, including those with spaces.
            local new_pids=()
            for p in "${pids[@]}"; do
                [[ -n "$p" ]] && new_pids+=("$p") # Add only non-empty elements
            done
            pids=("${new_pids[@]}")
            # echo "after: ${pids[@]} for a total of ${#pids[@]}"
            ((completed_sims++))
        fi
    done
}



date | tee -a _processes.txt
# Main loop to launch simulations in batches
while [[ ${current_run} -lt ${NRUNS} ]]; do
    # Check for completed jobs to free up slots
    check_jobs

    # If we have less than NPROCS running, launch a new one
    echo "Completed: $completed_sims/${nruns}  Running: ${#pids[@]} with pids (${pids[@]})"
    if [[ ${#pids[@]} -lt ${NPROCS} ]]; then
        # echo -n "Launching run ${current_run} with random number ${random_numbers[${current_run}]} ... "
        # Launch run in background, capture its PID
        # '$!' captures the PID of the last background command.
        random_number=$(( $(od -An -N4 -tu4 /dev/urandom | tr -d ' ') % RANGERND + MINRND ))
        # echo "EXECUTING ${SCRIPT} -r ${random_number} > _log_${random_number}.txt"
        ${SCRIPT} -r ${random_number} -d ${dir} > _log_${random_number}.txt 2>&1 &
        pids+=($!) # Add pid to array
        echo "run ${current_run} with random_seed= ${random_number} has pid= ($!)" | tee -a _processes.txt
        # echo "and pid $!"
        ((current_run++)) # Increment run counter
    else
        # echo "All cores are full, wait 2 secs before checking again (pids: ${pids[@]})"
        sleep 5 # Wait for 5 second before re-checking for free slots
    fi
done

# Wait for all remaining background jobs to finish
echo "All runs launched. Waiting for remaining ${#pids[@]} processes (${pids[@]}) to finish..."
wait "${pids[@]}" # Wait for all PIDs currently in the array
echo "All runs completed."

# Optional: You can add logic here to check the exit status of each script
# by examining the log files or having the Rscript write status to a separate file.
# For example, you could check for "Error:" in the log files.

echo "Batch processing finished."
