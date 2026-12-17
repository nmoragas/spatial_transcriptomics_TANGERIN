#!/bin/bash
#SBATCH --job-name=visium_crop
#SBATCH --output=slurm_crop_%j.log
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=4
#SBATCH --mem=32G



source ~/miniconda3/etc/profile.d/conda.sh
conda activate el_teu_entorn_de_visium

python 1.2_split_capture.py "../../results/1_preprocessing/1_tiff_images/V13L17-362-Lame1.ome.tif" "../../results/1_preprocessing/1_tiff_images/preview_lame1.jpg" "prova" "V13L17-362-Lame1_" \
                       60 480 0 400 \
                       520 940 0 400 \
                       990 1410 0 400 \
                       1450 1870 0 400
