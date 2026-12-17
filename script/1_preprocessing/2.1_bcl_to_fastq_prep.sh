# converssó bcl a fastq


# Demultiplexing Visium data with BCL Convert requires the correct specification of the sample sheet and command line options.



# 1 - descarregar el programa
## https://support.illumina.com/sequencing/sequencing_software/bcl-convert/downloads.html
## s'ha de descarregar a la web ja que es necessari usuari



# 2 instalar
mkdir -p ~/bcl-convert
rpm2cpio bcl-convert-4.5.4-2.el8.x86_64.rpm | (cd bcl_convert && cpio -idmv)

# 3 comprovem que funcions:
find bcl_convert/ -iname "bcl-convert" -type f
~/software/bcl-convert/usr/bin/bcl-convert --version
programs/bcl_convert/usr/bin/bcl-convert --version  # bcl-convert Version 4.5.4



# 4 preparacció de la sample_sheet:
## 1r descarregar: Dual Index Kit
## veure: https://www.10xgenomics.com/support/software/space-ranger/latest/analysis/inputs/fastqs-demultiplexing-with-illumina-software
## Guardem a ref:
wget https://cdn.10xgenomics.com/raw/upload/v1655155124/support/in-line%20documents/Dual_Index_Kit_TS_Set_A.csv
