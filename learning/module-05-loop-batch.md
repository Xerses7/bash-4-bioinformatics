# Modulo 5: Loop | Elaborazione batch di sequenze

## Obiettivo
Padroneggiare i loop `for` e `while` in BASH, evitare le trappole più comuni su file e glob, e usarli per elaborare automaticamente interi dataset multi-FASTA e liste di accession — la base di qualsiasi pipeline bioinformatica reale.

## Prerequisiti
- [Moduli 1–4](module-04-condizionali-qc.md): comandi base, variabili, I/O, pipe, condizionali

---

## Parte 1 — BASH: Loop

### Il loop `for`

Il `for` itera su una lista di elementi:

```bash
for elemento in lista; do
    # comandi che usano "$elemento"
done
```

Esempio minimo:

```bash
for specie in umano topo zebrafish; do
    echo "Analisi: $specie"
done
```

Output:
```text
Analisi: umano
Analisi: topo
Analisi: zebrafish
```

### Iterare su file (il caso più comune in bioinformatica)

```bash
for file in *.fasta; do
    [ -e "$file" ] || continue   # evita errori se nessun file matcha *.fasta
    n_seq=$(grep -c "^>" "$file")
    echo "$file: $n_seq sequenze"
done
```

Il **glob** `*.fasta` viene espanso dalla shell in tutti i file `.fasta` nella cartella corrente.

> **Due regole d'oro con i glob nei loop:**
> 1. **Metti sempre le virgolette attorno a `"$file"`** per gestire eventuali spazi nei nomi.
> 2. **Aggiungi `[ -e "$file" ] || continue`** (oppure `shopt -s nullglob`): se nella cartella non c'è nessun `.fasta`, per default BASH passa la stringa letterale `"*.fasta"` al loop!

### Iterare su un intervallo numerico (brace expansion)

```bash
for i in {1..5}; do
    echo "Campione $i"
done

# Oppure con passo (step = 10):
for i in {0..100..10}; do
    echo "$i%"
done
```

### Stile C (con variabile contatore)

```bash
for (( i=0; i<5; i++ )); do
    echo "Iterazione $i"
done
```

Utile quando il limite superiore viene da una variabile (es. `i < n_campioni`), dove `{1..$n}` non funzionerebbe.

---

### Il loop `while`

`while` continua a eseguire il blocco finché una condizione restituisce exit code `0` (vero):

```bash
while [ condizione ]; do
    # comandi
done
```

**Leggere un file riga per riga** (il pattern standard e sicuro in BASH):

```bash
while IFS= read -r riga; do
    echo "$riga"
done < file.txt
```

Ogni pezzo di questa riga ha uno scopo preciso:
- `IFS=` disabilita il trimming degli spazi iniziali/finali della riga
- `read -r` disabilita l'interpretazione dei backslash `\` (modalità *raw*)
- `< file.txt` passa il file allo `stdin` del loop senza creare una subshell (quindi le variabili modificate nel loop restano visibili dopo `done`!)

### `while` con contatore

```bash
i=1
while [ "$i" -le 5 ]; do
    echo "Step $i"
    i=$(( i + 1 ))
done
```

### Loop infinito con `break`

```bash
while true; do
    # leggi o controlla uno stato
    if [ condizione_uscita ]; then
        break
    fi
done
```

---

### `break` e `continue`

```bash
for file in *.fasta; do
    [ -e "$file" ] || continue

    if [ ! -s "$file" ]; then
        echo "Salto $file (vuoto)"
        continue    # salta al prossimo file
    fi

    n_seq=$(grep -c "^>" "$file")
    if [ "$n_seq" -gt 1000 ]; then
        echo "STOP: $file ha troppe sequenze ($n_seq)"
        break       # esce dal loop completamente
    fi

    echo "OK: $file ($n_seq sequenze)"
done
```

- `continue` — salta il resto dell'iterazione corrente e passa all'elemento successivo
- `break` — esce immediatamente dal loop

---

### Costruire output strutturato (TSV) dentro un loop

Un pattern fondamentale: inizializzare l'intestazione prima del loop con `>` e appendere ogni riga con `>>`. Per scrivere caratteri tab (`\t`), `printf` è ancora più portabile e affidabile di `echo -e`:

