# Modulo 7: Script robusti | Pipeline da riga di comando

## Obiettivo
Scrivere script BASH con un'interfaccia CLI professionale — shebang portabile, opzioni con `getopts` e `case`, `usage()`, `exec` per redirect pulito e exit code convenzionali — come i tool bioinformatici reali.

## Prerequisiti
- [Moduli 1–6](module-06-funzioni-tools.md): comandi base, variabili, I/O, condizionali, loop, funzioni

---

## Parte 1 — BASH: Script robusti

### Lo shebang portabile

La prima riga di ogni script dovrebbe essere:

```bash
#!/usr/bin/env bash
```

`/usr/bin/env bash` cerca `bash` nel `PATH` dell'utente invece di fissare `/bin/bash`, rendendo lo script portabile su Linux, WSL2, macOS (Homebrew) e ambienti conda/HPC.

### Argomenti posizionali

Quando esegui `./myscript.sh input.fasta output.txt 10`:

| Variabile | Valore |
|---|---|
| `$0` | `./myscript.sh` (nome con cui è invocato lo script) |
| `$1` | `input.fasta` |
| `$2` | `output.txt` |
| `$3` | `10` |
| `$#` | `3` (numero di argomenti) |
| `$@` | tutti gli argomenti come elementi separati (usare `"$@"`) |

**Validare gli argomenti obbligatori:**

```bash
#!/usr/bin/env bash

if [ "$#" -lt 2 ]; then
    echo "Uso: $(basename "$0") <input.fasta> <output.txt>" >&2
    exit 2
fi

input="$1"
output="$2"
```

---

### Messaggi di uso (`usage`) e Heredoc (`<< EOF`)

Ogni script professionale espone una funzione `usage()`. Usando un **heredoc** (`cat << EOF ... EOF`) puoi scrivere messaggi multi-riga puliti senza ripetere `echo`:

```bash
usage() {
    cat << EOF
Uso: $(basename "$0") [OPZIONI] <input.fasta>

Filtra le sequenze di un file FASTA per lunghezza minima.

Opzioni:
  -o FILE     file di output (default: stdout)
  -m NUM      lunghezza minima in bp (default: 100)
  -h          mostra questo aiuto

Esempio:
  $(basename "$0") -m 200 -o filtrate.fasta sequenze.fasta
EOF
}
```

---

### `case ... esac` e `getopts` — parsing delle opzioni

`case` confronta un valore contro più pattern (molto più leggibile di una catena di `elif`), mentre `getopts` è il built-in BASH standard per parsare flag Unix (`-o FILE`, `-m 200`, `-v`, `-h`):

```bash
#!/usr/bin/env bash

output=""
min_len=100

while getopts "o:m:h" opt; do
    case "$opt" in
        o) output="$OPTARG" ;;
        m) min_len="$OPTARG" ;;
        h) usage; exit 0 ;;
        ?) usage >&2; exit 2 ;;
    esac
done

shift $(( OPTIND - 1 ))   # rimuove le opzioni già parsate, lasciando gli argomenti posizionali
```

**Come funziona ogni elemento:**
- `"o:m:h"` — i due punti `:` dopo una lettera significano che quel flag **richiede un argomento** (`-o FILE`, `-m NUM`); `h` senza `:` è un flag booleano (`-h`)
- `$OPTARG` — contiene il valore passato all'opzione corrente
- `$OPTIND` — indice del prossimo argomento da leggere
- `shift $(( OPTIND - 1 ))` — fa scorrere i parametri posizionali così dopo il loop `$1` è il primo argomento **non-opzione** (es. `<input.fasta>`)
- `;;` — chiude ogni ramo del `case`

Dopo `shift`, validi gli argomenti posizionali (usando `${1:-}` per essere sicuri anche con `set -u`):

```bash
input_file="${1:-}"
if [ -z "$input_file" ]; then
    echo "Errore: file di input mancante" >&2
    usage >&2
    exit 2
fi
```

---

### Exit code convenzionali

Ogni comando restituisce un codice di uscita (`$?`):

| Exit code | Significato convenzionale |
|---|---|
| `0` | Successo |
| `1` | Errore generico / errore sui dati o I/O |
| `2` | Uso scorretto della CLI (flag sconosciuti, argomenti mancanti) |
| `126` | File trovato ma non eseguibile (permessi) |
| `127` | Comando non trovato nel `PATH` |

Forma idiomatica per testare un comando senza leggere manualmente `$?`:

```bash
if ! grep -q "^>" "$file"; then
    echo "Errore: nessun header FASTA trovato in $file" >&2
    exit 1
fi
```

---

### Redirect globale con `exec > "$output"`

Quando uno script ha un'opzione opzionale `-o FILE` (default: `stdout`), invece di scrivere `if [ -n "$output" ]` su ogni `echo`, puoi reindirizzare lo `stdout` dell'intero script una sola volta con `exec`:

