# Esercizio 11: QC batch su dataset FASTQ compressi (`.fastq.gz`)

## Modulo correlato
[module-11-compressi-find-fastq.md](../module-11-compressi-find-fastq.md)

## Difficoltà
Medium–Hard

---

## Scenario

Hai ricevuto dal centro di sequenziamento una cartella `ngs_run/` con sottocartelle per più campioni paired-end (`R1` e `R2`) compressi in `.fastq.gz`. Prima di avviare l'allineamento, devi scrivere lo script `ngs_qc.sh` che verifica l'integrità di tutti i file compressi senza decomprimerli su disco, controlla che i record siano multipli di 4, verifica la corrispondenza `R1`/`R2` e genera un report TSV allineato.

---

## Setup — crea i file di test

```bash
mkdir -p ngs_run/campione_01 ngs_run/campione_02 ngs_run/campione_03

# Campione 01: paired-end integro (2 read per lato, uno ha '@' nella riga qualità!)
cat << 'EOF' | gzip > ngs_run/campione_01/campione_01_R1.fastq.gz
@READ1_1
ATGCGATCGTAGCTAGCTAG
+
IIIIIIIIIIIIIIIIIIII
@READ1_2
GGGCCCAAATTTGGGCCCAA
+
@@@@IIII????5555IIII
EOF
cp ngs_run/campione_01/campione_01_R1.fastq.gz ngs_run/campione_01/campione_01_R2.fastq.gz

# Campione 02: mismatch paired-end (R1 ha 2 read, R2 ha 1 solo read)
cp ngs_run/campione_01/campione_01_R1.fastq.gz ngs_run/campione_02/campione_02_R1.fastq.gz
cat << 'EOF' | gzip > ngs_run/campione_02/campione_02_R2.fastq.gz
@READ2_1
ATGCGATCGTAGCTAGCTAG
+
IIIIIIIIIIIIIIIIIIII
EOF

# Campione 03: FASTQ troncato (solo 3 righe, non multiplo di 4)
cat << 'EOF' | gzip > ngs_run/campione_03/campione_03_R1.fastq.gz
@READ3_1
ATGCGATCGTAGCTAGCTAG
+
EOF
cp ngs_run/campione_01/campione_01_R2.fastq.gz ngs_run/campione_03/campione_03_R2.fastq.gz
```

---

## Task

Scrivi lo script `ngs_qc.sh <cartella_ngs> <report.tsv>` che:

1. Usa `#!/usr/bin/env bash` e `set -euo pipefail`.
2. Trova tutti i file `*_R1.fastq.gz` ricorsivamente sotto `<cartella_ngs>` con `find`.
3. Per ogni campione (`R1` e il corrispondente `R2`):
   - Verifica l'integrità gzip (`gzip -t`) di `R1` e `R2`.
   - Conta le righe in streaming (`gzip -dc | wc -l`) senza creare file decompressi.
   - Verifica che sia `R1` sia `R2` abbiano un numero di righe multiplo di 4 (`% 4 == 0`).
   - Calcola il numero di read (`righe / 4`) e la lunghezza media dei read di `R1` con `awk`.
   - Verifica che `reads_R1 == reads_R2` (stato `OK`, altrimenti `MISMATCH` o `TRONCATO` o `CORROTTO`).
4. Scrive i risultati in `<report.tsv>` con intestazione:
   `Campione	Reads_R1	Reads_R2	Media_bp_R1	Stato`
5. Stampa a schermo la tabella ben allineata con `column -t -s $'\t'`.
6. Bonus: usa `find ... -print0 | xargs -0 -n 1 -P 2 gzip -t` come pre-check parallelo su tutti i `.fastq.gz`.

---

## Requisiti

- [ ] Nessun file `.fastq` decompresso viene lasciato su disco
- [ ] Il conteggio dei read **non** usa `zgrep -c "^@"` (altrimenti `campione_01` darebbe 3 invece di 2!)
- [ ] `campione_01` → `OK`, `campione_02` → `MISMATCH`, `campione_03` → `TRONCATO`
- [ ] `shellcheck ngs_qc.sh` supera senza errori

---

## Hints

<details>
<summary>Hint 1 — derivare il percorso R2 dal percorso R1</summary>

Puoi usare la Parameter Expansion del Modulo 8:
```bash
r2="${r1/_R1.fastq.gz/_R2.fastq.gz}"
campione=$(basename "$r1" _R1.fastq.gz)
```

</details>

<details>
<summary>Hint 2 — iterare in sicurezza sull'output di find</summary>

Per evitare problemi con spazi nei percorsi:
```bash
while IFS= read -r -d '' r1; do
    ...
done < <(find "$ngs_dir" -type f -name "*_R1.fastq.gz" -print0 | sort -z)
```

</details>

<details>
<summary>Hint 3 — lunghezza media con awk in streaming</summary>

```bash
media_bp=$(gzip -dc "$r1" | awk 'NR % 4 == 2 { n++; s += length($0) } END { if (n > 0) printf "%.1f", s/n; else print "0.0" }')
```

</details>

---

## Solution Outline

<details>
<summary>Mostra la traccia della soluzione</summary>

1. Valida `$# -eq 2` e che `$1` sia una directory (`-d`).
2. Scrivi l'header TSV in `$2` con `printf`.
3. Itera sui file `*_R1.fastq.gz` trovati con `find ... -print0`.
4. Ricava `r2` e `campione`; controlla in ordine: esistenza `r2`, `gzip -t` su entrambi, `righe % 4 == 0` su entrambi, `reads_r1 == reads_r2`.
5. Appendi la riga TSV al report e, alla fine, visualizzalo con `column -t -s $'\t' "$report"`.

</details>

---

## Documentazione utile

- [GNU Gzip Manual](https://www.gnu.org/software/gzip/manual/gzip.html)
- [GNU Findutils Manual (`find` & `xargs`)](https://www.gnu.org/software/findutils/manual/html_mono/find.html)
- [GNU Awk Manual](https://www.gnu.org/software/gawk/manual/gawk.html)
