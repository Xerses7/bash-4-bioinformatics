# Modulo 12: Strumenti bioinformatici CLI e testing automatizzato | `seqkit`, `samtools`, `bedtools` e `bats`

## Obiettivo
Imparare a orchestrare i principali tool bioinformatici da riga di comando (`seqkit`, `samtools`, `bedtools`) dentro script BASH portabili, verificare le dipendenze con `command -v`, e scrivere **test automatizzati** per i tuoi script con **Bats** e `shellcheck`.

## Prerequisiti
- [Moduli 1–11](module-11-compressi-find-fastq.md): tutto il percorso BASH + FASTA/FASTQ/GFF3/BED/BLAST

---

## Parte 1 — BASH: Integrare tool esterni e testare script con `bats`

### Verificare le dipendenze all'avvio (`command -v`)

Una pipeline che chiama tool esterni deve fallire **subito e con un messaggio chiaro** se un binario manca nel `PATH` — non a metà di un'analisi da 3 ore:

```bash
#!/usr/bin/env bash
set -euo pipefail

richiedi_tool() {
    local tool
    for tool in "$@"; do
        if ! command -v "$tool" >/dev/null 2>&1; then
            echo "ERRORE: strumento richiesto non trovato nel PATH: $tool" >&2
            exit 127
        fi
    done
}

richiedi_tool seqkit samtools bedtools awk
```

> **Perché `command -v` invece di `which`?** `command -v` è un built-in POSIX standard garantito in ogni shell (anche container minimali dove `which` non è installato).

---

### Testing automatizzato per BASH con **Bats**

Finora hai testato i tuoi script lanciandoli a mano. **Bats** (*Bash Automated Testing System*) ti permette di scrivere test ripetibili in file `.bats` ed eseguirli in un secondo dopo ogni modifica:

```bash
#!/usr/bin/env bats

# Eseguito prima di ogni test
setup() {
    DATA_FASTA="$BATS_TEST_TMPDIR/sample.fasta"
    printf ">S1\nATGCGATCGT\n>S2\nGGGCCC\n" > "$DATA_FASTA"
}

@test "conta correttamente 2 sequenze con exit code 0" {
    run bash ./mio_script.sh "$DATA_FASTA"
    [ "$status" -eq 0 ]
    [ "$output" = "2" ]
}

@test "fallisce con exit code 1 se il file non esiste" {
    run bash ./mio_script.sh "$BATS_TEST_TMPDIR/mancante.fasta"
    [ "$status" -eq 1 ]
    [[ "$output" == *"ERRORE"* ]]
}
```

Come funziona ogni elemento di Bats:
- `@test "descrizione" { ... }` — definisce un singolo caso di test
- `run comando arg1 arg2` — esegue il comando catturando:
  - `$status`: exit code del comando
  - `$output`: testo combinato di stdout + stderr
  - `${lines[0]}`, `${lines[1]}`, ...: array con ogni riga dell'output
- `$BATS_TEST_TMPDIR` — directory temporanea pulita creata e rimossa automaticamente per ogni test!
- Esecuzione: `bats test_pipeline.bats` (produce output TAP `ok 1 ...` / `not ok 2 ...`).

> **Workflow di sviluppo + ripetizione:** combinare `shellcheck script.sh && bats test_script.bats` ti dà un ciclo di feedback istantaneo — è esattamente lo stesso meccanismo usato nei drill di ripetizione spaziata!

---

## Parte 2 — Bioinformatica: `seqkit`, `samtools` e `bedtools`

I tool specializzati scritti in C/C++/Go sono **100×–1000× più veloci** del BASH puro su genomi interi, e sono progettati per essere incollati insieme tramite BASH e pipe.

### 1. `seqkit` — il coltellino svizzero per FASTA e FASTQ

`seqkit` gestisce in modo trasparente file FASTA, FASTQ e `.gz` con supporto multi-thread:

