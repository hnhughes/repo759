#!/usr/bin/env zsh

#SBATCH -J task1Slurm
#SBATCH -o task1Slurm-%j.out 
#SBATCH -e task1Slurm-%j.err
#SBATCH -p instruction
#SBATCH -t 0-00:30:00
#SBATCH --mem=16G
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=1
#SBATCH --gpus-per-task=1

module load nvidia/cuda/11.8.0 gcc/.11.3.0_cuda

nvcc task1.cu matmul.cu -Xcompiler -O3 -Xcompiler -Wall -Xptxas -O3 -std c++17 -o task1

for i in {5..14}; do
    n=$((2**i))
    # Lines 3, 6, 9 of task1's output are the times for matmul_1, matmul_2, matmul_3
    echo "$n $(./task1 $n 16 | sed -n '3p;6p;9p' | tr '\n' ' ')"
done
