# Modulo 9: grep, sed, awk | Parsing di formati bioinformatici

## Obiettivo
Padroneggiare `grep`, `sed`, `awk`, `sort` e `comm` per manipolare testo strutturato, e applicarli al parsing dei tre formati tabellari più comuni in bioinformatica: **GFF3**, **BED** e **BLAST tabular (`-outfmt 6`)**.

## Prerequisiti
- [Moduli 1–8](module-08-stringhe-sequenze.md): comandi base, variabili, I/O, pipe, condizionali, loop, funzioni, stringhe

---

## Parte 1 — BASH: `grep`, `sed`, `awk`, `sort` e `comm`

### `grep` con espressioni regolari

`grep` cerca pattern in file di testo. Qui vediamo le modalità regex e i flag più utili:

| Flag | Significato |
|---|---|
| `-E` | Regex estesa (ERE: `+`, `?`, `(a\|b)` senza backslash) — la più usata |
| `-P` | Regex Perl-compatibile (PCRE: `\t`, `\d`, lookaround) — disponibile su GNU `grep` |
| `-F` | Stringa fissa letterale, nessuna regex (molto più veloce su file enormi) |
| `-i` | Case-insensitive |
| `-v` | Inverte il match (righe che NON corrispondono) |
| `-c` | Conta solo il numero di righe corrispondenti |
| `-o` | Stampa **solo** la sottostringa che fa match (non l'intera riga) |
| `-n` | Mostra il numero di riga prima del risultato |

**Metacaratteri essenziali:**

```text
.        qualsiasi singolo carattere
*        zero o più occorrenze del precedente
+        uno o più del precedente (richiede -E o -P)
?        zero o uno del precedente (richiede -E o -P)
^        inizio riga
$        fine riga
[ABC]    un carattere tra A, B, C
[^ABC]   un carattere diverso da A, B, C
(ab|cd)  "ab" oppure "cd" (richiede -E o -P)
\t       carattere tab (con -P oppure $'\t' in BASH)
```

**Esempi pratici:**

```bash
# Righe che iniziano con una cifra
grep -E "^[0-9]" file.txt

# Header FASTA con accession RefSeq NM_
grep -E "^>NM_[0-9]+" sequences.fasta

# Righe che NON sono commenti (# in prima posizione)
grep -v "^#" file.gff3

# Estrarre solo l'accession number (con versione) dall'header
grep "^>" seqs.fasta | grep -oE "NM_[0-9]+\.[0-9]+"
```

---

### `sed` — stream editor

`sed` trasforma un flusso di testo riga per riga. Il comando più usato è la sostituzione:

```bash
sed 's/pattern/sostituzione/flag'
```

Flag più comuni:
- `g` — sostituisce **tutte** le occorrenze sulla riga (non solo la prima)
- `i` — case-insensitive (estensione GNU)
- `2` — sostituisce solo la seconda occorrenza

**Esempi:**

```bash
# Rimuovere il carattere > dagli header FASTA
sed 's/^>//' sequences.fasta

# Sostituire spazi con underscore
sed 's/ /_/g' sequences.fasta

# Eliminare righe vuote
sed '/^$/d' file.txt

# Eliminare commenti (righe che iniziano con #)
sed '/^#/d' file.gff3

# Estrarre solo le righe dalla 10 alla 20 (-n sopprime la stampa di default, p stampa)
sed -n '10,20p' file.txt

# Stampare solo le righe con pattern (equivalente a grep "^>")
sed -n '/^>/p' sequences.fasta
```

**Indirizzi:** `sed` può operare su righe specifiche:

```bash
sed '1d'           # elimina la prima riga (es. intestazione TSV)
sed '1s/^/# /'     # aggiunge "# " solo alla prima riga
sed '/pattern/d'   # elimina tutte le righe che matchano il pattern
```

**Modificare un file in-place (`-i`):**

```bash
sed -i 's/vecchio/nuovo/g' file.txt       # modifica il file originale direttamente
sed -i.bak 's/vecchio/nuovo/g' file.txt   # crea prima un backup file.txt.bak
```

---

### `awk` — programmazione su file tabellari

`awk` legge ogni riga come un record diviso automaticamente in **campi** da un separatore. È lo strumento principe per TSV, CSV, GFF3, BED e BLAST tabular.

**Sintassi base:**

```bash
awk 'pattern { azione }' file
```

**Variabili built-in:**

| Variabile | Significato |
|---|---|
| `$0` | Tutta la riga corrente |
| `$1`, `$2`, ... | Il primo, secondo, ... campo |
| `NF` | Numero di campi (*Number of Fields*) della riga corrente |
| `NR` | Numero di riga progressivo (*Number of Records*) |
| `FS` | Separatore campi in input (`-F'\t'`, default: spazi/tab) |
| `OFS` | Separatore campi in output (`-v OFS=','`, default: spazio) |

**Esempi:**

```bash
# Stampa il terzo campo di un file
awk '{ print $3 }' file.tsv

# Usa il tab come separatore di input
awk -F'\t' '{ print $1 }' file.tsv

# Filtro: stampa le righe dove il quinto campo > 100 (azione di default = { print $0 })
awk '$5 > 100' file.tsv

# Calcola la media del secondo campo (blocco END eseguito una sola volta alla fine)
awk '{ sum += $2; n++ } END { if (n > 0) print sum / n }' file.tsv

# Blocchi speciali BEGIN (prima della prima riga) e END (dopo l'ultima)
awk 'BEGIN { print "Inizio" } { print $1 } END { print "Fine" }' file.tsv

# Cambia separatore di output da TAB a virgola (OFS va impostato in BEGIN o con -v!)
awk -F'\t' 'BEGIN { OFS="," } { print $1, $3, $5 }' file.tsv
```

---

### `sort -k` e `comm` — ordinare e confrontare insiemi

Per file tabellari e confronti tra liste di geni:

```bash
# Ordinamento multi-chiave: prima colonna 1 alfabetica, poi colonna 2 numerica
sort -t$'\t' -k1,1 -k2,2n features.bed

# comm confronta due file GIA' ORDINATI producendo 3 colonne:
#   col 1 = solo in file1 | col 2 = solo in file2 | col 3 = comuni a entrambi
comm -12 lista1.txt lista2.txt   # sopprime col 1 e 2 → SOLO elementi COMUNI (intersezione)
comm -23 lista1.txt lista2.txt   # sopprime col 2 e 3 → SOLO in lista1 (differenza)
```

---

## Parte 2 — Bioinformatica: Parsing di formati reali

### Il formato GFF3

**GFF3** (*General Feature Format 3*) descrive le annotazioni genomiche. Ha **9 colonne tab-separate** con coordinate **1-based inclusive** (quindi la lunghezza di una feature è `end - start + 1`):

```text
seqname  source  feature  start  end  score  strand  frame  attributes
```

Esempio:
```text
##gff-version 3
NC_000001.11	RefSeq	gene	11874	14409	.	+	.	ID=gene-DDX11L1;Name=DDX11L1
NC_000001.11	RefSeq	mRNA	11874	14409	.	+	.	ID=rna-NR_046018.2;Parent=gene-DDX11L1
NC_000001.11	RefSeq	exon	11874	12227	.	+	.	Parent=rna-NR_046018.2
NC_000001.11	RefSeq	exon	12613	12721	.	+	.	Parent=rna-NR_046018.2
NC_000001.11	RefSeq	gene	14362	29370	.	-	.	ID=gene-WASH7P;Name=WASH7P
```

**Operazioni comuni:**

```bash
# Rimuovere i commenti
grep -v "^#" annotations.gff3

# Estrarre solo i geni
awk -F'\t' '$3 == "gene"' annotations.gff3

# Geni sul filamento positivo, stampando colonne 1, 4, 5, 9 separate da tab
awk -F'\t' 'BEGIN { OFS="\t" } $3 == "gene" && $7 == "+" { print $1, $4, $5, $9 }' annotations.gff3

# Contare le feature per tipo usando un array associativo in awk
awk -F'\t' '!/^#/ { count[$3]++ } END { for (f in count) print f, count[f] }' annotations.gff3

# Lunghezza media degli esoni (1-based inclusivo: end - start + 1)
awk -F'\t' '$3 == "exon" { sum += $5 - $4 + 1; n++ } END { if (n > 0) printf "Media esoni: %.1f bp\n", sum/n }' annotations.gff3

# Estrarre il valore dell'attributo Name= dal campo 9
awk -F'\t' '$3 == "gene" { print $9 }' annotations.gff3 | grep -oE 'Name=[^;]+' | sed 's/Name=//'
```

### Il formato BED

**BED** (*Browser Extensible Data*) descrive intervalli genomici. Ha almeno 3 colonne (`chrom`, `chromStart`, `chromEnd`), con start **0-based** e end **esclusivo** (*0-based half-open*), quindi la lunghezza è semplicemente **`end - start`**:

```text
chr1	11873	14409	DDX11L1	0	+
chr1	14361	29370	WASH7P	0	-
chr1	17368	17436	.	0	-
```

**Operazioni comuni:**

```bash
# Lunghezza di ogni intervallo (end - start)
awk -F'\t' '{ print $4, $3 - $2 }' features.bed

# Filtrare per cromosoma
awk -F'\t' '$1 == "chr1"' features.bed

# Filtrare per lunghezza minima >= 1000 bp
awk -F'\t' '($3 - $2) >= 1000' features.bed

# Ordinare per cromosoma e posizione iniziale (richiesto da bedtools/IGV)
sort -t$'\t' -k1,1 -k2,2n features.bed

# Contare gli intervalli per cromosoma
awk -F'\t' '{ count[$1]++ } END { for (c in count) print c, count[c] }' features.bed | sort -k1,1
```

### Il formato BLAST tabular (`-outfmt 6`)

BLAST+ con `-outfmt 6` produce un TSV a **12 colonne standard**:

```text
qseqid  sseqid  pident  length  mismatch  gapopen  qstart  qend  sstart  send  evalue  bitscore
```

Esempio:
```text
NM_001301717	XM_017352429	87.3	1200	152	8	1	1200	1	1185	1e-180	654
NM_007294	XM_009332461	92.1	980	77	3	1	980	1	975	0.0	825
NM_001301717	XM_009332461	45.2	450	220	12	1	450	1	442	2e-45	189
```

**Operazioni comuni:**

```bash
# Filtrare per e-value <= 1e-10 (colonna 11)
awk -F'\t' '$11 <= 1e-10' blast_results.tsv

# Filtrare per identità >= 90% (col 3) e lunghezza allineamento >= 500 (col 4)
awk -F'\t' '$3 >= 90 && $4 >= 500' blast_results.tsv

# Miglior hit per ogni query (ordina per query, poi bitscore col 12 decrescente, poi tieni il primo)
sort -t$'\t' -k1,1 -k12,12rn blast_results.tsv | sort -t$'\t' -u -k1,1

# Distribuzione dell'identità arrotondata
awk -F'\t' '{ printf "%.0f\n", $3 }' blast_results.tsv | sort | uniq -c | sort -k2,2n

# Estrarre query uniche con almeno un hit significativo
awk -F'\t' '$11 <= 1e-20 { print $1 }' blast_results.tsv | sort -u
```

### Pipeline combinata: GFF3 + BLAST con `comm`

Trovare i geni annotati in GFF3 che hanno un hit BLAST significativo:

```bash
# 1. Estrai e ordina i nomi dei geni dal GFF3
awk -F'\t' '$3 == "gene" { print $9 }' annotations.gff3 \
  | grep -oE 'Name=[^;]+' | sed 's/Name=//' | sort -u > gff_genes.txt

# 2. Estrai e ordina le query con hit significativo da BLAST
awk -F'\t' '$11 <= 1e-10 { print $1 }' blast_results.tsv | sort -u > blast_hits.txt

# 3. Intersezione (geni presenti in entrambi i file)
comm -12 gff_genes.txt blast_hits.txt
```

---

## Riferimento rapido dei comandi

| Comando | Flag / Sintassi usata | Cosa fa | Documentazione ufficiale |
|---|---|---|---|
| `grep` | `-E` (ERE), `-P` (PCRE), `-F` (fisso), `-i`, `-v`, `-c`, `-o`, `-n` | Cerca ed estrae testo con espressioni regolari | [GNU Grep Manual](https://www.gnu.org/software/grep/manual/grep.html) |
| `sed` | `'s/a/b/g'`, `'/pat/d'`, `-n '10,20p'`, `-i[.bak]` | Sostituisce, elimina o estrae righe in streaming | [GNU Sed Manual](https://www.gnu.org/software/sed/manual/sed.html) |
| `awk` | `-F'\t'`, `-v OFS=','`, `BEGIN`/`END`, `$1..$NF`, `NR`, array `c[$1]++` | Filtra, trasforma e aggrega file tabellari | [GNU Awk User's Guide](https://www.gnu.org/software/gawk/manual/gawk.html) |
| `sort` | `-t$'\t'` (delimitatore), `-k1,1` (chiave), `-n` (numerico), `-r` (decrescente), `-u` (unici) | Ordinamento multi-chiave (fondamentale per BED/BLAST) | [GNU Coreutils — `sort`](https://www.gnu.org/software/coreutils/manual/html_node/sort-invocation.html) |
| `uniq` | `-c` (conta duplicati adiacenti) | Conta frequenze su flusso ordinato | [GNU Coreutils — `uniq`](https://www.gnu.org/software/coreutils/manual/html_node/uniq-invocation.html) |
| `comm` | `-12` (intersezione), `-23` (solo file1), `-13` (solo file2) | Confronta insiemi riga per riga tra due file ordinati | [GNU Coreutils — `comm`](https://www.gnu.org/software/coreutils/manual/html_node/comm-invocation.html) |

---

## Esercizi rapidi (in lezione)

**Setup rapido:**
```bash
mkdir -p /tmp/m09_lab
cat > /tmp/m09_lab/mini.gff3 << 'EOF'
##gff-version 3
chr1	RefSeq	gene	1001	2500	.	+	.	ID=g1;Name=BRCA1
chr1	RefSeq	exon	1001	1300	.	+	.	Parent=g1
chr1	RefSeq	exon	2001	2500	.	+	.	Parent=g1
chr2	RefSeq	gene	5001	5800	.	-	.	ID=g2;Name=TP53
EOF
```

1. **Da GFF3 a BED (attenzione a 1-based → 0-based!):** scrivi un comando `awk` che estragga solo le righe `gene` da `/tmp/m09_lab/mini.gff3` e stampi un BED a 4 colonne (`chrom`, `start-1`, `end`, `strand`) separato da tab (`OFS="\t"`).
2. **Estrazione pulita con `grep -oE` + `sed`:** estrai solo i nomi dei geni (`BRCA1`, `TP53`) dal campo 9 di `mini.gff3`.
3. **Somma esoni con `awk`:** calcola la lunghezza **totale** (somma) di tutti gli esoni in `mini.gff3` ricordando la formula 1-based inclusiva `end - start + 1`.
4. **Differenza insiemistica con `comm`:** crea `a.txt` con `BRCA1`, `EGFR`, `TP53` (ordinato) e `b.txt` con `BRCA1`, `MYC`, `TP53` (ordinato). Usa `comm` per stampare prima l'intersezione (`BRCA1`, `TP53`) e poi il gene presente solo in `a.txt` (`EGFR`).

<details>
<summary>Suggerimenti per gli esercizi rapidi</summary>

- **1:** `awk -F'\t' 'BEGIN { OFS="\t" } $3 == "gene" { print $1, $4 - 1, $5, $7 }' /tmp/m09_lab/mini.gff3`.
- **2:** filtra prima `$3 == "gene"` (o `grep -w gene`), poi `grep -oE 'Name=[^;]+' | sed 's/Name=//'`.
- **3:** somma `$5 - $4 + 1` per ogni riga con `$3 == "exon"` e stampa nel blocco `END`.
- **4:** `comm -12` per i comuni, `comm -23` per quelli solo nel primo file.

</details>

---

## Key Takeaways

**BASH:**
- `grep -E` per regex estese; `-o` estrae solo il match; `-v` esclude righe (es. `#`)
- `sed 's/pat/repl/g'` trasforma testo; `/pattern/d` elimina righe; `-i.bak` modifica in-place con backup
- `awk -F'\t' 'BEGIN { OFS="\t" } ...'` gestisce separatori input/output senza bug; `count[$1]++` crea istogrammi in una riga
- `sort -t$'\t' -k1,1 -k2,2n` ordina coordinate genomiche; `comm -12` / `-23` fa operazioni insiemistiche su liste ordinate

**Bioinformatica:**
- **GFF3:** 9 colonne, 1-based inclusivo (`len = end - start + 1`), commenti `#`, attributi `chiave=valore;` in col 9
- **BED:** ≥ 3 colonne, 0-based half-open (`len = end - start`)
- **BLAST `-outfmt 6`:** 12 colonne; `%identità` = `$3`, `lunghezza` = `$4`, `e-value` = `$11`, `bitscore` = `$12`
- Best hit BLAST: `sort -t$'\t' -k1,1 -k12,12rn | sort -t$'\t' -u -k1,1`

---

## Documentazione e approfondimenti

- [GNU Grep Manual — Regular Expressions](https://www.gnu.org/software/grep/manual/html_node/Regular-Expressions.html)
- [GNU Sed Manual](https://www.gnu.org/software/sed/manual/sed.html)
- [GNU Awk (gawk) User's Guide](https://www.gnu.org/software/gawk/manual/gawk.html)
- [Sequence Ontology — GFF3 Specification](https://github.com/The-Sequence-Ontology/Specifications/blob/master/gff3.md)
- [UCSC Genome Browser — BED Format Specification](https://genome.ucsc.edu/FAQ/FAQformat.html#format1)
- [NCBI BLAST+ Command Line Manual — Output Formats (`-outfmt 6`)](https://www.ncbi.nlm.nih.gov/books/NBK279684/)
- Nel terminale: `man grep`, `man sed`, `man awk`, `man sort`, `man comm`

---

## Prossimo passo
→ Allenati a memoria con il drill: `./drills/check.sh m09_parse_formats` (vedi [drills/DRILLS.md](../drills/DRILLS.md))
→ Completa l'esercizio completo: [exercises/ex-09-grep-sed-awk-formati.md](exercises/ex-09-grep-sed-awk-formati.md)
→ Poi vai a: [module-10-best-practice-pipeline.md](module-10-best-practice-pipeline.md)
