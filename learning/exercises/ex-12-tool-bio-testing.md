# Esercizio 12: Pipeline `bedtools` + `seqkit` + `samtools` con test `bats`

## Modulo correlato
[module-12-tool-bio-testing.md](../module-12-tool-bio-testing.md)

## Difficoltà
Hard — esercizio finale del corso

---

## Scenario

Devi costruire un piccolo tool da riga di comando chiamato `extract_regions.sh` che, dato un genoma FASTA e un file BED di regioni di interesse:
1. Verifica i prerequisiti (`seqkit`, `samtools`, `bedtools`).
2. Indicizza il genoma se manca `.fai` (`samtools faidx`).
3. Estrae le sequenze delle regioni BED (`bedtools getfasta`), filtra per lunghezza minima (`seqkit seq -m`) e produce sia il FASTA estratto sia un report TSV con nome, lunghezza e GC% (`seqkit fx2tab -n -l -g`).
4. Viene accompagnato da una suite di **test automatizzati Bats** (`test_extract_regions.bats`) che verifica casi validi e casi d'errore.

---

## Setup — crea i file di test

```bash
mkdir -p bio_project/data

cat > bio_project/data/ref.fasta << 'EOF'
>chr1
ATGGATTTATCTGCTCTTCGCGTTGAAGAAGTACAAAATGTCATTAATGCTATGCAGAAAATCTTAGAGT
GTCCCATCTGTCTGGAGTTGATCAAGGAACCTGTCTCCACAAAGTGTGACCACATATTTTGCAAATTTTG
>chr2
ATGCGACCCTCCGGGACGGCCGGGGCAGCGCTCCTGGCGCTGCTGGCTGCGCTCTGCCCGGCGAGTCGGG
CTCTGGAGGAAAAGAAAGTTTGCCAAGGCACGAGTAACAAGCTCACGCAGTTGGGCACTTTTGAAGATCA
EOF

cat > bio_project/data/targets.bed << 'EOF'
chr1	0	60	BRCA1_target
chr1	80	90	SHORT_region
chr2	0	70	EGFR_target
EOF
```

---

## Task

### Parte A — Script `bio_project/extract_regions.sh`

Implementa la CLI con `getopts`:
- `-g FILE` — genoma FASTA (obbligatorio)
- `-b FILE` — file BED delle regioni (obbligatorio)
- `-o DIR` — directory di output (default: `./out_regions`)
- `-m NUM` — lunghezza minima in bp per `seqkit seq -m` (default: `30`)
- `-r` — opzionale: applica anche il reverse complement (`seqkit seq -r -p -t dna`)
- `-h` — stampa `usage()` ed esce con `0`

Output attesi nella directory `-o DIR`:
- `extracted.fasta` — sequenze estratte (con `-name`) che superano `-m`
- `metrics.tsv` — tabella prodotta da `seqkit fx2tab -n -l -g` con intestazione `Regione	Lunghezza_bp	GC_pct`
- `stats.txt` — output di `seqkit stats` su `extracted.fasta`

### Parte B — Suite di test `bio_project/test_extract_regions.bats`

Scrivi almeno **4 test Bats**:
1. `-h` restituisce exit code `0` e stampa `Uso:`.
2. Senza `-g` o `-b` restituisce exit code `2`.
3. Con `ref.fasta` + `targets.bed` + `-m 30`: exit code `0`, `extracted.fasta` contiene esattamente `2` sequenze (`BRCA1_target` e `EGFR_target`, escludendo `SHORT_region` da 10 bp), e `metrics.tsv` ha 3 righe (header + 2 regioni).
4. Con il flag `-r`: la sequenza estratta è diversa dall'originale e ha la stessa lunghezza (reverse complement).

---

## Requisiti

- [ ] `set -euo pipefail` e verifica prerequisiti con `command -v`
- [ ] `samtools faidx` viene lanciato solo se `${genome}.fai` non esiste già
- [ ] `shellcheck bio_project/extract_regions.sh` passa con 0 warning
- [ ] `bats bio_project/test_extract_regions.bats` supera tutti i test (usando `$BATS_TEST_TMPDIR` per gli output dei test!)

---

## Hints

<details>
<summary>Hint 1 — creare l'indice solo se mancante</summary>

```bash
if [ ! -f "${genome}.fai" ]; then
    samtools faidx "$genome"
fi
```

</details>

<details>
<summary>Hint 2 — gestire il flag opzionale `-r` (reverse complement)</summary>

Puoi salvare l'estrazione filtrata in un file temporaneo (in `mktemp -d` con `trap cleanup EXIT`), e poi se `REVCOMP=true` passare quel file a `seqkit seq -r -p -t dna`.

</details>

<details>
<summary>Hint 3 — intestazione per `seqkit fx2tab`</summary>

`seqkit fx2tab -n -l -g` stampa le righe senza intestazione di default (a meno che non passi `-H`). Puoi scrivere tu l'intestazione con `printf "Regione\tLunghezza_bp\tGC_pct\n" > "$out_dir/metrics.tsv"` e poi appendere con `>>`.

</details>

---

## Solution Outline

<details>
<summary>Mostra la traccia della soluzione</summary>

1. Definisci `richiedi_tool()` con `command -v`, `usage()`, e `cleanup()` con `trap EXIT`.
2. Parsa `-g`, `-b`, `-o`, `-m`, `-r`, `-h` con `getopts` + `case`.
3. Valida input (exit `2` per argomenti mancanti, exit `1` per file inesistenti).
4. Crea `$out_dir`, verifica/crea `.fai` con `samtools faidx`, poi esegui `bedtools getfasta -fi ... -bed ... -name | seqkit seq -m "$min_len"` (e opzionalmente `seqkit seq -r -p -t dna`).
5. Genera `metrics.tsv` (`seqkit fx2tab -n -l -g`) e `stats.txt` (`seqkit stats`).
6. Scrivi `test_extract_regions.bats` usando `$BATS_TEST_TMPDIR` come `-o` per ogni test, poi valida con `shellcheck` + `bats`.

</details>

---

## Documentazione utile

- [SeqKit Usage (`stats`, `seq`, `fx2tab`)](https://bioinf.shenwei.me/seqkit/usage/)
- [Samtools `faidx` Manual](https://www.htslib.org/doc/samtools-faidx.html)
- [BEDTools `getfasta` Manual](https://bedtools.readthedocs.io/en/latest/content/tools/getfasta.html)
- [Bats-core Writing Tests](https://bats-core.readthedocs.io/en/stable/writing-tests.html)
- [ShellCheck Wiki](https://www.shellcheck.net/wiki/)
