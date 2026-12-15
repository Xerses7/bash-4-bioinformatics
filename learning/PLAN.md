# Learning Plan: BASH per la Bioinformatica delle Sequenze

## Learner Profile
- **Level:** Basi BASH non strutturate + esperienza pratica con dati biologici (FASTA, BLAST, Galaxy)
- **Goal:** Padroneggiare BASH (da zero fino a pipeline production-ready e testate) e contemporaneamente capire i fondamenti computazionali della bioinformatica delle sequenze
- **Timeline:** A proprio ritmo (consigliato: 30–60 minuti a sessione + 10–15 minuti di ripetizione pratica sui moduli precedenti)
- **Approccio:** Doppio binario — ogni modulo insegna concetti BASH e concetti bioinformatici correlati, con spiegazione di ogni comando usato, link alla documentazione ufficiale ed esercizi pratici integrati nella lezione

---

## Come funziona questo corso

Ogni modulo include:

1. **Parte 1 — BASH:** concetti, sintassi e meccanica dei comandi con esempi chiari
2. **Parte 2 — Bioinformatica:** il problema biologico/computazionale applicato con gli stessi strumenti
3. **Riferimento rapido dei comandi:** tabella con **ogni singolo comando e flag** usato nella lezione + link alla documentazione ufficiale
4. **Esercizi rapidi (in lezione):** 3–4 micro-esercizi progressivi per fissare subito i concetti (con suggerimenti nascosti, senza soluzioni pronte)
5. **Esercizio completo (`exercises/ex-XX-*.md`):** scenario realistico di laboratorio da risolvere in autonomia
6. **Documentazione e approfondimenti:** link ufficiali (GNU, NCBI, specifiche formati, wiki) e comandi `man`/`help` per esplorare oltre la lezione

---

## Roadmap (12 Moduli)

### Fase 1 — Fondamenti della Shell e Dati FASTA

#### Modulo 1: La shell e i comandi base | Il formato FASTA
- **Durata stimata:** 45–60 min
- **BASH:** Navigare il filesystem (`pwd`, `ls`, `cd`), gestire file (`mkdir`, `touch`, `cp`, `mv`, `rm`, `chmod`), leggere file (`cat`, `head`, `tail`, `less`, `wc`), consultare manuali (`man`, `help`, `which`, `file`)
- **Bio:** Struttura e anatomia di un file FASTA/multi-FASTA, estensioni (`.fa`, `.fna`, `.faa`), caratteri IUPAC ambigui, ispezione rapida con `grep`
- **File:** [module-01-shell-fasta.md](module-01-shell-fasta.md)
- **Esercizio:** [exercises/ex-01-shell-fasta.md](exercises/ex-01-shell-fasta.md)
- **Stato:** ✅ Completato

#### Modulo 2: Variabili | Metadati delle sequenze
- **Durata stimata:** 45–60 min
- **BASH:** Variabili e quoting (`"$var"`, `"${var}"`), aritmetica `$(( ))`, command substitution `$(...)`, variabili speciali (`$0`, `$1`, `$#`, `$@`, `$?`, `$$`), `basename`, `dirname`, `date`, anteprima `cut` e `sed`
- **Bio:** Header FASTA strutturati, prefissi accession NCBI RefSeq/UniProt (`NM_`, `NP_`, `NC_`, `XM_`, `XP_`, `sp|`, `tr|`), estrazione automatica di metadati e naming riproducibile
- **File:** [module-02-variabili-metadati.md](module-02-variabili-metadati.md)
- **Esercizio:** [exercises/ex-02-variabili-metadati.md](exercises/ex-02-variabili-metadati.md)
- **Stato:** ✅ Completato

#### Modulo 3: I/O, Redirect e Pipe | Filtrare dataset di sequenze
- **Durata stimata:** 60 min
- **BASH:** Canali `stdin`/`stdout`/`stderr`, redirect (`>`, `>>`, `2>`, `2>&1`, `<`, `/dev/null`), pipe `|`, `tee`, `sort`, `uniq`, `cut`, `grep` (`-i`, `-o`, `-c`)
- **Bio:** Streaming riga per riga su file FASTA da gigabyte, filtraggio per specie/gene, concatenazione sicura di multi-FASTA, separazione tra dati e log di errore
- **File:** [module-03-io-pipe-filtri.md](module-03-io-pipe-filtri.md)
- **Esercizio:** [exercises/ex-03-io-pipe-filtri.md](exercises/ex-03-io-pipe-filtri.md)
- **Stato:** ✅ Completato

