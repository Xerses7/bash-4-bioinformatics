# Modulo 3: I/O, Redirect e Pipe | Filtrare dataset di sequenze

## Obiettivo
Capire come BASH gestisce i flussi di dati (`stdin`, `stdout`, `stderr`), reindirizzarli su file, e collegare comandi in pipeline — applicandolo al filtraggio, conteggio e combinazione di grandi dataset FASTA.

## Prerequisiti
- [Modulo 1](module-01-shell-fasta.md): comandi base, formato FASTA
- [Modulo 2](module-02-variabili-metadati.md): variabili e command substitution

---

## Parte 1 — BASH: I/O, Redirect e Pipe

### I tre canali standard

Ogni processo Unix/Linux apre automaticamente tre file descriptor (canali di comunicazione):

```text
STDIN  (0) ← input (di default: la tastiera)
STDOUT (1) → output normale dei dati (di default: il terminale)
STDERR (2) → messaggi di errore e diagnostica (di default: il terminale)
```

Di default sia `STDOUT` che `STDERR` compaiono sullo schermo — ma sono flussi **separati**, quindi puoi salvare i dati puliti da una parte e i log di errore dall'altra.

### Redirect dell'output

```bash
# Redirigere stdout su file — SOVRASCRIVE se il file esiste già
grep "^>" sequenze.fasta > headers.txt

# Appendere (aggiungere in fondo) invece di sovrascrivere
echo "Analisi completata" >> log.txt

# Redirigere stderr (file descriptor 2) su file
tool_bioinformatico 2> errori.log

# Redirigere sia stdout che stderr nello stesso file (l'ordine conta!)
tool_bioinformatico > output.txt 2>&1

# Scartare completamente sia stdout che stderr (silenzio assoluto)
tool_bioinformatico > /dev/null 2>&1
```

> **Perché `> output.txt 2>&1` e non `2>&1 > output.txt`?** BASH valuta i redirect da sinistra a destra: prima manda `1` (stdout) su `output.txt`, poi manda `2` (stderr) dove punta `1` in quel momento. `/dev/null` è il "buco nero" di Linux: tutto ciò che ci scrivi viene scartato.

### Pipe `|`

La pipe collega lo `stdout` di un comando direttamente allo `stdin` del successivo — **in memoria a streaming, senza file temporanei**:

```bash
grep "^>" sequenze.fasta | wc -l          # conta gli header
grep "^>" sequenze.fasta | sort           # ordina gli header alfabeticamente
grep "^>" sequenze.fasta | sort | uniq    # rimuove duplicati (uniq richiede input ordinato!)
```

Puoi concatenare quante pipe vuoi. Ogni comando trasforma il flusso del precedente:

```bash
grep "^>" big_database.fasta | grep -i "kinase" | sort | uniq | wc -l
```

### `tee` — duplicare l'output

`tee` (come un raccordo a "T" idraulico) legge da `stdin` e invia il flusso **contemporaneamente su uno o più file E su `stdout`**:

```bash
grep "^>" sequenze.fasta | tee headers.txt | wc -l
# Salva gli header in headers.txt E passa gli stessi header a wc -l per contarli
```

Con `-a` (`tee -a log.txt`), appende al file invece di sovrascriverlo.

### Redirect dell'input

```bash
# Passare un file come stdin a un comando
wc -l < sequenze.fasta    # stampa solo il numero (senza il nome del file)

# Usato in combinazione con variabili
n=$(wc -l < "$input")
```

---

## Parte 2 — Bioinformatica: Filtrare dataset di sequenze

### Il problema: dataset enormi

Un file FASTA da NCBI o UniProt può contenere milioni di sequenze e pesare diversi gigabyte. Non puoi aprirlo in un editor né caricarlo tutto in RAM con facilità. Le pipe Unix processano questi file **in streaming riga per riga**, consumando memoria quasi costante — uno dei motivi per cui BASH resta insostituibile in bioinformatica.

### Esplorazione rapida con pipe

```bash
# Quante sequenze nel database?
grep -c "^>" nr_database.fasta

# Che geni/descrizioni ci sono? Estrai dal campo 2 al 5 (delimitatore spazio)
grep "^>" sequenze.fasta | cut -d" " -f2-5

# Classifica delle specie tra parentesi quadre [Specie]:
# -o stampa solo il match, sort ordina, uniq -c conta le occorrenze,
# sort -rn ordina numericamente in ordine decrescente
grep "^>" sequenze.fasta | grep -o "\[.*\]" | sort | uniq -c | sort -rn | head -n 20

# Cerca sequenze per nome gene (case-insensitive con -i)
grep "^>" sequenze.fasta | grep -i "kinase"

# Cerca sequenze di una specie specifica
grep "^>" sequenze.fasta | grep "Homo sapiens"
```

### Costruire un report sulle specie presenti