```bash
output="report.tsv"
printf "File\tSequenze\n" > "$output"   # intestazione, sovrascrive

for file in *.fasta; do
    [ -e "$file" ] || continue
    n=$(grep -c "^>" "$file")
    printf "%s\t%s\n" "$file" "$n" >> "$output"   # appende una riga TSV
done

echo "Report salvato in $output"
```

---

## Parte 2 — Bioinformatica: Elaborazione batch di sequenze

### Cos'è il batch processing?

Nella bioinformatica reale non lavori quasi mai su un solo file: ricevi cartelle con decine o centinaia di file FASTA (uno per organismo, per campione, per gene). Il loop trasforma un comando manuale ripetuto in una pipeline riproducibile.

### Pattern 1 — Raccogliere statistiche su più file (`tr` e `wc -c`)

```bash
#!/usr/bin/env bash
printf "File\tSequenze\tLunghezza_totale_bp\n"

for file in data/*.fasta; do
    [ -e "$file" ] || continue
    nome=$(basename "$file")                                 # solo il nome, senza percorso
    n_seq=$(grep -c "^>" "$file")
    lunghezza=$(grep -v "^>" "$file" | tr -d '\n\r ' | wc -c)
    printf "%s\t%s\t%s\n" "$nome" "$n_seq" "$lunghezza"
done
```

Spiegazione dei comandi nuovi usati in questa pipe:
- `tr -d '\n\r '` — `tr` (*translate*) con `-d` (*delete*) elimina tutti i caratteri di a-capo (`\n`, `\r`) e spazi, lasciando solo le basi della sequenza
- `wc -c` — conta il numero di byte/caratteri totali (usato dopo `tr -d '\n'`, restituisce la somma esatta delle coppie di basi `bp`)

### Pattern 2 — Processare e salvare un output per file

```bash
#!/usr/bin/env bash
mkdir -p results/

for file in data/*.fasta; do
    [ -e "$file" ] || continue
    nome=$(basename "$file" .fasta)      # rimuove percorso E estensione .fasta
    output="results/${nome}_stats.txt"

    n_seq=$(grep -c "^>" "$file")
    {
        echo "File: $file"
        echo "Sequenze: $n_seq"
        echo "Processato il: $(date '+%Y-%m-%d %H:%M:%S')"
    } > "$output"

    echo "OK: $nome -> $output"
done
```

### Pattern 3 — QC batch: filtrare i file che non passano

Combinare loop, condizionali e contatori è il cuore delle pipeline reali:

```bash
#!/usr/bin/env bash
min_seq=5
ok=0
falliti=0

for file in data/*.fasta; do
    [ -e "$file" ] || continue
    n_seq=$(grep -c "^>" "$file")

    if [ "$n_seq" -lt "$min_seq" ]; then
        echo "FAIL: $(basename "$file") — solo $n_seq sequenze (min: $min_seq)"
        falliti=$(( falliti + 1 ))
        continue
    fi

    echo "OK:   $(basename "$file") — $n_seq sequenze"
    ok=$(( ok + 1 ))
done

echo ""
echo "Risultato: $ok OK, $falliti falliti"
```

### Leggere un file di lista (loop `while` su stdin)

Spesso hai un elenco di accession NCBI da processare, uno per riga:

```text
NC_000001.11
NC_000002.12
NC_000003.12
```

```bash
while IFS= read -r accession; do
    [ -z "$accession" ] && continue   # salta eventuali righe vuote
    echo "Processo: $accession"
    # qui potresti chiamare curl, efetch, seqkit, ecc.
done < lista_accession.txt
```

Puoi combinare `while read` con il **pattern matching su prefissi** di `[[ ... ]]` (`NM_*`, `NP_*`, `NC_*`) per classificare automaticamente ogni accession:

```bash
while IFS= read -r accession; do
    [ -z "$accession" ] && continue
    if [[ "$accession" == NM_* ]]; then
        tipo="mRNA"
    elif [[ "$accession" == NP_* ]]; then
        tipo="proteina"
    elif [[ "$accession" == NC_* ]]; then
        tipo="cromosoma"
    else
        tipo="altro"
    fi
    printf "%s\t%s\n" "$accession" "$tipo"
done < lista_accession.txt
```