#### Modulo 4: Condizionali | Controllo qualità delle sequenze
- **Durata stimata:** 60 min
- **BASH:** `if`/`elif`/`else`/`fi`, `test` (`[ ]`) vs `[[ ]]`, test su file (`-f`, `-d`, `-e`, `-s`, `-r`, `-w`, `-x`), stringhe (`=`, `!=`, `-z`, `-n`), numeri (`-eq`, `-ne`, `-lt`, `-gt`, `-le`, `-ge`), operatori `&&`, `||`, `!`, `exit`
- **Bio:** Quality Control (QC) basilare FASTA: esistenza, integrità, presenza header, soglia minima sequenze, rilevamento caratteri ambigui (`N`/`X`), distinzione errori bloccanti vs warning
- **File:** [module-04-condizionali-qc.md](module-04-condizionali-qc.md)
- **Esercizio:** [exercises/ex-04-condizionali-qc.md](exercises/ex-04-condizionali-qc.md)
- **Stato:** ✅ Completato

#### Modulo 5: Loop | Elaborazione batch di sequenze
- **Durata stimata:** 60–75 min
- **BASH:** `for` su liste, glob (`*.fasta` + guardia `[ -e "$f" ] || continue`), brace expansion (`{1..N}`), stile C `(( ))`, `while IFS= read -r`, `break`/`continue`, `tr`, `wc -c`, `printf`/`echo -e`
- **Bio:** Elaborazione batch di cartelle multi-FASTA, generazione report TSV, QC batch con contatori, iterazione su liste di accession NCBI
- **File:** [module-05-loop-batch.md](module-05-loop-batch.md)
- **Esercizio:** [exercises/ex-05-loop-batch.md](exercises/ex-05-loop-batch.md)
- **Stato:** ✅ Completato

---

### Fase 2 — Modularità, CLI e Parsing Avanzato

#### Modulo 6: Funzioni | Strumenti riutilizzabili per sequenze
- **Durata stimata:** 60–75 min
- **BASH:** Definizione funzioni, parametri posizionali, `return` vs `echo`, `local` (e prevenzione del bug ShellCheck SC2155), here-string (`<<<`), `source` / `.`, errori su `stderr` (`>&2`)
- **Bio:** Progettazione di una libreria riutilizzabile `fasta_lib.sh` (`conta_sequenze`, `valida_fasta`, `estrai_header`, `lunghezza_totale`, `lunghezza_media`, `report_fasta`)
- **File:** [module-06-funzioni-tools.md](module-06-funzioni-tools.md)
- **Esercizio:** [exercises/ex-06-funzioni-tools.md](exercises/ex-06-funzioni-tools.md)
- **Stato:** 📝 Da completare

#### Modulo 7: Script robusti | Pipeline da riga di comando
- **Durata stimata:** 75 min
- **BASH:** Shebang portabile (`#!/usr/bin/env bash`), `usage()`, `getopts`, `case ... esac`, `shift $(( OPTIND - 1 ))`, `exec > "$output"`, convenzioni exit code (`0`, `1`, `2`, `126`, `127`)
- **Bio:** Costruire tool CLI componibili in stile Unix (`-m`, `-o`, `-v`, `-h`) come `samtools`/`seqkit`, pronti per pipeline e workflow manager (Snakemake, Nextflow)
- **File:** [module-07-script-pipeline.md](module-07-script-pipeline.md)
- **Esercizio:** [exercises/ex-07-script-pipeline.md](exercises/ex-07-script-pipeline.md)
- **Stato:** 📝 Da completare

#### Modulo 8: Stringhe e array | Manipolazione diretta di sequenze
- **Durata stimata:** 75–90 min
- **BASH:** Parameter Expansion (`${#var}`, `${var:pos:len}`, `${var%suf}`, `${var#pre}`, `${var//a/b}`, `${var^^}`/`${var,,}`), array indicizzati, array associativi (`declare -A`, `[[ -v ... ]]`), `IFS` + `read -ra`, `awk` per calcoli decimali
- **Bio:** Parsing FASTA multi-riga in puro BASH, calcolo GC content, reverse complement, composizione nucleotidica; quando passare a `seqkit` o BioPython
- **File:** [module-08-stringhe-sequenze.md](module-08-stringhe-sequenze.md)
- **Esercizio:** [exercises/ex-08-stringhe-sequenze.md](exercises/ex-08-stringhe-sequenze.md)
- **Stato:** 📝 Da completare