```bash
input="hsp70_database.fasta"

echo "=== Report: $input ===" > report.txt
echo "Sequenze totali: $(grep -c "^>" "$input")" >> report.txt
echo "" >> report.txt
echo "Sequenze umane:" >> report.txt
grep "^>" "$input" | grep "Homo sapiens" >> report.txt
```

### Separare output da errori — una buona abitudine

In bioinformatica, separa sempre i dati dai messaggi diagnostici o di errore:

```bash
blastn -query query.fasta -db nt -outfmt 6 > risultati.tsv 2> blast_errori.log
samtools sort input.bam -o sorted.bam 2> samtools.log
```

Se l'analisi fallisce o produce avvisi, i risultati tabellari in `risultati.tsv` restano puliti e leggibili dagli script successivi.

### Combinare più file FASTA

Una delle operazioni più comuni: unire dataset da organismi o esperimenti diversi in un unico multi-FASTA.

```bash
# Concatenare file FASTA — funziona perché il formato è semplice testo
cat umano.fasta topo.fasta zebrafish.fasta > comparativo.fasta

# Verificare che il totale corrisponda alla somma dei singoli file
grep -c "^>" comparativo.fasta

# Con redirect append: aggiungere nuove sequenze a un database esistente
cat nuove_sequenze.fasta >> database.fasta
```

> **Attenzione:** controlla sempre che ogni file FASTA termini con un carattere di a-capo (`\n`) prima di concatenare, altrimenti l'ultima riga di sequenza del primo file e il primo `>header` del secondo verrebbero fusi sulla stessa riga (un bug classico ma insidioso!).

### Filtrare per parola chiave: pattern frequente

```bash
# Salva solo gli header che contengono "BRCA"
grep "^>" proteine.fasta | grep "BRCA" > brca_headers.txt

# Quante isoforme di un gene?
grep "^>" trascrittoma.fasta | grep "TP53" | wc -l

# Usa tee per salvare E contare in un solo passaggio
grep "^>" sequenze.fasta | grep "Homo sapiens" | tee umane.txt | wc -l
```

> **Nota:** queste pipe filtrano e contano gli **header**. Per estrarre interi record FASTA (header + tutte le righe di sequenza) servono `awk` ([Modulo 9](module-09-grep-sed-awk-formati.md)) oppure `seqkit grep` ([Modulo 12](module-12-tool-bio-testing.md)).

---

## Riferimento rapido dei comandi