```bash
if [ -n "$output" ]; then
    exec > "$output"
fi
# Da qui in poi, tutti gli echo/printf su stdout vanno automaticamente in "$output"!
# I messaggi su stderr (>&2) restano comunque visibili sul terminale.
```

---

## Parte 2 — Bioinformatica: Pipeline da riga di comando

### Perché un'interfaccia CLI professionale?

Tool come `samtools`, `bedtools` e `seqkit` condividono le stesse convenzioni: flag chiari, `usage` su `-h`, dati su `stdout`, diagnostica su `stderr`, exit code precisi. È ciò che rende possibile **comporre tool in pipeline**:

```bash
./fasta_filter.sh -m 200 input.fasta | ./fasta_stats.sh -o report.tsv
```

Se uno script mescola log su `stdout` o esce con `0` dopo un errore, corrompe silenziosamente lo stadio successivo della pipeline.

### Esempio completo: `fasta_filter.sh`

```bash
#!/usr/bin/env bash
# fasta_filter.sh — filtra sequenze FASTA per lunghezza minima

usage() {
    cat << EOF
Uso: $(basename "$0") [OPZIONI] <input.fasta>

Filtra le sequenze più corte di una soglia minima.

Opzioni:
  -m NUM   lunghezza minima in bp (default: 100)
  -o FILE  file di output (default: stdout)
  -v       verbose: mostra statistiche di filtraggio su stderr
  -h       mostra questo aiuto

Esempio:
  $(basename "$0") -m 500 -o long_seqs.fasta genome.fasta
EOF
}

min_len=100
output=""
verbose=false

while getopts "m:o:vh" opt; do
    case "$opt" in
        m) min_len="$OPTARG" ;;
        o) output="$OPTARG" ;;
        v) verbose=true ;;
        h) usage; exit 0 ;;
        ?) usage >&2; exit 2 ;;
    esac
done
shift $(( OPTIND - 1 ))

input="${1:-}"
if [ -z "$input" ]; then
    echo "Errore: file di input mancante" >&2
    usage >&2
    exit 2
fi
if [ ! -f "$input" ]; then
    echo "Errore: file non trovato: $input" >&2
    exit 1
fi

# Redirect dello stdout verso file se -o è stato specificato
if [ -n "$output" ]; then
    exec > "$output"
fi

# Filtraggio FASTA multi-riga
totale=0
passate=0
seq=""
header=""

while IFS= read -r riga; do
    if [[ "$riga" == ">"* ]]; then
        if [ -n "$header" ]; then
            totale=$(( totale + 1 ))
            if [ "${#seq}" -ge "$min_len" ]; then
                echo "$header"
                echo "$seq"
                passate=$(( passate + 1 ))
            fi
        fi
        header="$riga"
        seq=""
    else
        seq+="$riga"
    fi
done < "$input"

# Non dimenticare l'ultima sequenza!
if [ -n "$header" ]; then
    totale=$(( totale + 1 ))
    if [ "${#seq}" -ge "$min_len" ]; then
        echo "$header"
        echo "$seq"
        passate=$(( passate + 1 ))
    fi
fi

if [ "$verbose" = true ]; then
    echo "Sequenze totali:   $totale" >&2
    echo "Sequenze passate:  $passate" >&2
    echo "Sequenze filtrate: $(( totale - passate ))" >&2
fi

exit 0
```

### Comporlo in pipeline

```bash
# Uso diretto con verbose su stderr e dati su file
./fasta_filter.sh -m 300 -v -o filtrate.fasta genoma.fasta

# In una pipe (stdout passa a grep, mentre -v resta leggibile su stderr)
./fasta_filter.sh -m 300 -v genoma.fasta | grep -c "^>"

# Controllare l'esito in una pipeline sequenziale
if ! ./fasta_filter.sh -m 300 input.fasta > output.fasta; then
    echo "Filtraggio fallito. Pipeline interrotta." >&2
    exit 1
fi
```

---

## Riferimento rapido dei comandi

