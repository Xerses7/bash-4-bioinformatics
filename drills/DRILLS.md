# BASH Drills — Ripetizione Spaziata (Moduli 1–12)

Questo spazio è pensato per **memorizzare e interiorizzare** comandi, sintassi e pattern BASH scrivendo ogni script **da zero**, senza guardare `learning/`, con verifica automatica (`shellcheck` + `bats`).

---

## Routine giornaliera (10–15 min, identica su Linux, Windows WSL2 e Cloud)

1. **Sincronizza** all'inizio della sessione:
   ```bash
   git pull
   ```
2. **Scegli 1–2 drill** dalla tabella qui sotto (quelli scaduti o con confidenza `1`–`2`).
3. **Azzera il file** per riscriverlo da memoria:
   ```bash
   ./drills/reset.sh m04_qc_check
   ```
4. **Scrivi la soluzione** in `drills/work/<nome_drill>.sh` senza sbirciare `learning/` né `manuale.md`.
5. **Verifica subito** sintassi, best practice e comportamento:
   ```bash
   ./drills/check.sh m04_qc_check
   ```
6. **Aggiorna la tabella** qui sotto (data, confidenza `1-3`, prossima revisione) e salva:
   ```bash
   git add drills/DRILLS.md drills/work/
   git commit -m "practice: drill m04_qc_check"
   git push
   ```

> **Intervalli consigliati di ripetizione spaziata:**
> - Confidenza **1** (bloccato / ho dovuto guardare gli appunti) → ripeti **domani (+1g)**
> - Confidenza **2** (riuscito con qualche esitazione o warning `shellcheck`) → ripeti tra **3 giorni (+3g)**
> - Confidenza **3** (scritto fluido da memoria, `shellcheck` + `bats` verdi al primo colpo) → ripeti tra **7–14 giorni**

---

## Registro dei Drill (Moduli 1–12)

| Drill | Modulo | Concetti chiave | Ultima pratica | Confidenza (1–3) | Prossima revisione |
|---|---|---|---|---|---|
| `m01_fasta_inspect` | [Modulo 1](../learning/module-01-shell-fasta.md) | `"$1"`, `echo`, `grep`, `wc -l <`, header FASTA | — | — | Da fare |
| `m02_metadata_vars` | [Modulo 2](../learning/module-02-variabili-metadati.md) | variabili, `$()`, `basename`, `head`, `cut`/`sed` | — | — | Da fare |
| `m03_pipe_filter` | [Modulo 3](../learning/module-03-io-pipe-filtri.md) | pipe `\|`, `grep -i`, `tee`, redirect `>`, `wc -l` | — | — | Da fare |
| `m04_qc_check` | [Modulo 4](../learning/module-04-condizionali-qc.md) | `if/elif/else`, `-f`, `-s`, `-lt`, `${2:-1}`, exit code, QC `N` | — | — | Da fare |
| `m05_batch_loop` | [Modulo 5](../learning/module-05-loop-batch.md) | `for` su `*.fasta`, TSV, contatori `$(( ))` | — | — | Da fare |
| `m05_read_accessions` | [Modulo 5](../learning/module-05-loop-batch.md) | `while IFS= read -r`, righe vuote, `[[ == NM_* ]]` | — | — | Da fare |
| `m06_fasta_lib` | [Modulo 6](../learning/module-06-funzioni-tools.md) | funzioni, `local`, `return` vs `echo`, `source` | — | — | Da fare |
| `m07_cli_filter` | [Modulo 7](../learning/module-07-script-pipeline.md) | `getopts`, `case`, `shift`, `usage()`, `exec >`, exit `0/1/2` | — | — | Da fare |
| `m08_seq_analysis` | [Modulo 8](../learning/module-08-stringhe-sequenze.md) | `${var^^}`, `${var//-/}`, `${#seq}`, GC%, reverse complement | — | — | Da fare |
| `m09_parse_formats` | [Modulo 9](../learning/module-09-grep-sed-awk-formati.md) | `awk -F'\t'`, `grep -oE`, `sed`, `sort -u`, `comm -12` | — | — | Da fare |
| `m10_safe_pipeline` | [Modulo 10](../learning/module-10-best-practice-pipeline.md) | `set -euo pipefail`, `mktemp -d`, `trap EXIT`, logging | — | — | Da fare |
| `m11_fastq_qc` | [Modulo 11](../learning/module-11-compressi-find-fastq.md) | `find -print0`, `gzip -dc`, FASTQ 4 righe, paired-end QC | — | — | Da fare |
| `m12_bio_extract` | [Modulo 12](../learning/module-12-tool-bio-testing.md) | `command -v`, `samtools faidx`, `bedtools getfasta`, `seqkit` | — | — | Da fare |

---

## Setup rapido su Linux / Windows (WSL2)

Su Windows usa **WSL2 (Ubuntu)** e clona il repo nella home Linux (`~/bash-4-bioinformatics`, non in `/mnt/c/...`). Poi installa gli stessi tool usati nel cloud:

```bash
sudo apt-get update -qq && sudo apt-get install -y --no-install-recommends \
  shellcheck seqkit bc bsdextrautils samtools bedtools bats
```

Per inizializzare tutti i file di lavoro in `drills/work/`:

```bash
./drills/reset.sh --all
```

---

## Comandi utili

```bash
./drills/reset.sh --list             # Elenca tutti i 13 drill (Moduli 1–12)
./drills/reset.sh --all              # Inizializza/azzera tutti i drill
./drills/reset.sh m08_seq_analysis   # Azzera un singolo drill
./drills/check.sh m08_seq_analysis   # Linta + testa un singolo drill
./drills/check.sh --all              # Linta + testa tutti i drill
```