| Comando / Operatore | Flag / Sintassi usata | Cosa fa | Documentazione ufficiale |
|---|---|---|---|
| `>` / `>>` | `> file`, `>> file` | Redirect di `stdout`: `>` sovrascrive, `>>` appende | [GNU Bash — Redirections](https://www.gnu.org/software/bash/manual/html_node/Redirections.html) |
| `2>` / `2>&1` | `2> err.log`, `> out 2>&1` | Redirect di `stderr` su file o sullo stesso canale di `stdout` | [GNU Bash — Redirecting Stdout and Stderr](https://www.gnu.org/software/bash/manual/html_node/Redirections.html#Redirecting-Standard-Output-and-Standard-Error) |
| `<` | `cmd < file` | Redirect di `stdin`: passa il file come input standard | [GNU Bash — Redirecting Input](https://www.gnu.org/software/bash/manual/html_node/Redirections.html#Redirecting-Input) |
| `\|` | `cmd1 \| cmd2` | Pipe: collega lo `stdout` di `cmd1` allo `stdin` di `cmd2` | [GNU Bash — Pipelines](https://www.gnu.org/software/bash/manual/html_node/Pipelines.html) |
| `tee` | `-a` (appende invece di sovrascrivere) | Duplica `stdin` sia verso un file sia verso `stdout` | [GNU Coreutils — `tee`](https://www.gnu.org/software/coreutils/manual/html_node/tee-invocation.html) |
| `grep` | `-c` (conta), `-i` (case-insensitive), `-o` (solo il testo che matcha) | Filtra righe per pattern | [GNU Grep Manual](https://www.gnu.org/software/grep/manual/html_node/Command_002dline-Options.html) |
| `cut` | `-d" "` (delimitatore), `-f2-5` (campi dal 2 al 5) | Estrae porzioni/colonne di ogni riga | [GNU Coreutils — `cut`](https://www.gnu.org/software/coreutils/manual/html_node/cut-invocation.html) |
| `sort` | `-r` (decrescente), `-n` (ordinamento numerico) | Ordina le righe di testo | [GNU Coreutils — `sort`](https://www.gnu.org/software/coreutils/manual/html_node/sort-invocation.html) |
| `uniq` | `-c` (conta occorrenze adiacenti) | Rimuove o conta righe duplicate **adiacenti** (usare dopo `sort`) | [GNU Coreutils — `uniq`](https://www.gnu.org/software/coreutils/manual/html_node/uniq-invocation.html) |
| `cat` | `cat f1 f2 > out` | Concatena uno o più file su `stdout` | [GNU Coreutils — `cat`](https://www.gnu.org/software/coreutils/manual/html_node/cat-invocation.html) |
| `wc` | `-l` (righe) | Conta righe/parole/byte (con `< file` omette il nome file) | [GNU Coreutils — `wc`](https://www.gnu.org/software/coreutils/manual/html_node/wc-invocation.html) |
| `head` | `-n 20` | Mostra le prime N righe della classifica | [GNU Coreutils — `head`](https://www.gnu.org/software/coreutils/manual/html_node/head-invocation.html) |

---

## Esercizi rapidi (in lezione)

**Setup rapido:**
```bash
mkdir -p /tmp/m03_lab
cat > /tmp/m03_lab/db.fasta << 'EOF'
>NP_001 kinase alpha [Homo sapiens]
MAKAAAIGIDLGTTYSCVGVFQHGK
>NP_002 Kinase beta [Mus musculus]
MAKAAAIGIDLGTTYSCVGVFQHGK
>NP_003 phosphatase 1 [Homo sapiens]
MAKAAAIGIDLGTTYSCVGVFQHGK
>NP_004 kinase gamma [Homo sapiens]
MAKAAAIGIDLGTTYSCVGVFQHGK
>NP_005 ligase 1 [Danio rerio]
MAKAAAIGIDLGTTYSCVGVFQHGK
EOF
```

1. **Classifica delle specie:** costruisci una pipeline che estragga tutte le specie tra `[...]` da `/tmp/m03_lab/db.fasta`, conti quante sequenze ha ciascuna specie, e ordini dalla più frequente alla meno frequente.
2. **Salva e conta in un solo colpo:** estrai gli header che contengono `kinase` (senza distinguere maiuscole/minuscole), salvali in `/tmp/m03_lab/kinases.txt` usando `tee`, e stampa a schermo solo il conteggio finale.
3. **Separazione `stdout`/`stderr`:** esegui `ls /tmp/m03_lab/db.fasta /tmp/m03_lab/non_esiste > /tmp/m03_lab/ok.txt 2> /tmp/m03_lab/err.txt` e ispeziona entrambi i file per verificare come i due flussi sono stati separati.
4. **Input redirect pulito:** confronta l'output di `wc -l /tmp/m03_lab/db.fasta` con `wc -l < /tmp/m03_lab/db.fasta`. Perché la seconda forma è più comoda dentro `n=$(...)`?

<details>
<summary>Suggerimenti per gli esercizi rapidi</summary>

- **1:** `grep "^>" ... | grep -o "\[.*\]" | sort | uniq -c | sort -rn`.
- **2:** usa `grep -i "kinase"` prima di `tee ... | wc -l`.
- **3:** usa `cat /tmp/m03_lab/ok.txt` e `cat /tmp/m03_lab/err.txt`.
- **4:** senza `<`, `wc -l` stampa anche il nome del file, che sporcherebbe i calcoli numerici con `$n`.

</details>

---

## Key Takeaways

**BASH:**
- `>` sovrascrive, `>>` appende — non confonderli mai
- `2>` redirige `stderr` su un file separato; `> out 2>&1` unisce entrambi i canali
- `|` collega `stdout` → `stdin` in streaming senza creare file intermedi
- `tee` duplica il flusso: salva su file E continua nella pipeline
- `uniq` elimina solo duplicati adiacenti — va sempre preceduto da `sort`

**Bioinformatica:**
- La shell elabora file FASTA da gigabyte riga per riga, senza caricarli in RAM
- `cat file1.fasta file2.fasta > merged.fasta` unisce dataset (controlla i newline finali!)
- Separare sempre i dati (`>`) dai log diagnostici (`2>`) nelle pipeline reali
- `grep "^>" | grep -o "\[.*\]" | sort | uniq -c | sort -rn` genera in una riga la distribuzione per specie

---

## Documentazione e approfondimenti

- [GNU Bash Reference Manual — Redirections](https://www.gnu.org/software/bash/manual/html_node/Redirections.html)
- [GNU Bash Reference Manual — Pipelines](https://www.gnu.org/software/bash/manual/html_node/Pipelines.html)
- [GNU Coreutils — `sort`, `uniq`, `tee`, `cut`](https://www.gnu.org/software/coreutils/manual/coreutils.html)
- [explainshell.com — prova a incollare una pipe lunga](https://explainshell.com)
- Nel terminale: `man sort`, `man uniq`, `man tee`, `man cut`

---

## Prossimo passo
→ Allenati a memoria con il drill: `./drills/check.sh m03_pipe_filter` (vedi [drills/DRILLS.md](../drills/DRILLS.md))
→ Completa l'esercizio completo: [exercises/ex-03-io-pipe-filtri.md](exercises/ex-03-io-pipe-filtri.md)
→ Poi vai a: [module-04-condizionali-qc.md](module-04-condizionali-qc.md)
