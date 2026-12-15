# BASH Drills — Ripetizione Spaziata (Moduli 1–5)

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
6. **Aggiorna la tabella** qui sotto (data, tentativi, confidenza `1-3`, prossima revisione) e salva:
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

## Registro dei Drill (Moduli 1–5)

| Drill | Modulo | Concetti chiave | Ultima pratica | Confidenza (1–3) | Prossima revisione |
|---|---|---|---|---|---|
| `m01_fasta_inspect` | Modulo 1 | `$1`, `grep`, `wc`, header FASTA | — | — | Da fare |
| `m02_metadata_vars` | Modulo 2 | variabili, `$()`, `basename`, `head`, `cut`/`tr` | — | — | Da fare |
| `m03_pipe_filter` | Modulo 3 | pipe `\|`, `grep -i`, `tee`, redirect `>`, `wc -l` | — | — | Da fare |
| `m04_qc_check` | Modulo 4 | `if/elif/else`, `-f`, `-s`, `-lt`, exit code, QC `N` | — | — | Da fare |
| `m05_batch_loop` | Modulo 5 | `for` su `*.fasta`, TSV, contatori `$(( ))` | — | — | Da fare |
| `m05_read_accessions` | Modulo 5 | `while IFS= read -r`, righe vuote, prefissi NCBI | — | — | Da fare |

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
./drills/reset.sh --list             # Elenca tutti i drill
./drills/reset.sh --all              # Inizializza/azzera tutti i drill
./drills/reset.sh m03_pipe_filter    # Azzera un singolo drill
./drills/check.sh m03_pipe_filter    # Linta + testa un singolo drill
./drills/check.sh --all              # Linta + testa tutti i drill
```