#### Modulo 9: grep, sed, awk | Parsing di formati bioinformatici
- **Durata stimata:** 90 min
- **BASH:** `grep` con regex (`-E`, `-P`, `-F`, `-o`, `-v`, `-n`), `sed` (`s///g`, indirizzi, `/pat/d`, `-n`, `-i`), `awk` (`-F`, `BEGIN`/`END`, `OFS`, `NR`, `NF`, array associativi), `sort -k`, `comm -12`/`-23`
- **Bio:** Parsing di annotazioni **GFF3** (9 colonne, 1-based), intervalli **BED** (0-based half-open), risultati **BLAST tabular (`-outfmt 6`)**, estrazione best hit e intersezione di liste di geni
- **File:** [module-09-grep-sed-awk-formati.md](module-09-grep-sed-awk-formati.md)
- **Esercizio:** [exercises/ex-09-grep-sed-awk-formati.md](exercises/ex-09-grep-sed-awk-formati.md)
- **Stato:** 📝 Da completare

---

### Fase 3 — Produzione, NGS e Strumenti Bioinformatici Reali

#### Modulo 10: Best practice e debugging | Pipeline production-ready
- **Durata stimata:** 90 min
- **BASH:** `set -euo pipefail`, logging strutturato con `date` e `tee -a`, `mktemp -d`, `trap` (`EXIT`, `ERR`, `INT`, `TERM`) e `$LINENO`, valori di default (`${var:-default}`), `shellcheck`, debugging con `set -x` / `bash -x`, tracciamento versione con `git rev-parse`
- **Bio:** Architettura completa di una pipeline riproducibile (Validazione → QC → Filtraggio → Analisi → Report TSV/TXT + log auditabile)
- **File:** [module-10-best-practice-pipeline.md](module-10-best-practice-pipeline.md)
- **Esercizio:** [exercises/ex-10-best-practice-pipeline.md](exercises/ex-10-best-practice-pipeline.md)
- **Stato:** 📝 Da completare

#### Modulo 11: File compressi, `find`, `xargs` e parallelizzazione | Il formato FASTQ e dataset NGS
- **Durata stimata:** 75–90 min
- **BASH:** Lavorare su file compressi senza decomprimerli (`gzip`, `gunzip`, `zcat`, `zgrep`, `zless`), ricerca ricorsiva (`find` + `-print0`), esecuzione batch parallela (`xargs -0 -P`, GNU `parallel`), `paste` e `column -t`, aritmetica decimale con `bc`
- **Bio:** Anatomia del formato **FASTQ** (4 righe per read), qualità **Phred+33** (Q20 = 99%, Q30 = 99.9%), conteggio read e QC rapido su `.fastq.gz`, conversione FASTQ → FASTA, elaborazione parallela di campioni NGS
- **File:** [module-11-compressi-find-fastq.md](module-11-compressi-find-fastq.md)
- **Esercizio:** [exercises/ex-11-compressi-find-fastq.md](exercises/ex-11-compressi-find-fastq.md)
- **Stato:** 📝 Da completare

#### Modulo 12: Strumenti bioinformatici CLI e testing automatizzato | `seqkit`, `samtools`, `bedtools` e `bats`
- **Durata stimata:** 90 min
- **BASH:** Integrare tool esterni in pipeline BASH robuste, verifica prerequisiti con `command -v`, test automatizzati per script BASH con **Bats** (`@test`, `run`, `$status`, `$output`, `$BATS_TEST_TMPDIR`), linting continuo con `shellcheck`
- **Bio:** Operazioni ad alte prestazioni con **`seqkit`** (`stats`, `seq`, `grep`, `fx2tab`, `fq2fa`), indicizzazione ed estrazione regioni FASTA con **`samtools faidx`**, operazioni su intervalli genomici con **`bedtools`** (`getfasta`, `intersect`, `merge`)
- **File:** [module-12-tool-bio-testing.md](module-12-tool-bio-testing.md)
- **Esercizio:** [exercises/ex-12-tool-bio-testing.md](exercises/ex-12-tool-bio-testing.md)
- **Stato:** 📝 Da completare

