# Modulo 11: File compressi, `find`, `xargs` e parallelizzazione | Il formato FASTQ e dataset NGS

## Obiettivo
Lavorare direttamente su archivi compressi `.gz` senza decomprimerli su disco, cercare file ricorsivamente con `find`, parallelizzare elaborazioni con `xargs` / GNU `parallel`, e padroneggiare l'anatomia del formato **FASTQ** e dei punteggi di qualità **Phred+33** usati nel sequenziamento NGS.

## Prerequisiti
- [Moduli 1–10](module-10-best-practice-pipeline.md): pipe, loop, `awk`, `set -euo pipefail`, pipeline robuste

---

## Parte 1 — BASH: File compressi, `find`, `xargs`, `parallel` e `bc`

### Lavorare con file `.gz` senza decomprimerli

In bioinformatica i file di sequenziamento (`.fastq.gz`, `.fasta.gz`, `.gff3.gz`, `.vcf.gz`) sono **quasi sempre compressi con `gzip`** — spesso 5–20 GB ciascuno. Decomprimerli sprecherebbe decine di gigabyte su disco: li leggiamo invece in streaming!

```bash
# Comprimere e decomprimere (mantenendo il file originale con -k / --keep)
gzip -k reads.fastq                 # crea reads.fastq.gz e mantiene reads.fastq
gunzip -k reads.fastq.gz            # decomprime mantenendo il .gz
gzip -t reads.fastq.gz              # verifica integrità dell'archivio (exit 0 = integro)

# Leggere e cercare in streaming SENZA scrivere file decompressi su disco
zcat reads.fastq.gz | head -n 8     # stampa le prime 8 righe (2 read FASTQ)
zgrep -c "^>" genome.fasta.gz       # grep direttamente dentro un .gz
zless reads.fastq.gz                # sfoglia interattivamente un .gz
```

> **Nota portabilità:** su Linux `zcat` funziona nativamente; su macOS a volte richiede `gzcat` oppure `gzip -dc file.gz` (che funziona ovunque, sia Linux sia macOS).

---

### `find` — cercare file in alberi di cartelle

Quando i campioni sono organizzati in sottocartelle (`raw/paziente_01/R1.fastq.gz`, `raw/paziente_02/R1.fastq.gz`, ...), un glob semplice `*.fastq.gz` non scende nelle sottocartelle. Usa `find`:

```bash
# Trova tutti i file .fastq.gz sotto raw/
find raw/ -type f -name "*.fastq.gz"

# Trova file più grandi di 10 MB (-size +10M) o vuoti (-empty)
find raw/ -type f -size +10M
find raw/ -type f -empty

# Limita la profondità di ricerca a 2 livelli
find raw/ -maxdepth 2 -type f -name "*_R1_*.fastq.gz"
```

---

### `xargs` e GNU `parallel` — esecuzione batch e multi-core

`xargs` trasforma righe ricevute da `stdin` in argomenti di un comando — e con `-P N` esegue **N processi in parallelo** sfruttando più core della CPU!

```bash
# Verifica integrità gzip di tutti i .fastq.gz in parallelo (4 core)
# -print0 (find) + -0 (xargs) gestiscono in sicurezza nomi con spazi!
find raw/ -type f -name "*.fastq.gz" -print0 | xargs -0 -n 1 -P 4 gzip -t

# Con segnaposto -I {} per usare il nome del file in qualsiasi posizione
find raw/ -type f -name "*.fasta" -print0 | xargs -0 -I {} -P 4 bash -c '
    echo "$(basename "$1"): $(grep -c "^>" "$1") sequenze"
' _ {}
```

Con **GNU `parallel`** (installabile via `apt install parallel`) la sintassi è ancora più espressiva:

```bash
# {.} = percorso senza estensione, {/} = solo basename, -j 4 = 4 job paralleli
find raw/ -type f -name "*.fasta" | parallel -j 4 'echo "{/}: $(grep -c "^>" {})"'
```

---

### `bc`, `paste` e `column -t` — utility tabellari essenziali

