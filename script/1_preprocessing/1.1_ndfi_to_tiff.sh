bfconvert -bigtiff /mnt/nas-0/typhon/data/tangerine/spatial/Visium-Exp24/Visium-Run24-V13L17-363-Lame2.ndpi V13L17-363-Lame2.ome.tif
bfconvert -bigtiff /mnt/nas-0/typhon/data/tangerine/spatial/Visium-Exp24/Visium-Run24-v13l17362-Lame1.ndpi v13l17362-Lame1.ome.tif 


# prova menys espai. En comptes de 26 Gb tenim 19Gb a valorar
bfconvert -bigtiff -compression LZW \
  /mnt/nas-0/typhon/data/tangerine/spatial/Visium-Exp24/Visium-Run24-v13l17362-Lame1.ndpi output.ome.tif



 ## transformacio tiff a un jpg petit
  module load apps/miniconda3/py3.12
source "$(conda info --base)/etc/profile.d/conda.sh"
conda create -n openslide -c conda-forge openslide-python -y
conda activate openslide

/home/47813243S/.conda/envs/openslide/bin/python -c "import openslide; openslide.OpenSlide('/mnt/nas-0/typhon/data/tangerine/spatial/Visium-Exp24/Visium-Run24-V13L17-363-Lame2.ndpi').get_thumbnail((2000,2000)).save('preview_lame2.jpg')"
/home/47813243S/.conda/envs/openslide/bin/python -c "import openslide; openslide.OpenSlide('/mnt/nas-0/typhon/data/tangerine/spatial/Visium-Exp24/Visium-Run24-v13l17362-Lame1.ndpi').get_thumbnail((2000,2000)).save('preview_lame1.jpg')"