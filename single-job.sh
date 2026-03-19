#!/bin/bash

Rexe='Rscript --vanilla'

USAGE="$0 -r rnd -d results-dir"
while getopts r:d: c
do
  case $c in
  r)  rnd=$OPTARG;
      if [ ${rnd} -lt 1 ]
      then
          echo "give me the random number"
          exit;
      fi
      ;;
  d)  dir=$OPTARG;
      if [ -z ${dir} ]
      then
          echo "give me the results' dir"
          exit;
      fi
      ;;

  \?) echo $USAGE
      exit 2;;
  esac
done

shift `expr $OPTIND - 1`
if [ $OPTIND -lt 4 ]
then
   echo $USAGE
   exit 1;
fi

echo "executing generate.R + formula.R + dynamics.R with random seed: ${rnd}"
${Rexe} generate.R  ${rnd}               _mat                &&  \
${Rexe} formula.R   _mat_${rnd}.out      _formula_${rnd}.out &&  \
(${Rexe} dynamics.R  _formula_${rnd}.out  _dynamics_fp_${rnd}.out _dynamics_lc_${rnd}.out _dynamics_fdata_${rnd}.out)

chmod 644 _*
echo "moving results in ${dir}"
mv _mat_${rnd}.out _log_${rnd}.txt _formula_${rnd}.out _dynamics*_${rnd}.out    ${dir}