| Comando / Costrutto | Flag / Sintassi usata | Cosa fa | Documentazione ufficiale |
|---|---|---|---|
| `#!/usr/bin/env bash` | — | Shebang portabile che individua `bash` nel `PATH` | [GNU Coreutils — `env`](https://www.gnu.org/software/coreutils/manual/html_node/env-invocation.html) |
| `getopts` | `while getopts "m:o:vh" opt` | Parsa opzioni brevi CLI, popolando `$opt`, `$OPTARG` e `$OPTIND` | [GNU Bash — `getopts`](https://www.gnu.org/software/bash/manual/html_node/Bourne-Shell-Builtins.html#index-getopts) |
| `case ... in ... esac` | `pattern) cmd ;;` | Diramazione multipla basata su pattern matching | [GNU Bash — `case`](https://www.gnu.org/software/bash/manual/html_node/Conditional-Constructs.html#index-case) |
| `shift` | `shift $(( OPTIND - 1 ))` | Scarta i primi N parametri posizionali spostando `$1`, `$2`... | [GNU Bash — `shift`](https://www.gnu.org/software/bash/manual/html_node/Bourne-Shell-Builtins.html#index-shift) |
| `cat << EOF` | Heredoc | Invia un blocco di testo multi-riga su `stdin` | [GNU Bash — Here Documents](https://www.gnu.org/software/bash/manual/html_node/Redirections.html#Here-Documents) |
| `exec` | `exec > "$output"` | Applica permanentemente un redirect alla shell corrente | [GNU Bash — `exec`](https://www.gnu.org/software/bash/manual/html_node/Bourne-Shell-Builtins.html#index-exec) |
| `${#seq}` | Parameter expansion | Restituisce la lunghezza in caratteri di una variabile (Modulo 8) | [GNU Bash — Shell Parameter Expansion](https://www.gnu.org/software/bash/manual/html_node/Shell-Parameter-Expansion.html) |
| `exit` | `0`, `1`, `2` | Termina lo script con codice convenzionale Unix | [GNU Bash — Exit Status](https://www.gnu.org/software/bash/manual/html_node/Exit-Status.html) |

---

## Esercizi rapidi (in lezione)

1. **Scheletro `getopts` da memoria:** scrivi uno script `/tmp/m07_cli.sh` che accetti `-n NOME`, `-r RIPETIZIONI` (default `1`) e `-h` (stampa `usage()` ed esce con `0`), e stampi `NOME` per `RIPETIZIONI` volte. Verifica che un flag sconosciuto (`-z`) esca con codice `2`.
2. **Test di `shift`:** aggiungi al tuo script la riga `shift $(( OPTIND - 1 ))` e stampa `"Argomenti rimasti ($#): $*"`. Invocalo con `-n BRCA1 -r 2 file1.fasta file2.fasta` e osserva cosa rimane in `$1` e `$2`.
3. **Output su stdout vs `-o`:** aggiungi `-o FILE` con `if [ -n "$output" ]; then exec > "$output"; fi` e un messaggio `"Debug: finito"` su `>&2`. Verifica che con `-o /tmp/out.txt` i dati vadano nel file mentre il debug compaia comunque sul terminale.
4. **Controllo con `shellcheck`:** lancia `shellcheck /tmp/m07_cli.sh` e correggi eventuali avvisi fino a ottenere uscita pulita (`echo $?` → `0`).

<details>
<summary>Suggerimenti per gli esercizi rapidi</summary>

- **1:** stringa `getopts`: `"n:r:h"`. Nel ramo `?)` chiama `usage >&2; exit 2`.
- **2:** senza `shift $(( OPTIND - 1 ))`, `$1` varrebbe ancora `"-n"` invece di `"file1.fasta"`.
- **3:** `exec > "$output"` redirige solo il file descriptor `1` (`stdout`), lasciando invariato `2` (`stderr`).

</details>

---

## Key Takeaways

**BASH:**
- `#!/usr/bin/env bash` — shebang portabile per tutti i sistemi Unix/Linux/WSL2
- `getopts "o:m:h" opt` + `case` — parsing pulito delle opzioni; `:` = flag con argomento
- `shift $(( OPTIND - 1 ))` — espone gli argomenti posizionali dopo le opzioni
- `exec > "$output"` — gestisce in 3 righe l'opzione `-o FILE` con default `stdout`
- `exit 0` (OK), `exit 1` (errore), `exit 2` (uso CLI errato); errori sempre su `>&2`

**Bioinformatica:**
- Flag standard (`-i`, `-o`, `-m`, `-v`, `-h`) rendono i tuoi script coerenti con `samtools`, `bedtools`, `seqkit`
- Separare `stdout` (dati) e `stderr` (diagnostica `-v` ed errori) è ciò che rende componibili le pipeline
- Exit code precisi permettono l'integrazione in workflow manager come Snakemake e Nextflow

---

## Documentazione e approfondimenti

- [GNU Bash Reference Manual — `getopts` & `shift`](https://www.gnu.org/software/bash/manual/html_node/Bourne-Shell-Builtins.html)
- [GNU Bash Reference Manual — Exit Status Conventions](https://www.gnu.org/software/bash/manual/html_node/Exit-Status.html)
- [Command Line Interface Guidelines (clig.dev)](https://clig.dev/) — principi moderni di design CLI
- [ShellCheck Wiki — SC2213 / SC2220 (`getopts` e `case`)](https://www.shellcheck.net/wiki/SC2220)
- Nel terminale: `help getopts`, `help case`, `help shift`, `help exec`

---

## Prossimo passo
→ Allenati a memoria con il drill: `./drills/check.sh m07_cli_filter` (vedi [drills/DRILLS.md](../drills/DRILLS.md))
→ Completa l'esercizio completo: [exercises/ex-07-script-pipeline.md](exercises/ex-07-script-pipeline.md)
→ Poi vai a: [module-08-stringhe-sequenze.md](module-08-stringhe-sequenze.md)