```bash
# Statistiche complete (num_seqs, sum_len, min/avg/max_len, N50 con -a)
seqkit stats -a sequenze.fasta

# Filtrare sequenze per lunghezza minima (-m) e massima (-M)
seqkit seq -m 100 -M 5000 sequenze.fasta > filtrate.fasta

# Reverse complement (-r reverse, -p complement, -t dna specifica il tipo)
seqkit seq -r -p -t dna sequenze.fasta > revcomp.fasta

# Estrarre record COMPLETI (header + sequenza!) per pattern nell'header (-n cerca nel nome intero, -r regex)
seqkit grep -n -r -p "Homo sapiens" sequenze.fasta > umane.fasta

# Estrarre record per lista di ID da un file (-f lista_id.txt)
seqkit grep -f lista_id.txt sequenze.fasta > selezionate.fasta

# Convertire FASTA/FASTQ in tabella TSV con nome (-n), lunghezza (-l) e GC% (-g)
seqkit fx2tab -n -l -g sequenze.fasta

# Convertire FASTQ (.gz) in FASTA
seqkit fq2fa reads_R1.fastq.gz > reads_R1.fasta
```

---

### 2. `samtools faidx` — indicizzare ed estrarre regioni da genomi FASTA

Quando hai un genoma da 3 GB (`hg38.fa`), estrarre la regione `chr17:43044295-43125483` (locus *BRCA1*) con `awk` richiederebbe di leggere tutto il file. **`samtools faidx`** crea un indice `.fai` (pochi kilobyte) e poi estrae qualsiasi regione in **millisecondi**:

```bash
# 1. Crea l'indice genomico (genera genome.fasta.fai: nome, lunghezza, offset, line_bases, line_width)
samtools faidx genome.fasta

# 2. Estrae una regione specifica (coordinate 1-based inclusive: chr:start-end)
samtools faidx genome.fasta chr1:10-40

# 3. Estrae più regioni contemporaneamente
samtools faidx genome.fasta chr1:10-40 chr2:5-25 > regioni.fasta

# 4. Le prime due colonne del .fai sono subito un file "chrom.sizes" (utile per bedtools!)
cut -f1,2 genome.fasta.fai > chrom.sizes
```

---

### 3. `bedtools` — algebra degli intervalli genomici

`bedtools` è lo standard mondiale per confrontare e manipolare coordinate genomiche (**BED**, **GFF3**, **VCF**, **BAM**):

```bash
# 1. Estrarre le sequenze FASTA corrispondenti agli intervalli di un file BED (-name usa la col 4 come header)
bedtools getfasta -fi genome.fasta -bed regioni.bed -name -fo regioni_estratte.fasta

# 2. Trovare intervalli di A.bed che si sovrappongono a B.bed (-wa stampa record originali di A, -u evita duplicati)
bedtools intersect -a geni.bed -b varianti.bed -wa -u

# 3. Fondere intervalli sovrapposti (richiede input ordinato per chr e start!)
sort -k1,1 -k2,2n regioni.bed | bedtools merge -i -

# 4. Calcolare basi coperte / distanza dall'elemento più vicino
bedtools closest -a picchi.bed -b geni.bed -d
```

### Comporre tutto in una mini-pipeline reale

```bash
#!/usr/bin/env bash
set -euo pipefail

# Estrai sequenze dei geni dal genoma via BED → filtra >= 20 bp → tabella GC%
bedtools getfasta -fi genome.fasta -bed geni.bed -name \
  | seqkit seq -m 20 \
  | seqkit fx2tab -n -l -g \
  | column -t -s $'\t'
```

Guarda quanto è potente questa composizione: 4 comandi in pipe fanno in pochi millisecondi ciò che richiederebbe centinaia di righe di codice scritto a mano — ed è **leggibile, testabile e riproducibile**!

---

## Riferimento rapido dei comandi

