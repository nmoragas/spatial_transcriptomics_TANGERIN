#!/bin/bash
#SBATCH --job-name=check_avx
#SBATCH --output=check_avx_%j.out
#SBATCH --nodelist=compute-04
#SBATCH --time=00:02:00

echo "Node: $(hostname)"
lscpu | grep -i avx
