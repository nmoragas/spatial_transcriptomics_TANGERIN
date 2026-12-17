# PIPELINE SPLIT FINAL
## Separació de es areas de captura de la slide de visium segons cordenades determinades a: 
import sys
import os
import tifffile
import cv2

# 1. Recuperació dels paràmetres de text bàsics
ruta_gran         = sys.argv[1]
ruta_petita       = sys.argv[2]
directori_sortida = sys.argv[3]
prefix            = sys.argv[4]

# 2. Assignació directa dels 4 paràmetres indexats per a cada àrea des de la terminal de SLURM
config_arees = {
    "A1": {"x1": int(sys.argv[5]),  "x2": int(sys.argv[6]),  "y1": int(sys.argv[7]),  "y2": int(sys.argv[8])},
    "B1": {"x1": int(sys.argv[9]),  "x2": int(sys.argv[10]), "y1": int(sys.argv[11]), "y2": int(sys.argv[12])},
    "C1": {"x1": int(sys.argv[13]), "x2": int(sys.argv[14]), "y1": int(sys.argv[15]), "y2": int(sys.argv[16])},
    "D1": {"x1": int(sys.argv[17]), "x2": int(sys.argv[18]), "y1": int(sys.argv[19]), "y2": int(sys.argv[20])}
}

os.makedirs(directori_sortida, exist_ok=True)

# Llegim les mides globals de les imatges per calcular el factor d'escala exacte
with tifffile.TiffFile(ruta_gran) as tif:
    alcada_gran, amplada_gran = tif.pages[0].shape[:2]

img_p = cv2.imread(ruta_petita)
alcada_p, amplada_p = img_p.shape[:2]

factor_x = amplada_gran / amplada_p
factor_y = alcada_gran / alcada_p

print("💾 INICIANT SLURM JOB")

with tifffile.TiffFile(ruta_gran) as tif:
    # Generem la matriu virtual mapejada en disc
    imatge_virtual = tif.asarray(out='memmap')
    
    for area, coords in config_arees.items():
        # Pas A: Multipliquem cada coordenada de la vista prèvia per escalar-la a la resolució real de 26 GB
        x1_real = max(0, int(coords["x1"] * factor_x))
        x2_real = min(amplada_gran, int(coords["x2"] * factor_x))
        y1_real = max(0, int(coords["y1"] * factor_y))
        y2_real = min(alcada_gran, int(coords["y2"] * factor_y))
        
        print(f"✂️ Àrea {area} -> Tallant matriu original: X=[{x1_real}:{x2_real}], Y=[{y1_real}:{y2_real}]")
        
        # Pas B: Retallem primer el tros rectangular a partir del fitxer de 26 GB [Y, X]
        tall_area = imatge_virtual[y1_real:y2_real, x1_real:x2_real]
        
        # Pas C: Un cop retallat el tros de forma correcta, apliquem la rotació de 90 graus demanada
        tall_area = cv2.rotate(tall_area, cv2.ROTATE_90_CLOCKWISE)
        
        # Pas D: Guardem el fitxer independent comprimit
        nom_fitxer = f"{prefix}Visium_Area_{area}.tif"
        ruta_final = os.path.join(directori_sortida, nom_fitxer)
        
        print(f"💾 Desant: {ruta_final}")
        tifffile.imwrite(ruta_final, tall_area, compression='zlib')

print("PIPELINE FINALITZAT CORRECTAMENT!")