---

## Risorse consigliate e documentazione ufficiale

### BASH e strumenti GNU/POSIX
- [GNU Bash Reference Manual](https://www.gnu.org/software/bash/manual/bash.html) — manuale ufficiale completo della shell BASH
- [GNU Coreutils Manual](https://www.gnu.org/software/coreutils/manual/coreutils.html) — documentazione ufficiale di `ls`, `cp`, `mv`, `rm`, `cat`, `head`, `tail`, `wc`, `sort`, `uniq`, `cut`, `tr`, `tee`, `basename`, `dirname`, `date`, `mktemp`, `comm`, `paste`
- [GNU Grep Manual](https://www.gnu.org/software/grep/manual/grep.html) — riferimento ufficiale per `grep` e regex
- [GNU Sed Manual](https://www.gnu.org/software/sed/manual/sed.html) — riferimento ufficiale per `sed`
- [GNU Awk (gawk) User's Guide](https://www.gnu.org/software/gawk/manual/gawk.html) — guida ufficiale completa a `awk`
- [GNU Findutils Manual](https://www.gnu.org/software/findutils/manual/html_mono/find.html) — documentazione ufficiale per `find` e `xargs`
- [explainshell.com](https://explainshell.com) — scompone e spiega interattivamente qualsiasi comando e flag
- [ShellCheck Wiki](https://www.shellcheck.net/wiki/) — guida dettagliata a ogni warning/errore (`SC2086`, `SC2155`, `SC2064`, ecc.)
- [Bats-core Documentation](https://bats-core.readthedocs.io/en/stable/) — testing automatizzato per script BASH

### Bioinformatica delle sequenze e formati
- [NCBI FASTA Format Specification](https://www.ncbi.nlm.nih.gov/genbank/fastaformat/) — specifiche del formato FASTA
- [NCBI RefSeq Accession Prefixes](https://www.ncbi.nlm.nih.gov/books/NBK21091/table/ch18.T.refseq_accession_numbers_and_mole/) — significato dei prefissi `NM_`, `NP_`, `NC_`, `XM_`, `XP_`
- [Sequence Ontology GFF3 Specification](https://github.com/The-Sequence-Ontology/Specifications/blob/master/gff3.md) — specifica ufficiale GFF3
- [UCSC Genome Browser — BED Format](https://genome.ucsc.edu/FAQ/FAQformat.html#format1) — specifica ufficiale BED (coordinate 0-based half-open)
- [NCBI BLAST+ Command Line User Manual](https://www.ncbi.nlm.nih.gov/books/NBK279690/) — colonne `-outfmt 6` e opzioni BLAST+
- [FASTQ Format & Phred Quality Scores (Wikipedia / Cock et al., NAR 2010)](https://academic.oup.com/nar/article/38/6/1767/3112533) — specifica storica e dettagli su Phred+33
- [SeqKit Official Docs](https://bioinf.shenwei.me/seqkit/) — documentazione e ricette per `seqkit`
- [Samtools Manual](https://www.htslib.org/doc/samtools.html) — riferimento ufficiale `samtools`
- [BEDTools Documentation](https://bedtools.readthedocs.io/en/latest/) — guida e diagrammi per `bedtools`
- [Rosalind.info](https://rosalind.info) — problemi di bioinformatica di difficoltà crescente

---

## Consigli di studio (per memorizzare davvero)

1. **Scrivi sempre da zero:** leggere un comando non basta a memorizzarlo. Dopo ogni modulo, prova gli **Esercizi rapidi** direttamente nel terminale e riscrivi periodicamente gli script a memoria senza guardare gli appunti.
2. **Usa `man <comando>` e `help <builtin>`:** prima di cercare su Google, abituati a interrogare la documentazione integrata nel terminale (es. `man grep`, `help test`, `seqkit stats -h`).
3. **Linta ogni script con `shellcheck`:** fin dal Modulo 2, passa i tuoi script in `shellcheck` per trasformare le buone abitudini (`"$var"`, `set -euo pipefail`, `local`) in memoria muscolare.
4. **Ambiente coerente tra Linux e Windows:** su Windows usa **WSL2 (Ubuntu)** (o l'ambiente cloud del progetto) per avere gli stessi comandi, gli stessi tool (`seqkit`, `samtools`, `bedtools`, `shellcheck`, `bats`) e fine riga Unix (`LF`).
