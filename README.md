# Rv0678 (MmpR5) and bedaquiline resistance: do dimer-interface features help?

Undergraduate bioinformatics finalist hackathon project (ISCB RSG Bangladesh Bioinformatics Hackathon 2026, **Topic 2: Tuberculosis drug targets**, team *Clueless Codon*). Work was done within 3 hours, mostly in Google Colab.

## Question
> Do dimer-interface features improve prediction of bedaquiline (BDQ) resistance in *Mycobacterium tuberculosis* Rv0678 missense variants beyond position and stability alone, and can they help prioritise variants of uncertain significance (VUS)?

**Why it matters (Bangladesh):** Bangladesh is a high-TB-burden country that treats MDR/RR-TB with bedaquiline-based regimens. Rv0678 (MmpR5, a 165-aa homodimeric repressor of the MmpS5-MmpL5 efflux pump) is the most frequent route to BDQ resistance in clinical isolates, with clofazimine cross-resistance. Variants occur in drug-naive patients, including Bangladeshi isolates in a multi-country screen (Battaglia 2020). Two variants in our table come from Bangladeshi isolates: M111K (resistant) and R96W (VUS). We do not claim Bangladesh-specific frequencies.

## Methodology

### Part 1: Build the variant table (local, PowerShell)
1. **Download sources** (`scripts/01_download_sources.ps1`): WHO mutation catalogue 3rd ed. (Web Annex C), TB-Profiler `tbdb`, and the primary papers (Battaglia 2020, Villellas 2017, Andries 2014, Hartkoorn 2014, Sonnenkalb 2023).
2. **Parse the WHO annex** (`scripts/02_parse_who3.ps1`): extract all *Rv0678* bedaquiline rows (grade, resistant/susceptible isolate counts).
3. **Build the table** (`scripts/03_build_variant_table.ps1`): keep missense variants only, merge WHO and MIC data, flag conflicts, and write `variant_table.csv` (210 variants: 66 resistant, 5 susceptible, 139 VUS).

```powershell
powershell -ExecutionPolicy Bypass -File scripts/01_download_sources.ps1
powershell -ExecutionPolicy Bypass -File scripts/02_parse_who3.ps1
powershell -ExecutionPolicy Bypass -File scripts/03_build_variant_table.ps1
```

### Part 2: Analysis in Google Colab (`scripts/COLAB_SCRIPTS.txt`)
Open a new Colab notebook, paste each `# %%` cell in order, and upload `variant_table.csv` when asked. Results are saved to Google Drive in `rv0678/`.

4. **Setup (Cell 1):** mount Drive, install libraries, load `variant_table.csv`.
5. **Build analysis labels (Cell 2):** *resistant* (66) vs *benign_proxy* (WHO: 0 resistant and at least 2 susceptible isolates, conflicts excluded; 23) vs *VUS* (121, scored later). The script checks that all wild-type residues match the UniProt I6Y8F7 sequence.
6. **Structure check (Cell 3):** download PDB 4NB5, identify the two true dimers (chains A+B and C+D) from chain contacts, and confirm the numbering matches UniProt (offset 0).
7. **Structural features (Cell 4):** for each residue, compute burial, distance to the interface centre, buried area, inter-chain contacts, and interface distance, averaged over both dimers.
8. **Substitution features (Cell 5):** BLOSUM62, size, hydrophobicity and charge change, and interface × severity terms.
9. **Stability proxy (Cell 6):** ESM-2 35M log-likelihood ratio for each substitution.
10. **Model comparison (Cell 7):** logistic regression for M0 (position), M1 (+ stability) and M2 (+ interface). Cross-validation is 5-fold, grouped by residue, repeated 20 times, with 95% bootstrap CIs. A shuffled-interface control checks for chance gains. VUS are ranked as a follow-up shortlist.
11. **Robustness (Cell 7b):** ESM-only model, stricter benign set (at least 3 susceptible isolates), and the variants from Bangladeshi isolates.
12. **Region overlay (Cell 8a):** exploratory tests for DNA-binding and dimerisation domains (literature numbering shifted by -2 and checked on 9 residues). Not used as model features.
13. **Figures and log (Cell 8b):** AUC bar chart, the 4NB5 dimer with variants mapped, and `analysis_log.json` (versions, parameters, counts, AUCs).

### Outputs
`variants_labelled.csv`, `struct_features_4NB5.csv`, `variants_features_v2.csv`, `variants_with_regions.csv`, `VUS_ranking.csv`, `fig1_auc.png`, `dimerAB.pdb`, `analysis_log.json` (copy these into `outputs/`).


## Result (pilot, null)
65 resistant vs 20 "benign-proxy" variants, grouped 5-fold CV x20, 95% bootstrap CIs.

| Model | AUC [95% CI] |
|---|---|
| M0 position | 0.445 [0.30, 0.61] |
| M1 + stability (ESM-2) | 0.576 [0.43, 0.72] |
| M2 + dimer interface | 0.530 [0.38, 0.68] |
| M2 with shuffled interface (control) | 0.577 (range 0.49 to 0.64) |

M2 minus M1 = -0.046 [-0.105, +0.008]. With a stricter benign set the difference was +0.005 [-0.067, +0.080]. Stability score alone: AUC 0.63 [0.47, 0.78] (weak hint). Exploratory Fisher tests: DNA-binding domain p = 0.12, 4NB5 interface p = 0.41. **No detectable gain from interface features.** This is not proof of no effect.


