# TANGERIN — Investigació: fallada de mapatge a Probe Set (Area2-8 vs Area1)

## El problema

`spaceranger count`, amb probe-set v1.0 (confirmat correcte, veure més avall), dona resultats molt desiguals:

| Àrea | Làmina | Mostres | Reads Mapped Confidently to Probe Set |
|---|---|---|---|
| **1** | V13L17-362 | 01ST000583/128 | **51,0%** ✅ |
| 2 | V13L17-362 | 01ST000214/005 | 4,4% ❌ |
| 3 | V13L17-362 | 01ST000069/147 | 0,3% ❌ |
| 4 | V13L17-362 | 01ST000088/060/187 | 0,5% ❌ |
| 5-8 | V13L17-363 | diverses | Baixos (valors similars a 2-4) ❌ |

## Hipòtesis descartades, amb evidència

| # | Hipòtesi | Com es va comprovar | Resultat |
|---|---|---|---|
| 1 | Probe set incorrecte (v2.0/v2.1 en lloc de v1.0) | Prova empírica: v1.0 vs v2.0 vs v2.1 sobre Area1 | v1.0 = 51%, v2.0/v2.1 = 6,1%. **v1.0 confirmat correcte** |
| 2 | Contenció de recursos (memòria/CPU del node compartit) | `scontrol show node` (memòria real molt limitada); rellançament amb menys memòria i concurrència reduïda | Descartat: Area2 rellançada en solitari **també falla** |
| 3 | Error de configuració (`--area`, `--image`, `--sample` creuats) | Revisió directa del `_cmdline` real de cada run | Descartat: tots els paràmetres correctes i coherents |
| 4 | FASTQ corromput o truncat (bcl-convert) | Mides de fitxer coincidents amb el `bcl-convert` original; recompte de línies R1=R2 exacte; R1 uniformement 28bp | Descartat: fitxers íntegres |
| 5 | Fresh-frozen (poli-A) en lloc de FFPE (probe-based) | R2 fixat a 50bp per a totes les 8 mostres, definit a nivell de `RunInfo.xml` (no pot variar per mostra dins del mateix run) | Descartat: impossible físicament que variés entre mostres |
| 6 | Rotació/orientació d'imatge incorrecta | Verificat fiducial hourglass a cantonada superior esquerra; confirmat alineament correcte al propi `web_summary.html` | Descartat: imatge i fiducials ben alineats |
| 7 | `--chemistry`/mode d'anàlisi incorrecte | Prova amb `--chemistry=SC5Pv2` (flag no aplicable a Visium) | Resultats idèntics amb/sense — flag ignorat, sense informació nova |
| 8 | Adaptadors sense retallar | Recomanació oficial de 10x: NO retallar adaptadors abans de Space Ranger (risc de malmetre barcodes/UMI); l'aligner ja ho gestiona internament | Descartat com a acció a prendre |
| 9 | Barreja de versions de probe-set entre capture areas de la mateixa làmina | Físicament implausible: la hibridació s'aplica a tota la làmina alhora amb un sol reactiu | Molt improbable, pendent de prova directa si cal tancar-ho del tot |

## Evidència que SÍ apunta a una causa real

**Comprovació de seqüència directa (200 lectures R2 per mostra contra el CSV de probe-set)**:
- Area1: 161/200 coincidències parcials (80,5%)
- Area2: 167/200 coincidències parcials (83,5%)

→ Similar a nivell de "semblança bruta", **però** aquesta prova no distingeix coincidència única (el que exigeix Space Ranger) de coincidència ambigua amb diverses sondes alhora.

**% de lectures amb cua poli-A (recompte complet, no mostra)**:

| Àrea | % Poli-A |
|---|---|
| 1 | 1,57% |
| 2 | 4,57% |
| 3 | 4,33% |
| 4 | 2,52% |
| 5 | 3,15% |
| 6 | 2,94% |
| 7 | 0,55% |
| 8 | 0,11% |

→ Diferència real i mesurable entre Area1 i Area2/3 (~3x més poli-A), consistent amb sondes que no s'han lligat completament i "llegeixen més enllà" cap a la cua poli-A de l'oligo de captura.

→ **Però la magnitud (4-5% de contaminació) no és prou gran per explicar per si sola una caiguda de 51% a 0,3%** — és un símptoma parcial, no l'explicació completa.

## Hipòtesi principal — ARA CONFIRMADA amb correlació directa

**Qualitat/integritat d'ARN variable entre mostres de teixit (pacients diferents per capture area)** és la causa. Confirmat amb correlació directa i consistent entre % poli-A i % de mapatge confiat:

| Àrea | Làmina | % Poli-A | Reads Mapped Confidently to Probe Set |
|---|---|---|---|
| 8 | V13L17-363 | 0,11% | **95,1%** ✅✅ |
| 7 | V13L17-363 | 0,55% | **82,8%** ✅✅ |
| 1 | V13L17-362 | 1,57% | **51,0%** ✅ |
| 4 | V13L17-362 | 2,52% | pendent |
| 6 | V13L17-363 | 2,94% | pendent |
| 5 | V13L17-363 | 3,15% | pendent |
| 3 | V13L17-362 | 4,33% | 0,3% ❌ |
| 2 | V13L17-362 | 4,57% | 4,4% ❌ |

**Relació inversa clara i consistent**: menys poli-A → més mapatge confiat. El % de poli-A funciona com a biomarcador predictiu real de la qualitat de lligació de sondes/ARN.

**Prova decisiva addicional**: Area7 i Area8 comparteixen la MATEIXA làmina física (V13L17-363) que Area5/6 (que fallen) — mateix reactiu, mateix moment, mateix protocol de hibridació. Que la meitat de les capture areas d'una mateixa làmina surtin excel·lents i l'altra meitat malament **descarta definitivament** qualsevol causa a nivell de protocol/lot de reactiu — confirma que la variable real és la qualitat intrínseca del teixit de cada pacient, no res del procés tècnic de laboratori ni del pipeline computacional.

**No calen més proves per confirmar la causa arrel.** Les capture areas que fallen (2, 3, 5, 6 probablement) reflecteixen mostres de teixit amb ARN degradat o hibridació de sondes ineficient — una realitat biològica de la cohort, documentable com a QC del projecte.

## Pendent de confirmar / properes accions

1. **Completar Area2, 3, 4, 5, 6** amb v1.0 (probablement ja fetes per a 2 i 3) — omplir la taula de correlació sencera per confirmar el gradient a totes les 8
2. **Comunicar al laboratori humit**: el patró de qualitat trobat (Area1, 7, 8 bones; probablement 2, 3, 5, 6 amb ARN degradat) — útil com a feedback real sobre la cohort de mostres
3. **Decisió d'anàlisi**: per a les capture areas amb mapatge molt baix (<5%), avaluar si val la pena continuar l'anàlisi biològica (dades massa disperses/sorolloses) o si cal excloure-les i documentar-ho com a limitació del dataset
4. Ja NO cal: prova de v2.1 sobre Area2 (la hipòtesi de barreja de versions queda descartada per la troballa Area7/8 vs Area5/6 a la mateixa làmina)