Dentro `[[ ... ]]`, l'asterisco `*` a destra di `==` (non quotato) corrisponde a "qualsiasi testo successivo": quindi `NM_*` è vero per tutte le stringhe che **iniziano con `NM_`**.

### `$(( ))` e `(( ))` per l'aritmetica

Nei loop hai spesso bisogno di contatori o somme cumulative:

```bash
contatore=$(( contatore + 1 ))    # sicuro anche con set -e (Modulo 10!)
totale=$(( totale + n_seq ))      # somma cumulativa
echo $(( 100 * ok / totale ))     # percentuale intera
```

> **Nota su `(( contatore++ ))`:** è comodo, ma quando `contatore` vale `0` restituisce exit code `1` (falso in aritmetica C), il che interrompe gli script con `set -e`. Scrivere `contatore=$(( contatore + 1 ))` funziona sempre senza sorprese!
>
> `$(( ))` fa solo aritmetica intera — per numeri con decimali si usa `awk` ([Modulo 9](module-09-grep-sed-awk-formati.md)) o `bc` ([Modulo 11](module-11-compressi-find-fastq.md)).

---

## Riferimento rapido dei comandi

| Comando / Costrutto | Flag / Sintassi usata | Cosa fa | Documentazione ufficiale |
|---|---|---|---|
| `for ... in ...; do ... done` | `*.fasta`, `{1..5}`, `(( i=0; i<5; i++ ))` | Ripete un blocco su liste, glob, intervalli o contatori | [GNU Bash — Looping Constructs](https://www.gnu.org/software/bash/manual/html_node/Looping-Constructs.html) |
| `while ...; do ... done` | `while IFS= read -r riga; do ... done < file` | Ripete finché la condizione è vera; pattern sicuro per leggere file | [GNU Bash — `while`](https://www.gnu.org/software/bash/manual/html_node/Looping-Constructs.html#index-while) |
| `read` | `-r` (raw, non interpreta `\`), `IFS=` (preserva spazi) | Legge una riga da `stdin` in una o più variabili | [GNU Bash — `read`](https://www.gnu.org/software/bash/manual/html_node/Bash-Builtins.html#index-read) |
| `[[ "$s" == PRE_* ]]` | `NM_*`, `NP_*`, `NC_*` | Verifica se una stringa inizia con un prefisso (pattern matching) | [GNU Bash — Pattern Matching](https://www.gnu.org/software/bash/manual/html_node/Pattern-Matching.html) |
| `break` / `continue` | — | `break` esce dal loop; `continue` salta alla prossima iterazione | [GNU Bash — Bourne Shell Builtins](https://www.gnu.org/software/bash/manual/html_node/Bourne-Shell-Builtins.html) |
| `printf` | `printf "%s\t%s\n" "$a" "$b"` | Stampa testo formattato (tab `\t`, newline `\n`) in modo portabile | [GNU Bash — `printf`](https://www.gnu.org/software/bash/manual/html_node/Bash-Builtins.html#index-printf) |
| `tr` | `-d '\n\r '` (elimina i caratteri specificati) | Traduce o elimina caratteri da `stdin` | [GNU Coreutils — `tr`](https://www.gnu.org/software/coreutils/manual/html_node/tr-invocation.html) |
| `wc` | `-c` (conta byte/caratteri) | Conta i caratteri totali (dopo `tr -d '\n'` = lunghezza in bp) | [GNU Coreutils — `wc`](https://www.gnu.org/software/coreutils/manual/html_node/wc-invocation.html) |
| `basename` | `basename "$f" .fasta` | Estrae nome file senza percorso e senza suffisso | [GNU Coreutils — `basename`](https://www.gnu.org/software/coreutils/manual/html_node/basename-invocation.html) |
| `mkdir` | `-p` (crea cartella di output senza errore se esiste) | Crea directory di output prima del loop | [GNU Coreutils — `mkdir`](https://www.gnu.org/software/coreutils/manual/html_node/mkdir-invocation.html) |
| `date` | `'+%Y-%m-%d %H:%M:%S'` | Timestamp formattato per report e log | [GNU Coreutils — `date`](https://www.gnu.org/software/coreutils/manual/html_node/date-invocation.html) |

---

## Esercizi rapidi (in lezione)

**Setup rapido:**
```bash
mkdir -p /tmp/m05_lab/data
printf ">S1\nATGCATGC\n>S2\nGGGCCC\n" > /tmp/m05_lab/data/campione_1.fasta
printf ">S3\nATATATATATAT\n" > /tmp/m05_lab/data/campione_2.fasta
touch /tmp/m05_lab/data/vuoto.fasta
printf "NM_007294.4\n\nNP_000537.3\nNC_000017.11\n" > /tmp/m05_lab/lista.txt
```

1. **Crea 4 file con brace expansion:** in `/tmp/m05_lab`, usa un ciclo `for i in {1..4}` per creare i file `test_1.txt` ... `test_4.txt`, ciascuno contenente una riga `"Campione numero $i"`.
2. **Conteggio bp batch:** itera su `/tmp/m05_lab/data/*.fasta` e stampa per ciascun file `nome_file`, numero di sequenze e numero totale di basi (`bp`), saltando i file vuoti con `continue`.
3. **Somma cumulativa:** modifica il loop precedente per calcolare e stampare alla fine il **totale complessivo** di sequenze presenti in tutta la cartella.
4. **Leggi lista saltando righe vuote:** usa `while IFS= read -r acc` su `/tmp/m05_lab/lista.txt` per stampare solo le righe non vuote numerate (`1: NM_007294.4`, `2: NP_000537.3`, ...).

<details>
<summary>Suggerimenti per gli esercizi rapidi</summary>

- **1:** dentro il `for`, redirigi `echo "Campione numero $i" > "/tmp/m05_lab/test_${i}.txt"`.
- **2:** controlla `[ ! -s "$f" ] && continue`; poi usa `grep -v "^>" "$f" | tr -d '\n\r ' | wc -c`.
- **3:** inizializza `totale=0` prima del loop e aggiorna `totale=$(( totale + n_seq ))` a ogni iterazione.
- **4:** usa `[ -z "$acc" ] && continue` per saltare la riga vuota prima di incrementare il contatore.

</details>

---

## Key Takeaways

**BASH:**
- `for elemento in lista` — itera su valori, glob (`*.fasta` + guardia `[ -e "$f" ] || continue`), o range `{1..N}`
- `while IFS= read -r riga; do ... done < file` — il modo sicuro per leggere file riga per riga
- `continue` salta all'iterazione successiva; `break` esce dal loop
- `printf "%s\t%s\n"` genera righe TSV pulite e portabili
- `n=$(( n + 1 ))` è sempre sicuro anche con `set -e`

**Bioinformatica:**
- I loop trasformano operazioni manuali su un file in pipeline batch su interi dataset
- `grep -v "^>" "$file" | tr -d '\n\r ' | wc -c` calcola rapidamente le basi totali di un FASTA
- Pattern fondamentali: tabella TSV riassuntiva, un output per file, QC batch con contatori OK/FAIL
- Iterare su liste di accession con `while read` è la base per download e analisi multi-gene

---

## Documentazione e approfondimenti

- [GNU Bash Reference Manual — Looping Constructs](https://www.gnu.org/software/bash/manual/html_node/Looping-Constructs.html)
- [GNU Bash Reference Manual — Filename Expansion (Globbing)](https://www.gnu.org/software/bash/manual/html_node/Filename-Expansion.html)
- [GNU Bash Reference Manual — Brace Expansion (`{1..10}`)](https://www.gnu.org/software/bash/manual/html_node/Brace-Expansion.html)
- [GNU Coreutils — `tr` invocation](https://www.gnu.org/software/coreutils/manual/html_node/tr-invocation.html)
- [ShellCheck Wiki — SC2045 (Iterating over `ls` output is fragile — use globs!)](https://www.shellcheck.net/wiki/SC2045)
- Nel terminale: `help for`, `help while`, `help read`, `man tr`, `man printf`

---

## Prossimo passo
→ Allenati a memoria con i drill: `./drills/check.sh m05_batch_loop` e `./drills/check.sh m05_read_accessions` (vedi [drills/DRILLS.md](../drills/DRILLS.md))
→ Completa l'esercizio completo: [exercises/ex-05-loop-batch.md](exercises/ex-05-loop-batch.md)
→ Poi vai a: [module-06-funzioni-tools.md](module-06-funzioni-tools.md)