## Repository Layout

| File / Directory | Purpose |
|---|---|
| `scripts/` | Contains the PowerShell scripts and supporting code documentation. |
| `scripts/01_download_sources.ps1` | Downloads the required data sources. |
| `scripts/02_parse_who3.ps1` | Parses the WHO catalogue (third edition). |
| `scripts/03_build_variant_table.ps1` | Builds the consolidated variant dataset. |
| `scripts/CODING_SCRIPTS.txt` | Contains the Task A PowerShell scripts. |
| `scripts/COLAB_SCRIPTS.txt` | Contains the Google Colab analysis code, including model evaluation, figures, and logging. |
| `outputs/` | Contains the analysis notebook and generated outputs. |
| `outputs/Main_Hackathon.ipynb` | Main Google Colab/Jupyter notebook containing the analysis workflow. |
| `outputs/variant_table.csv` | Consolidated variant dataset. |
| `outputs/figure1_hackathon.png` | First analysis figure. |
| `outputs/figure2_hackathon.png` | Second analysis figure. |
| `README.md` | Project overview, methodology, and reproduction instructions. |

## Variant table 
- **210 variants:** 66 resistant (5 WHO group 1, 38 group 2, 23 MIC-based), 5 susceptible (D15G, L39S, A86T, A101T, M146R; MIC-based), 139 VUS (WHO group 3, including 12 flagged `CONFLICT` where MICs disagree).
- **Rules:** missense only (no frameshift, stop, indel, start-codon or promoter variants). WHO groups 1-2 -> resistant, group 3 -> VUS, unless primary MIC data said otherwise (flagged). One row per variant.
- **Analysis labels (Colab):** benign_proxy = 5 susceptible plus VUS with 0 resistant and at least 2 susceptible WHO isolates, conflicts excluded (23, of which 20 had structure coverage). Stricter run: at least 3 susceptible isolates.

## Data sources and versions
| Source | Version / ID | Used for |
|---|---|---|
| WHO mutation catalogue | 3rd ed. (2026), Web Annex C, ISBN 9789240124653 | grades, resistant/susceptible isolate counts |
| TB-Profiler `tbdb` | master, schema 2.1.0 | cross-check of 2nd ed. (2023) grades |
| Battaglia 2020 | 10.1128/JCM.01304-20 | R96W, M111K (Bangladesh), M146R MICs |
| Villellas 2017 | 10.1093/jac/dkw502 | Table S3 MICs |
| Andries 2014 | 10.1371/journal.pone.0102135 | in vitro and trial isolate MICs |
| Hartkoorn 2014 | 10.1128/AAC.00037-14 | S63R MIC |
| Sonnenkalb 2023 | 10.1016/S2666-5247(23)00002-2 | in vitro mutant MICs |
| UniProt | I6Y8F7 (165-aa sequence used) | sequence |
| RCSB PDB | 4NB5, 1.64 A (Radhakrishnan 2014) | dimer structure |

**Software (as logged, 28 Nov 2026, Colab):** Python 3.13.16, Biotite 2.0.0, scikit-learn 1.6.1, pandas 2.2.3, NumPy 2.4.6, SciPy 1.16.3, Biopython 1.88, transformers 5.22.1, torch 2.14.1, ESM-2 35M (`facebook/esm2_t12_35M_UR50D`). py3Dmol and matplotlib versions were not logged (the script now logs them).

## How to reproduce
```powershell
# Task A (Windows PowerShell)
powershell -ExecutionPolicy Bypass -File scripts/01_download_sources.ps1
powershell -ExecutionPolicy Bypass -File scripts/02_parse_who3.ps1
powershell -ExecutionPolicy Bypass -File scripts/03_build_variant_table.ps1
```
Then open Google Colab, paste each `# %%` cell of `COLAB_SCRIPTS.txt` in order, and upload `variant_table.csv` when asked. Outputs go to Drive `rv0678/`. Expect small numeric differences if library versions differ. The Colab script was assembled from the cells actually run and has not been re-run end to end.

## Limitations
- Benign class is a **proxy** from WHO isolate counts, not measured susceptibility. Only 5 variants have direct susceptible MICs.
- Pilot scale (65 vs 20), wide CIs, results shift with the benign definition. Some resistant labels are in vitro mutants and MIC thresholds differ between studies.
- Apo crystal structure only: no DNA, ligand or dynamics. Structure features depend on position, so they cannot separate substitutions at one residue.
- Stability proxy is a small language model, not a measured or computed ddG. The VUS ranking is unvalidated and is a follow-up shortlist only.
- **Boltz co-folding was attempted but not completed** (install time), so it is not used. AlphaFold and DNA modelling were not run.
- Literature domain ranges use older 167-aa numbering, shifted by -2 (range shift assumed). Domain tests are exploratory and uncorrected.
- The WHO table and Bangladesh policy wording were not independently re-verified. Spot-check before citing.

## Next steps
Co-folding with DNA, ddG and molecular dynamics, a larger MIC-labelled set (e.g. CRyPTIC), and lab tests of top VUS and DNA-binding residues D88/R90.
