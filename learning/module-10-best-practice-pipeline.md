# Modulo 10: Best practice e debugging | Pipeline production-ready

## Obiettivo
Scrivere script BASH sicuri, debuggabili e riproducibili usando `set -euo pipefail`, logging strutturato, pulizia automatica con `mktemp` + `trap`, linting con `shellcheck` e trace mode `set -x` — e assemblare una pipeline FASTA completa.

## Prerequisiti
- [Moduli 1–9](module-09-grep-sed-awk-formati.md): fondamenti BASH, funzioni, CLI `getopts`, stringhe/array, `grep`/`sed`/`awk`

---

## Parte 1 — BASH: Best practice e debugging

### `set -euo pipefail` — la riga più importante dei tuoi script

Aggiungi sempre questa riga subito dopo lo shebang:

```bash
#!/usr/bin/env bash
set -euo pipefail
```

| Opzione | Significato |
|---|---|
| `-e` (`errexit`) | Esce immediatamente se un comando restituisce exit code ≠ `0` |
| `-u` (`nounset`) | Tratta le variabili non definite come errori fatali (evita bug da typo come `$inptu`) |
| `-o pipefail` | Una pipeline fallisce se **uno qualsiasi** dei comandi al suo interno fallisce (non solo l'ultimo) |

**Perché `pipefail` è cruciale in bioinformatica:**

```bash
# Senza pipefail: se grep fallisce (file mancante o errore), wc -l stampa 0 e lo script continua!
grep "^>" "$file" | wc -l

# Con pipefail: l'errore di grep si propaga e ferma subito la pipeline
```

**Gestire comandi che possono legittimamente restituire exit code 1 (es. `grep -c` con 0 match):**

```bash
count=$(grep -c "^>" "$file" || true)
```

---

### Logging strutturato (`date` + `tee -a`)

Un sistema di logging centralizzato sostituisce `echo` sparsi con righe datate, filtrabili per livello e salvate sia a schermo (`stderr`) sia in un file di log:

```bash
#!/usr/bin/env bash
set -euo pipefail

LOG_FILE="${LOG_FILE:-pipeline.log}"

log() {
    local level="$1"
    local msg="$2"
    local timestamp
    timestamp=$(date '+%Y-%m-%d %H:%M:%S')
    echo "[$timestamp] [$level] $msg" | tee -a "$LOG_FILE" >&2
}

log_info()  { log "INFO " "$1"; }
log_warn()  { log "WARN " "$1"; }
log_error() { log "ERROR" "$1"; }

log_info "Inizio pipeline"
log_warn "File di input piccolo — risultati limitati"
log_error "File non trovato: $input"
```

- `tee -a "$LOG_FILE" >&2` appende (`-a`) al file di log E invia il messaggio su `stderr`, mantenendo `stdout` pulito per eventuali pipe.

---

### `mktemp` e `trap` — file temporanei sicuri e pulizia automatica

Non creare file temporanei con nomi fissi come `/tmp/temp.txt` (rischio di collisioni se lanci due analisi in parallelo!). Usa sempre `mktemp -d` e affidane la rimozione a `trap`:

```bash
#!/usr/bin/env bash
set -euo pipefail

TMPDIR_WORK=$(mktemp -d)   # crea una directory temporanea unica (es. /tmp/tmp.a8F2k9L1)

cleanup() {
    rm -rf "$TMPDIR_WORK"
}

trap cleanup EXIT   # esegue cleanup() SEMPRE all'uscita (successo, errore o Ctrl+C)
trap 'echo "[ERROR] Interrotto alla riga $LINENO" >&2' ERR
```

| Segnale `trap` | Quando scatta |
|---|---|
| `EXIT` | Sempre alla fine dello script (qualsiasi exit code) |
| `ERR` | Quando un comando fallisce (con `set -e`) |
| `INT` | Quando l'utente preme `Ctrl+C` |
| `TERM` | Quando il processo riceve `kill` (es. timeout su cluster HPC) |

`$LINENO` è una variabile speciale di BASH che contiene il numero della riga corrente — utilissima per individuare subito il punto esatto di un crash.

---

### `shellcheck` — il linter statico per BASH

`shellcheck` analizza i tuoi script **prima** di eseguirli e segnala bug sottili con codici documentati sul wiki (`SCxxxx`):

```bash
shellcheck myscript.sh
```

Esempi tipici che intercetta:

```bash
# SC2086: variabile senza virgolette
for f in $files; do ...          # ❌

# SC2155: local maschera l'exit code di $()
local n=$(grep -c "^>" "$f")     # ❌ → usa: local n; n=$(...)

# SC2064: doppie virgolette in trap espandono la variabile SUBITO, non all'uscita
trap "rm -rf $tmp" EXIT          # ❌
trap 'rm -rf "$tmp"' EXIT        # ✅ (o meglio: trap cleanup EXIT)
```

Nel nostro ambiente (e su Ubuntu/WSL2) è già disponibile: `sudo apt install shellcheck`.

---

### Debugging con `set -x` e `bash -x`

`set -x` (*xtrace*) stampa su `stderr` ogni comando **dopo l'espansione delle variabili**, prima di eseguirlo:

```bash
# Attiva il trace solo intorno a un blocco sospetto:
set -x
./operazione_complessa.sh
set +x

# Oppure lancia l'intero script in debug mode senza modificarlo:
bash -x myscript.sh -i input.fasta
```

---

### Valori di default sicuri con `set -u`

```bash
# Se $1 non è passato o è vuoto, usa "input.fasta"
input="${1:-input.fasta}"

# Se OUTPUT_DIR non è impostata nell'ambiente, usa "./results"
output_dir="${OUTPUT_DIR:-./results}"
```

---

## Parte 2 — Bioinformatica: Pipeline production-ready

### Anatomia di una pipeline bioinformatica

```text
Input FASTA
    ↓
[1] Validazione input (esistenza, permessi, formato)
    ↓
[2] QC iniziale (conteggio minimo sequenze, file vuoti)
    ↓
[3] Filtraggio (soglia di lunghezza in bp)
    ↓
[4] Analisi (statistiche, GC content)
    ↓
[5] Report strutturato (TSV + TXT + pipeline.log riproducibile)
```

### `fasta_pipeline.sh` — pipeline completa

```bash
#!/usr/bin/env bash
set -euo pipefail

# ─── Configurazione ───────────────────────────────────────────

VERSION="1.0.0"
SCRIPT_NAME=$(basename "$0")

INPUT=""
OUTPUT_DIR="./pipeline_output"
MIN_LEN=100
MIN_SEQ=1
VERBOSE=false
LOG_FILE=""

# ─── Funzioni di logging ──────────────────────────────────────

log() {
    local level="$1" msg="$2"
    local ts
    ts=$(date '+%Y-%m-%d %H:%M:%S')
    local line="[$ts] [$level] $msg"
    echo "$line" >&2
    if [ -n "$LOG_FILE" ]; then
        echo "$line" >> "$LOG_FILE"
    fi
}

log_info()  { log "INFO " "$1"; }
log_warn()  { log "WARN " "$1"; }
log_error() { log "ERROR" "$1"; }

# ─── Pulizia ──────────────────────────────────────────────────

TMPDIR_PIPELINE=""
cleanup() {
    if [ -n "$TMPDIR_PIPELINE" ] && [ -d "$TMPDIR_PIPELINE" ]; then
        rm -rf "$TMPDIR_PIPELINE"
    fi
}
trap cleanup EXIT
trap 'log_error "Errore alla riga $LINENO. Uscita."; exit 1' ERR

# ─── Uso ──────────────────────────────────────────────────────

usage() {
    cat << EOF
Uso: $SCRIPT_NAME [OPZIONI] -i <input.fasta>

Pipeline FASTA: QC → filtraggio → analisi → report.

Opzioni:
  -i FILE   file FASTA di input (obbligatorio)
  -o DIR    directory di output (default: $OUTPUT_DIR)
  -m NUM    lunghezza minima sequenza in bp (default: $MIN_LEN)
  -n NUM    numero minimo di sequenze richieste (default: $MIN_SEQ)
  -l FILE   file di log (default: <output_dir>/pipeline.log)
  -v        verbose (stampa anche il report su stderr)
  -h        mostra questo aiuto

Esempio:
  $SCRIPT_NAME -i genoma.fasta -o results/ -m 500 -v
EOF
}

# ─── Parsing opzioni ──────────────────────────────────────────

while getopts "i:o:m:n:l:vh" opt; do
    case "$opt" in
        i) INPUT="$OPTARG" ;;
        o) OUTPUT_DIR="$OPTARG" ;;
        m) MIN_LEN="$OPTARG" ;;
        n) MIN_SEQ="$OPTARG" ;;
        l) LOG_FILE="$OPTARG" ;;
        v) VERBOSE=true ;;
        h) usage; exit 0 ;;
        ?) usage >&2; exit 2 ;;
    esac
done

# ─── Validazione input ────────────────────────────────────────

if [ -z "$INPUT" ]; then
    log_error "File di input obbligatorio (-i)"
    usage >&2
    exit 2
fi

if [ ! -f "$INPUT" ]; then
    log_error "File non trovato: $INPUT"
    exit 1
fi

if ! grep -q "^>" "$INPUT"; then
    log_error "Il file non sembra un FASTA valido (nessun header trovato): $INPUT"
    exit 1
fi

# ─── Setup e tracciabilità ────────────────────────────────────

mkdir -p "$OUTPUT_DIR"
LOG_FILE="${LOG_FILE:-$OUTPUT_DIR/pipeline.log}"
TMPDIR_PIPELINE=$(mktemp -d)

log_info "=== Pipeline FASTA v$VERSION ==="
log_info "bash: $(bash --version | head -n 1)"
if git rev-parse --is-inside-work-tree &>/dev/null; then
    log_info "git commit: $(git rev-parse --short HEAD)"
fi
log_info "Parametri: INPUT=$INPUT OUTPUT_DIR=$OUTPUT_DIR MIN_LEN=$MIN_LEN MIN_SEQ=$MIN_SEQ"

# ─── Step 1: QC iniziale ──────────────────────────────────────

n_totale=$(grep -c "^>" "$INPUT")
log_info "Step 1 (QC): sequenze totali = $n_totale"

if [ "$n_totale" -lt "$MIN_SEQ" ]; then
    log_error "Troppo poche sequenze: $n_totale (minimo: $MIN_SEQ)"
    exit 1
fi

# ─── Step 2: Filtraggio per lunghezza ─────────────────────────

log_info "Step 2 (Filtraggio): lunghezza >= ${MIN_LEN} bp"

filtered="$TMPDIR_PIPELINE/filtered.fasta"
: > "$filtered"
n_passate=0
header=""
seq=""

while IFS= read -r riga; do
    if [[ "$riga" == ">"* ]]; then
        if [ -n "$header" ] && [ "${#seq}" -ge "$MIN_LEN" ]; then
            printf "%s\n%s\n" "$header" "$seq" >> "$filtered"
            n_passate=$(( n_passate + 1 ))
        fi
        header="$riga"
        seq=""
    else
        seq+="$riga"
    fi
done < "$INPUT"

if [ -n "$header" ] && [ "${#seq}" -ge "$MIN_LEN" ]; then
    printf "%s\n%s\n" "$header" "$seq" >> "$filtered"
    n_passate=$(( n_passate + 1 ))
fi

n_filtrate=$(( n_totale - n_passate ))
log_info "Sequenze passate: $n_passate / $n_totale (filtrate: $n_filtrate)"

if [ "$n_passate" -eq 0 ]; then
    log_error "Nessuna sequenza supera la lunghezza minima di ${MIN_LEN} bp"
    exit 1
fi

cp "$filtered" "$OUTPUT_DIR/filtered.fasta"

# ─── Step 3: Analisi statistiche ──────────────────────────────

log_info "Step 3 (Statistiche)"

stats_file="$OUTPUT_DIR/stats.tsv"
{
    printf "Metrica\tValore\n"
    printf "Sequenze_input\t%s\n" "$n_totale"
    printf "Sequenze_filtrate_lunghezza\t%s\n" "$n_filtrate"
    printf "Sequenze_output\t%s\n" "$n_passate"
} > "$stats_file"

gc_count=$(grep -v "^>" "$OUTPUT_DIR/filtered.fasta" | tr -d '[:space:]' | { grep -oE '[GCgc]' || true; } | wc -l)
tot_bp=$(grep -v "^>" "$OUTPUT_DIR/filtered.fasta" | tr -d '[:space:]' | wc -c)
gc_pct=$(awk -v gc="$gc_count" -v tot="$tot_bp" 'BEGIN { if (tot > 0) printf "%.1f", gc/tot*100; else print "0.0" }')

printf "Basi_totali_bp\t%s\n" "$tot_bp" >> "$stats_file"
printf "GC_content_pct\t%s\n" "$gc_pct" >> "$stats_file"
log_info "Basi totali: ${tot_bp} bp, GC content: ${gc_pct}%"

# ─── Step 4: Report finale ────────────────────────────────────

report="$OUTPUT_DIR/report.txt"
cat > "$report" << EOF
=== REPORT PIPELINE FASTA ===
Data:              $(date '+%Y-%m-%d %H:%M:%S')
Input:             $INPUT
Output:            $OUTPUT_DIR

--- QC e Filtraggio ---
Sequenze input:    $n_totale
Filtrate (length): $n_filtrate
Sequenze output:   $n_passate
Parametro usato:   lunghezza >= ${MIN_LEN} bp

--- Statistiche sequenze output ---
Basi totali:       ${tot_bp} bp
GC content:        ${gc_pct}%
EOF

log_info "=== Pipeline completata ==="
if [ "$VERBOSE" = true ]; then
    cat "$report" >&2
fi

exit 0
```

---

## Riferimento rapido dei comandi

| Comando / Costrutto | Flag / Sintassi usata | Cosa fa | Documentazione ufficiale |
|---|---|---|---|
| `set` | `-e` (errexit), `-u` (nounset), `-o pipefail`, `-x` / `+x` (trace) | Configura modalità di sicurezza e debug della shell | [GNU Bash — The `set` Builtin](https://www.gnu.org/software/bash/manual/html_node/The-Set-Builtin.html) |
| `trap` | `trap cleanup EXIT`, `trap '...' ERR` | Registra comandi da eseguire su uscita o segnali | [GNU Bash — `trap`](https://www.gnu.org/software/bash/manual/html_node/Bourne-Shell-Builtins.html#index-trap) |
| `mktemp` | `-d` (crea directory temporanea unica) | Crea file o cartelle temporanee senza collisioni | [GNU Coreutils — `mktemp`](https://www.gnu.org/software/coreutils/manual/html_node/mktemp-invocation.html) |
| `tee` | `-a` (appende al file di log) | Scrive log sia nel file sia su `stderr` | [GNU Coreutils — `tee`](https://www.gnu.org/software/coreutils/manual/html_node/tee-invocation.html) |
| `${var:-default}` | Parameter expansion | Valore di fallback sicuro con `set -u` | [GNU Bash — Default Values](https://www.gnu.org/software/bash/manual/html_node/Shell-Parameter-Expansion.html) |
| `$LINENO` | Variabile speciale BASH | Numero di riga corrente dello script (utile nei `trap ERR`) | [GNU Bash — Bash Variables](https://www.gnu.org/software/bash/manual/html_node/Bash-Variables.html) |
| `shellcheck` | `shellcheck script.sh` | Analizzatore statico per bug e cattive pratiche BASH | [ShellCheck Wiki](https://www.shellcheck.net/wiki/) |
| `bash -x` | `-x` (xtrace), `-n` (syntax check senza eseguire!) | Esegue in modalità trace o verifica solo la sintassi | [GNU Bash — Invoking Bash](https://www.gnu.org/software/bash/manual/html_node/Invoking-Bash.html) |
| `git rev-parse` | `--is-inside-work-tree`, `--short HEAD` | Registra il commit esatto nei log per riproducibilità | [Git — `git-rev-parse`](https://git-scm.com/docs/git-rev-parse) |

---

## Esercizi rapidi (in lezione)

1. **Dimostra `set -euo pipefail` dal vivo:** scrivi un mini-script di 4 righe che (a) legge una variabile non definita `$variabile_typo` e (b) fa `grep "xyz" /etc/hosts | wc -l`. Eseguilo prima senza `set -euo pipefail` e poi con `set -euo pipefail`, osservando la differenza.
2. **`mktemp -d` + `trap cleanup EXIT`:** scrivi uno script che crea `tmp=$(mktemp -d)`, stampa il percorso di `"$tmp"`, ci scrive dentro `test.txt`, e poi fallisce intenzionalmente (`false`). Verifica con `ls "$tmp"` che la cartella sia stata comunque cancellata dal `trap EXIT`!
3. **Caccia ai warning con `shellcheck`:** lancia `shellcheck` su uno dei tuoi vecchi script in `modulo1/` o `learning/exercises/`, leggi il codice `SCxxxx` che ti propone, e consulta la pagina corrispondente su `https://www.shellcheck.net/wiki/SCxxxx`.
4. **Syntax check senza eseguire (`bash -n`):** prova `bash -n` su uno script valido e poi su uno a cui hai tolto un `fi` o un `done`. `bash -n` controlla la sintassi senza lanciare nessun comando!

<details>
<summary>Suggerimenti per gli esercizi rapidi</summary>

- **1:** con `set -u`, `$variabile_typo` ferma subito lo script con `unbound variable`; con `pipefail`, `grep` che non trova `"xyz"` (exit 1) fa fallire la pipe a meno che tu non scriva `{ grep "xyz" /etc/hosts || true; } | wc -l`.
- **2:** definisci `cleanup() { rm -rf "$tmp"; }` e registra `trap cleanup EXIT` **subito dopo** `tmp=$(mktemp -d)`.
- **4:** `bash -n` è perfetto da eseguire prima di lanciare uno script lungo su dati reali.

</details>

---

## Key Takeaways

**BASH:**
- `set -euo pipefail` — obbligatorio in ogni script serio (`-e` errori, `-u` variabili non definite, `pipefail` errori nelle pipe)
- `mktemp -d` + `trap cleanup EXIT` — pulizia garantita dei file temporanei anche in caso di crash o `Ctrl+C`
- Logging con timestamp e livelli (`INFO`/`WARN`/`ERROR`) su `stderr` + file di log
- `shellcheck` + `bash -n` + `bash -x` — la cassetta degli attrezzi completa per linting e debugging

**Bioinformatica:**
- Una pipeline production-ready segue sempre: validazione → QC → filtraggio → analisi → report
- Registrare versioni dei tool, parametri e `git rev-parse --short HEAD` nel log rende pubblicabile e riproducibile l'analisi
- Output strutturati (TSV per i dati, TXT per i sommari) facilitano l'integrazione in Snakemake, Nextflow e report R/Python

---

## Documentazione e approfondimenti

- [GNU Bash Reference Manual — The `set` Builtin](https://www.gnu.org/software/bash/manual/html_node/The-Set-Builtin.html)
- [ShellCheck Wiki — Indice completo delle regole](https://www.shellcheck.net/wiki/)
- [Unofficial Bash Strict Mode (Aaron Maxwell)](http://redsymbol.net/articles/unofficial-bash-strict-mode/)
- [Google Shell Style Guide](https://google.github.io/styleguide/shellguide.html)
- Nel terminale: `help set`, `help trap`, `man mktemp`, `man shellcheck`

---

## Prossimo passo
→ Allenati a memoria con il drill: `./drills/check.sh m10_safe_pipeline` (vedi [drills/DRILLS.md](../drills/DRILLS.md))
→ Completa l'esercizio completo: [exercises/ex-10-best-practice-pipeline.md](exercises/ex-10-best-practice-pipeline.md)
→ Poi vai a: [module-11-compressi-find-fastq.md](module-11-compressi-find-fastq.md)