Tre utility comodissime nelle pipeline di riepilogo:

```bash
# bc: calcolatrice decimale a precisione arbitraria (scale = cifre decimali)
echo "scale=2; 100 * 47 / 120" | bc          # 39.16

# paste: unisce file affiancandoli colonna per colonna (separati da tab)
paste nomi.txt lunghezze.txt > tabella.tsv

# column -t: allinea visivamente un file TSV sul terminale
column -t -s $'\t' tabella.tsv
```

---

## Parte 2 — Bioinformatica: Il formato FASTQ e dataset NGS

### Cos'è FASTQ?

Mentre **FASTA** memorizza solo sequenze assemblate o di riferimento, **FASTQ** è il formato standard prodotto dai sequenziatori NGS (Illumina, Oxford Nanopore, PacBio). Oltre alle basi, salva il **punteggio di qualità di ogni singola base**.

### Anatomia di un record FASTQ (sempre 4 righe!)

```text
@SRR001666.1 071112_SLXA-EAS1_s_7:5:1:817:345 length=36
GGGTGATGGCCGCTGCCGATGGCGTCAAATCCCACC
+
IIIIIIIIIIIIIIIIIIIIIIIIIIIIII9IG9IC
```

| Riga | Contenuto | Regola |
|---|---|---|
| **1** | Header / Read ID | Inizia sempre con `@` |
| **2** | Sequenza nucleotidica | Basi `A`, `T`, `C`, `G`, `N` |
| **3** | Separatore | Inizia sempre con `+` (eventualmente seguito dall'ID ripetuto) |
| **4** | Stringa qualità **Phred** | **Stessa identica lunghezza** della riga 2: 1 carattere ASCII = qualità di 1 base |

> **Attenzione al tranello classicissimo:** NON contare mai i read FASTQ con `grep -c "^@"`! Il carattere `@` è un **carattere di qualità Phred valido** (Q=31 in Phred+33!), quindi può apparire all'inizio della riga 4 e falsare il conteggio! Il metodo esatto è dividere per 4 il numero totale di righe (`lines / 4`).

### Scala di qualità Phred+33 (Illumina 1.8+ / Sanger)

Ogni carattere della riga 4 codifica un punteggio $Q$ (con codice ASCII $- 33$), legato alla probabilità di errore di base-calling $P$:

$$Q = -10 \log_{10}(P) \qquad \Longleftrightarrow \qquad P = 10^{-Q/10}$$

| Punteggio Phred ($Q$) | Carattere ASCII (Phred+33) | Probabilità di errore ($P$) | Accuratezza della base |
|---|---|---|---|
| **Q10** | `+` (ASCII 43) | 1 su 10 (10%) | 90% |
| **Q20** | `5` (ASCII 53) | 1 su 100 (1%) | 99% |
| **Q30** | `?` (ASCII 63) | 1 su 1.000 (0.1%) | 99.9% (standard NGS) |
| **Q40** | `I` (ASCII 73) | 1 su 10.000 (0.01%) | 99.99% |

### Operazioni rapide su `.fastq.gz` con BASH e `awk`

```bash
# 1. Contare i read in modo ESATTO (righe totali / 4)
n_righe=$(gzip -dc sample_R1.fastq.gz | wc -l)
echo "Read totali: $(( n_righe / 4 ))"

# 2. Verificare che il numero di righe sia multiplo di 4 (altrimenti il file è troncato!)
if [ $(( n_righe % 4 )) -ne 0 ]; then
    echo "ERRORE: FASTQ troncato ($n_righe righe, non multiplo di 4)" >&2
    exit 1
fi

# 3. Convertire FASTQ (.gz) in FASTA con awk (NR%4==1 è header, NR%4==2 è sequenza)
gzip -dc sample_R1.fastq.gz \
  | awk 'NR % 4 == 1 { print ">" substr($0, 2) } NR % 4 == 2 { print }' \
  > sample_R1.fasta

# 4. Calcolare lunghezza media dei read e numero di basi totali con awk
gzip -dc sample_R1.fastq.gz \
  | awk 'NR % 4 == 2 { n++; bp += length($0) }
         END { if (n > 0) printf "Reads: %d | Basi: %d | Media: %.1f bp\n", n, bp, bp/n }'
```

### Paired-End Reads (`R1` e `R2`)

Nel sequenziamento paired-end ogni campione ha **due file gemelli** (`campione_R1.fastq.gz` e `campione_R2.fastq.gz`) che **devono avere esattamente lo stesso numero di read nello stesso ordine**:

```bash
r1_reads=$(( $(gzip -dc sample_R1.fastq.gz | wc -l) / 4 ))
r2_reads=$(( $(gzip -dc sample_R2.fastq.gz | wc -l) / 4 ))
if [ "$r1_reads" -ne "$r2_reads" ]; then
    echo "ERRORE: mismatch paired-end (R1=$r1_reads vs R2=$r2_reads)" >&2
    exit 1
fi
```

---

## Riferimento rapido dei comandi

| Comando | Flag / Sintassi usata | Cosa fa | Documentazione ufficiale |
|---|---|---|---|
| `gzip` / `gunzip` | `-k` (mantieni originale), `-d` (decomprimi), `-c` (su stdout), `-t` (test integrità) | Comprime, decomprime o verifica archivi `.gz` | [GNU Gzip Manual](https://www.gnu.org/software/gzip/manual/gzip.html) |
| `zcat` / `zgrep` / `zless` | `zcat f.gz`, `zgrep -c "^>" f.gz` | Legge, cerca o sfoglia file `.gz` in streaming | [GNU Gzip — `zcat` / `zgrep`](https://www.gnu.org/software/gzip/manual/gzip.html#Overview) |
| `find` | `-type f`, `-name "*.fastq.gz"`, `-maxdepth N`, `-size +10M`, `-empty`, `-print0` | Cerca file ricorsivamente per nome, tipo o dimensione | [GNU Findutils — `find`](https://www.gnu.org/software/findutils/manual/html_mono/find.html) |
| `xargs` | `-0` (separatore NUL), `-n 1` (1 arg per volta), `-P 4` (4 worker paralleli), `-I {}` | Esegue comandi sugli elementi ricevuti da `stdin`, anche in parallelo | [GNU Findutils — `xargs`](https://www.gnu.org/software/findutils/manual/html_mono/find.html#xargs-options) |
| `parallel` | `-j 4`, `{}`, `{/}`, `{.}` | Parallelizza job shell multi-core con segnaposto flessibili | [GNU Parallel Tutorial](https://www.gnu.org/software/parallel/parallel_tutorial.html) |
| `awk` | `NR % 4 == 1`, `substr($0, 2)`, `length($0)` | Seleziona righe specifiche di record FASTQ a 4 righe | [GNU Awk — String Functions](https://www.gnu.org/software/gawk/manual/html_node/String-Functions.html) |
| `bc` | `scale=2` | Calcolatrice decimale a precisione arbitraria da pipe | [GNU `bc` Manual](https://www.gnu.org/software/bc/manual/html_mono/bc.html) |
| `paste` | `paste file1 file2` | Affianca righe di più file come colonne TSV | [GNU Coreutils — `paste`](https://www.gnu.org/software/coreutils/manual/html_node/paste-invocation.html) |
| `column` | `-t` (tabella), `-s $'\t'` (delimitatore tab) | Allinea colonne TSV per visualizzazione leggibile | [`column(1)` Man Page](https://man7.org/linux/man-pages/man1/column.1.html) |

---

## Esercizi rapidi (in lezione)

**Setup rapido:**
```bash
mkdir -p /tmp/m11_lab/raw/s1 /tmp/m11_lab/raw/s2
cat << 'EOF' | gzip > /tmp/m11_lab/raw/s1/sample1_R1.fastq.gz
@READ_001 length=20
ATGCGATCGTAGCTAGCTAG
+
IIIIIIIIIIIIIIIIIIII
@READ_002 length=20
GGGCCCAAATTTGGGCCCAA
+
@@@@5555IIII????IIII
EOF
cp /tmp/m11_lab/raw/s1/sample1_R1.fastq.gz /tmp/m11_lab/raw/s2/sample2_R1.fastq.gz
```

1. **La trappola di `zgrep -c "^@"`:** esegui `zgrep -c "^@" /tmp/m11_lab/raw/s1/sample1_R1.fastq.gz` e confrontalo con `$(( $(gzip -dc /tmp/m11_lab/raw/s1/sample1_R1.fastq.gz | wc -l) / 4 ))`. Perché `zgrep` restituisce `3` quando ci sono solo `2` read?
2. **Conversione streaming FASTQ.gz → FASTA:** usa `gzip -dc` + `awk` per convertire `sample1_R1.fastq.gz` in FASTA su `stdout` senza decomprimere il file originale.
3. **Integrità ricorsiva in parallelo:** usa `find /tmp/m11_lab/raw -type f -name "*.fastq.gz" -print0 | xargs -0 -n 1 -P 2 gzip -t` per verificare tutti gli archivi contemporaneamente, poi controlla `$?`.
4. **Percentuale decimale con `bc`:** calcola la percentuale di GC di `ATGCGATCGTAG` con 2 cifre decimali usando `bc` (`scale=2`) e formatta una mini-tabella `Campione<TAB>GC%` allineata con `column -t -s $'\t'`.

<details>
<summary>Suggerimenti per gli esercizi rapidi</summary>

- **1:** guarda la riga qualità di `@READ_002`: inizia con `@@@@`, che è il simbolo Phred+33 per Q=31! Ecco perché `^@` fa un falso positivo.
- **2:** `awk 'NR % 4 == 1 { print ">" substr($0, 2) } NR % 4 == 2 { print }'`.
- **3:** `gzip -t` non stampa nulla se tutto è integro e restituisce exit code `0`.
- **4:** `echo "scale=2; 100 * 6 / 12" | bc`.

</details>

---

## Key Takeaways

**BASH:**
- `gzip -dc` / `zcat` / `zgrep` elaborano archivi `.gz` in streaming senza occupare spazio extra su disco; `gzip -t` verifica l'integrità
- `find ... -print0 | xargs -0 -P N` è il pattern sicuro e multi-core per processare file in alberi di cartelle
- `bc` (decimali), `paste` (affianca colonne) e `column -t -s $'\t'` (tabella leggibile) completano il toolkit CLI

**Bioinformatica:**
- Ogni record **FASTQ** occupa **4 righe** (`@id`, sequenza, `+`, qualità Phred+33 della stessa lunghezza)
- Non contare mai read con `grep "^@"`: dividi le righe totali per 4 e verifica `righe % 4 == 0`
- Q20 = 99% accuratezza (1% errore), Q30 = 99.9% accuratezza (0.1% errore)
- Nei dati paired-end verifica sempre che `R1` e `R2` abbiano lo stesso numero di read

---

## Documentazione e approfondimenti

- [GNU Gzip Manual](https://www.gnu.org/software/gzip/manual/gzip.html)
- [GNU Findutils Manual (`find` & `xargs`)](https://www.gnu.org/software/findutils/manual/html_mono/find.html)
- [GNU Parallel Official Tutorial](https://www.gnu.org/software/parallel/parallel_tutorial.html)
- [Cock et al. (2010), *The Sanger FASTQ file format for sequences with quality scores*, Nucleic Acids Research](https://academic.oup.com/nar/article/38/6/1767/3112533)
- Nel terminale: `man gzip`, `man find`, `man xargs`, `man bc`, `man column`, `man paste`

---

## Prossimo passo
→ Allenati a memoria con il drill: `./drills/check.sh m11_fastq_qc` (vedi [drills/DRILLS.md](../drills/DRILLS.md))
→ Completa l'esercizio completo: [exercises/ex-11-compressi-find-fastq.md](exercises/ex-11-compressi-find-fastq.md)
→ Poi vai a: [module-12-tool-bio-testing.md](module-12-tool-bio-testing.md)