| Comando | Sottocomandi / Flag usati | Cosa fa | Documentazione ufficiale |
|---|---|---|---|
| `command -v` | `command -v tool >/dev/null 2>&1` | Verifica in modo POSIX se un comando è disponibile nel `PATH` | [GNU Bash — `command`](https://www.gnu.org/software/bash/manual/html_node/Bash-Builtins.html#index-command) |
| `bats` | `@test`, `run`, `$status`, `$output`, `${lines[@]}`, `$BATS_TEST_TMPDIR` | Framework di testing automatizzato per script BASH | [Bats-core Documentation](https://bats-core.readthedocs.io/en/stable/) |
| `seqkit stats` | `-a` (statistiche avanzate: Q1/Q2/Q3, N50) | Riepilogo veloce di file FASTA/FASTQ (anche `.gz`) | [SeqKit — `stats`](https://bioinf.shenwei.me/seqkit/usage/#stats) |
| `seqkit seq` | `-m` (min len), `-M` (max len), `-r` (reverse), `-p` (complement), `-t dna` | Trasforma e filtra sequenze FASTA/FASTQ | [SeqKit — `seq`](https://bioinf.shenwei.me/seqkit/usage/#seq) |
| `seqkit grep` | `-n` (header completo), `-r` (regex), `-p` (pattern), `-f` (file ID) | Estrae record FASTA/FASTQ completi per ID o pattern | [SeqKit — `grep`](https://bioinf.shenwei.me/seqkit/usage/#grep) |
| `seqkit fx2tab` | `-n` (nome), `-l` (lunghezza), `-g` (GC%) | Converte sequenze in TSV con metriche | [SeqKit — `fx2tab`](https://bioinf.shenwei.me/seqkit/usage/#fx2tab) |
| `seqkit fq2fa` | — | Converte FASTQ/FASTQ.gz in FASTA | [SeqKit — `fq2fa`](https://bioinf.shenwei.me/seqkit/usage/#fq2fa) |
| `samtools faidx` | `samtools faidx ref.fa [chr:start-end]` | Crea indice `.fai` ed estrae regioni 1-based in millisecondi | [Samtools — `faidx`](https://www.htslib.org/doc/samtools-faidx.html) |
| `bedtools getfasta` | `-fi` (FASTA), `-bed` (BED), `-name`, `-fo` (output) | Estrae sequenze FASTA da coordinate BED/GFF3 | [BEDTools — `getfasta`](https://bedtools.readthedocs.io/en/latest/content/tools/getfasta.html) |
| `bedtools intersect` | `-a`, `-b`, `-wa`, `-u` | Trova sovrapposizioni tra due insiemi di intervalli | [BEDTools — `intersect`](https://bedtools.readthedocs.io/en/latest/content/tools/intersect.html) |
| `bedtools merge` | `-i -` (da stdin, input ordinato) | Fonde intervalli sovrapposti o adiacenti | [BEDTools — `merge`](https://bedtools.readthedocs.io/en/latest/content/tools/merge.html) |

---

## Esercizi rapidi (in lezione)

**Setup rapido:**
```bash
mkdir -p /tmp/m12_lab
cat > /tmp/m12_lab/mini_genome.fasta << 'EOF'
>chr1
ATGGATTTATCTGCTCTTCGCGTTGAAGAAGTACAAAATGTCATTAATGCTATGCAGAAA
>chr2
ATGCGACCCTCCGGGACGGCCGGGGCAGCGCTCCTGGCGCTGCTGGCTGCGCTCTGCCCG
EOF
printf "chr1\t0\t18\tBRCA1_exon1\nchr2\t10\t40\tEGFR_region\n" > /tmp/m12_lab/regions.bed
```

1. **Statistiche e GC% con `seqkit`:** esegui `seqkit stats -a` e `seqkit fx2tab -n -l -g` su `/tmp/m12_lab/mini_genome.fasta`.
2. **Estrazione con `samtools faidx`:** indicizza `/tmp/m12_lab/mini_genome.fasta` con `samtools faidx`, ispeziona il file `.fai` generato con `cat`, ed estrai `chr1:1-18`.
3. **Estrazione BED + reverse complement in pipe:** estrai le regioni di `/tmp/m12_lab/regions.bed` con `bedtools getfasta -fi ... -bed ... -name`, poi passale in pipe a `seqkit seq -r -p -t dna`.
4. **Il tuo primo test `bats`:** crea `/tmp/m12_lab/test_seqkit.bats` con un `@test` che esegua `run seqkit stats -T /tmp/m12_lab/mini_genome.fasta` e verifichi `[ "$status" -eq 0 ]` e che `${lines[1]}` contenga `FASTA`. Eseguilo con `bats /tmp/m12_lab/test_seqkit.bats`.

<details>
<summary>Suggerimenti per gli esercizi rapidi</summary>

- **1:** `seqkit fx2tab -n -l -g /tmp/m12_lab/mini_genome.fasta | column -t -s $'\t'` per una stampa ben allineata.
- **2:** `samtools faidx /tmp/m12_lab/mini_genome.fasta` crea `mini_genome.fasta.fai`; poi `samtools faidx /tmp/m12_lab/mini_genome.fasta chr1:1-18`.
- **3:** senza `-fo`, `bedtools getfasta` scrive su `stdout` — perfetto per entrare direttamente in una pipe `| seqkit ...`!
- **4:** ricorda lo shebang `#!/usr/bin/env bats` nella prima riga del file `.bats`.

</details>

---

## Key Takeaways

**BASH:**
- `command -v tool >/dev/null 2>&1` verifica in modo portabile la presenza dei prerequisiti prima di avviare una pipeline
- **Bats** (`@test`, `run`, `$status`, `$output`, `$BATS_TEST_TMPDIR`) + `shellcheck` trasformano gli script BASH in software verificabile e manutenibile
- BASH è il "collante" perfetto: lascia il lavoro pesante sui dati a tool compilati e gestisci in BASH validazione, orchestrazione, logging e report

**Bioinformatica:**
- `seqkit` sostituisce decine di righe fragili per FASTA/FASTQ (stats, filtri lunghezza, reverse complement, grep record interi, GC%)
- `samtools faidx` indicizza genomi FASTA per estrazioni casuali istantanee (1-based)
- `bedtools` (`getfasta`, `intersect`, `merge`) gestisce operazioni su intervalli genomici (0-based BED / 1-based GFF3)

---

## Documentazione e approfondimenti

- [SeqKit Official Usage & Recipes](https://bioinf.shenwei.me/seqkit/usage/)
- [Samtools Official Manual](https://www.htslib.org/doc/samtools.html)
- [BEDTools Official Documentation](https://bedtools.readthedocs.io/en/latest/)
- [Bats-core Writing Tests Guide](https://bats-core.readthedocs.io/en/stable/writing-tests.html)
- [Rosalind.info — Problemi pratici di bioinformatica](https://rosalind.info)
- Nel terminale: `seqkit -h`, `samtools faidx --help`, `bedtools getfasta -h`, `man bats`

---

## Congratulazioni — hai completato il corso!

Ora sai:
- Navigare Linux, usare pipe, redirect, condizionali, loop, funzioni e CLI professionali (`getopts`)
- Manipolare stringhe, array, regex (`grep`/`sed`/`awk`) e formati reali (**FASTA**, **FASTQ**, **GFF3**, **BED**, **BLAST**)
- Costruire pipeline robuste (`set -euo pipefail`, `trap`, `mktemp`, logging, parallelizzazione)
- Orchestrare `seqkit`, `samtools` e `bedtools`, e verificare i tuoi script con **`shellcheck`** e **`bats`**

→ Allenati a memoria con il drill: `./drills/check.sh m12_bio_extract` (vedi [drills/DRILLS.md](../drills/DRILLS.md))
→ Completa l'esercizio finale: [exercises/ex-12-tool-bio-testing.md](exercises/ex-12-tool-bio-testing.md)
