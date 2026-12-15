# Modulo 1: La shell e i comandi base | Il formato FASTA

## Obiettivo
Navigare il filesystem da terminale, usare i comandi di gestione e ispezione base, consultare la documentazione integrata, e capire la struttura del formato FASTA — il formato universale per le sequenze biologiche.

## Prerequisiti
Nessuno — è il punto di partenza.

---

## Parte 1 — BASH: La shell e i comandi base

### Cos'è la shell?

La shell è un programma che riceve comandi testuali e li esegue. BASH (*Bourne Again SHell*) è la shell più diffusa su Linux e macOS (e su Windows tramite WSL2).

Quando apri un terminale, stai parlando con la shell. Ogni riga che digiti ha di solito la forma:

```bash
comando [opzioni/flag] [argomenti]
```

In bioinformatica, la shell è lo strumento di lavoro principale: la maggior parte dei tool (BLAST, `samtools`, `bwa`, `bedtools`, `seqkit`...) si usa dalla riga di comando. Automatizzare le analisi significa scrivere script BASH.

### Orientarsi nel filesystem

```bash
pwd          # stampa la cartella corrente (Print Working Directory)
ls           # elenca i file nella cartella corrente
ls -l        # lista dettagliata (permessi, proprietario, dimensione, data)
ls -lh       # come -l ma con dimensioni leggibili (es. 2.4M invece di 2457600)
ls -la       # include anche i file nascosti (quelli che iniziano con .)
```

### Spostarsi tra cartelle

```bash
cd /percorso/assoluto     # vai a un percorso preciso
cd cartella               # vai in una sottocartella
cd ..                     # sali di un livello (cartella padre)
cd -                      # torna alla cartella precedente
cd ~                      # vai nella tua home directory
```

**Percorso assoluto vs relativo:**
- `/home/dario/dati/sequenze` → **assoluto** (parte dalla radice `/`)
- `dati/sequenze` → **relativo** (parte dalla cartella corrente `.`)

### Creare, copiare, spostare, permessi e cancellare

```bash
mkdir dati-sequenze               # crea una cartella
mkdir -p analisi/fasta/raw        # crea l'intera catena di cartelle (non fallisce se esiste già)
touch sequenze.fasta              # crea un file vuoto (o aggiorna la data di modifica)
cp sequenze.fasta backup.fasta    # copia un file
cp -r dati/ dati_backup/          # copia ricorsivamente un'intera cartella
mv sequenze.fasta dati-sequenze/  # sposta un file in una cartella (o lo rinomina)
chmod +x script.sh                # rende uno script eseguibile
rm file.txt                       # cancella un file — DEFINITIVO, non va nel cestino
rm -r cartella/                   # cancella una cartella e tutto il suo contenuto
```

### Leggere e ispezionare un file

```bash
cat sequenze.fasta                # stampa tutto il file (usalo solo su file piccoli)
head -n 5 sequenze.fasta          # prime 5 righe (forma breve: head -5)
tail -n 5 sequenze.fasta          # ultime 5 righe (forma breve: tail -5)
less sequenze.fasta               # sfoglia interattivamente (frecce, /testo per cercare, q per uscire)
wc -l sequenze.fasta              # conta le righe totali (-w parole, -c byte)
wc -l < sequenze.fasta            # conta le righe stampando SOLO il numero (senza il nome file)
file sequenze.fasta               # identifica il tipo di file (testo ASCII, gzip, binario...)
```

### Scrivere uno script e leggere un file passato come argomento (`$1`)

Quando metti più comandi in un file `.sh` per ripeterli su file FASTA diversi senza riscriverli ogni volta, passi il file **come argomento** sulla riga di comando:

```bash
bash ispeziona.sh sequenze.fasta
# oppure, dopo chmod +x ispeziona.sh:
./ispeziona.sh sequenze.fasta
```

Dentro lo script, **`"$1"`** rappresenta il **primo argomento** passato al comando (in questo caso `sequenze.fasta`). Mettilo sempre tra virgolette doppie (`"$1"`) così funziona anche se il percorso contiene spazi:

```bash
#!/usr/bin/env bash
# ispeziona.sh — esempio: bash ispeziona.sh sequenze.fasta

echo "File ricevuto: $1"
echo "Sequenze: $(grep -c "^>" "$1")"
echo "Righe totali: $(wc -l < "$1")"
grep "^>" "$1"
```

- `#!/usr/bin/env bash` (*shebang*): dice al sistema di eseguire lo script con BASH.
- `echo "testo"`: stampa una riga di testo su schermo.
- `$(comando)`: esegue il comando tra parentesi e inserisce il suo risultato dentro la stringa di `echo` (approfondiremo variabili e `$(...)` nel [Modulo 2](module-02-variabili-metadati.md)).
- `wc -l < "$1"`: il simbolo `<` passa il file come input a `wc` così viene stampato **solo il numero** (es. `11`) invece di `11 sequenze.fasta`.

### Consultare la documentazione dal terminale

Non serve ricordare a memoria ogni flag — impara a interrogare la shell stessa:

```bash
man ls                 # apre il manuale completo di ls (q per uscire, /flag per cercare)
ls --help              # riepilogo rapido delle opzioni (funziona per quasi tutti i tool GNU)
help cd                # documentazione dei comandi built-in di BASH (cd, pwd, echo...)
which grep             # mostra il percorso dell'eseguibile (in alternativa: type grep)
```

---

## Parte 2 — Bioinformatica: Il formato FASTA

### Cos'è FASTA?

FASTA è il formato più semplice e universale per rappresentare sequenze biologiche (DNA, RNA, proteine). Nato negli anni '80 con il tool FASTA di William Pearson, oggi è lo standard de facto accettato da quasi tutti i software di bioinformatica: BLAST, Clustal, MUSCLE, `samtools`, `bedtools`, `seqkit`, e decine di altri.

### Struttura di un record FASTA

Un file FASTA è composto da **record**. Ogni record ha due parti:

```text
>NP_005339.2 heat shock protein 70 kDa [Homo sapiens]
MAKAAAIGIDLGTTYSCVGVFQHGKVEIIANDQGNRTTPSYVAFTDTERLIGDAAKNQVAMNPTNTVFDAK
RLIGRKFGDPVVQSDMKHWPFQVVNDAGRPKVQVEYKGEEKSTGASIELDSSGKLLTKVNSIFEFLKKNN
```

1. **Header line**: inizia **sempre** con `>`, seguita dall'identificatore (prima parola fino allo spazio) e (opzionalmente) da una descrizione
2. **Sequenza**: una o più righe di caratteri (`A T C G` per DNA, single-letter code per proteine), tradizionalmente wrappate a 60–80 caratteri per riga

### Multi-FASTA

Un file può contenere **molte sequenze** (multi-FASTA), una dopo l'altra:

```text
>NP_005339.2 HSP70 member 1A [Homo sapiens]
MAKAAAIGIDLGTTYSCVGVFQHGKVEIIANDQGNRTTPSYVAFTDTERLIGDAAK
>NP_031381.2 heat shock protein 1 [Mus musculus]
MAKAAAIGIDLGTTYSCVGVFQHGKVEIIANDQGNRTTPSYVAFTDTERLIGDAAK
>XP_524525.2 heat shock protein 70 [Pan troglodytes]
MAKAAAIGIDLGTTYSCVGVFQHGKVEIIANDQGNRTTPSYVAFTDTERLIGDAAK
```

I database come UniProt o NCBI `nr` distribuiscono milioni di sequenze in un unico file FASTA di questo tipo.

### Ispezione di un file FASTA dalla shell

Quando ricevi un file FASTA, le prime domande sono quasi sempre le stesse:
- Quante sequenze contiene?
- Di che organismi/geni si tratta?
- Quanto è grande il file?

Con i comandi che hai appena imparato puoi rispondere in pochi secondi:

```bash
# Vedere le prime righe (header + inizio sequenze)
head -n 20 sequenze.fasta

# Contare le sequenze — ogni record inizia con >
grep -c "^>" sequenze.fasta

# Vedere solo gli header
grep "^>" sequenze.fasta

# Contare le righe totali
wc -l sequenze.fasta

# Controllare dimensione e tipo di file
ls -lh sequenze.fasta
file sequenze.fasta

# Sfogliare senza aprire un editor
less sequenze.fasta
```

Il pattern `"^>"` usa una **regex minima**: `^` significa "inizio riga". Questo assicura che tu trovi solo le righe header e non un eventuale `>` all'interno di una descrizione. Le regex le approfondiamo nel [Modulo 9](module-09-grep-sed-awk-formati.md).

### Estensioni comuni

| Estensione | Contenuto tipico |
|------------|-----------------|
| `.fasta`, `.fa` | generico (DNA, RNA o proteine) |
| `.fna` | nucleotidi (DNA/RNA, *FASTA nucleic acid*) |
| `.faa` | aminoacidi (proteine, *FASTA amino acid*) |
| `.ffn` | sequenze nucleotidiche di regioni codificanti (CDS/geni) |
| `.frn` | sequenze di RNA non codificante (rRNA, tRNA) |

### Caratteri speciali nelle sequenze

- **DNA standard:** `A`, `T`, `C`, `G` (in RNA `U` al posto di `T`)
- **Caratteri IUPAC ambigui:** `N` = qualsiasi nucleotide, `R` = A o G (purine), `Y` = C o T (pirimidine), ecc.
- **Proteine:** i 20 aminoacidi standard + `X` (qualsiasi aminoacido) + `*` (stop codon)

Un file con molte `N` nelle sequenze è spesso sintomo di sequenziamento di bassa qualità o regioni genomiche non risolte (gap nell'assembly).

---

## Riferimento rapido dei comandi

| Comando | Flag usati nella lezione | Cosa fa | Documentazione ufficiale |
|---|---|---|---|
| `pwd` | — | Stampa il percorso assoluto della cartella corrente | [GNU Bash — `pwd`](https://www.gnu.org/software/bash/manual/html_node/Bourne-Shell-Builtins.html#index-pwd) |
| `ls` | `-l` (dettagli), `-h` (dimensioni leggibili), `-a` (file nascosti) | Elenca file e cartelle | [GNU Coreutils — `ls`](https://www.gnu.org/software/coreutils/manual/html_node/ls-invocation.html) |
| `cd` | `..` (su), `-` (precedente), `~` (home) | Cambia la cartella di lavoro corrente (built-in) | [GNU Bash — `cd`](https://www.gnu.org/software/bash/manual/html_node/Bourne-Shell-Builtins.html#index-cd) |
| `mkdir` | `-p` (crea cartelle intermedie, no errore se esiste) | Crea una o più cartelle | [GNU Coreutils — `mkdir`](https://www.gnu.org/software/coreutils/manual/html_node/mkdir-invocation.html) |
| `touch` | — | Crea un file vuoto o aggiorna il timestamp | [GNU Coreutils — `touch`](https://www.gnu.org/software/coreutils/manual/html_node/touch-invocation.html) |
| `cp` | `-r` (ricorsivo per cartelle) | Copia file o cartelle | [GNU Coreutils — `cp`](https://www.gnu.org/software/coreutils/manual/html_node/cp-invocation.html) |
| `mv` | — | Sposta o rinomina file e cartelle | [GNU Coreutils — `mv`](https://www.gnu.org/software/coreutils/manual/html_node/mv-invocation.html) |
| `chmod` | `+x` (aggiunge permesso di esecuzione) | Modifica i permessi di un file | [GNU Coreutils — `chmod`](https://www.gnu.org/software/coreutils/manual/html_node/chmod-invocation.html) |
| `rm` | `-r` (ricorsivo su cartelle) | Elimina definitivamente file o cartelle | [GNU Coreutils — `rm`](https://www.gnu.org/software/coreutils/manual/html_node/rm-invocation.html) |
| `cat` | — | Legge e stampa l'intero contenuto di uno o più file | [GNU Coreutils — `cat`](https://www.gnu.org/software/coreutils/manual/html_node/cat-invocation.html) |
| `head` | `-n N` (prime `N` righe, default 10) | Stampa l'inizio di un file | [GNU Coreutils — `head`](https://www.gnu.org/software/coreutils/manual/html_node/head-invocation.html) |
| `tail` | `-n N` (ultime `N` righe, default 10) | Stampa la fine di un file | [GNU Coreutils — `tail`](https://www.gnu.org/software/coreutils/manual/html_node/tail-invocation.html) |
| `less` | `/pattern` (cerca), `q` (esci) | Paginatore interattivo per file grandi | [GNU `less` Manual](https://greenwoodsoftware.com/less/faq.html) |
| `wc` | `-l` (righe), `-l < file` (solo numero), `-w` (parole), `-c` (byte) | Conta righe, parole o byte di un file | [GNU Coreutils — `wc`](https://www.gnu.org/software/coreutils/manual/html_node/wc-invocation.html) |
| `file` | — | Rileva il formato reale di un file (testo, gzip, binario) | [`file(1)` Linux Man Page](https://man7.org/linux/man-pages/man1/file.1.html) |
| `grep` | `-c` (conta righe corrispondenti) | Cerca righe che corrispondono a un pattern | [GNU Grep Manual](https://www.gnu.org/software/grep/manual/html_node/Command_002dline-Options.html) |
| `echo` | `echo "testo $1"` | Stampa testo (e valori espansi) su stdout | [GNU Bash — `echo`](https://www.gnu.org/software/bash/manual/html_node/Bash-Builtins.html#index-echo) |
| `"$1"` / `$(cmd)` | `bash script.sh file.fasta` | Legge il primo argomento passato allo script / inserisce l'output di un comando | [GNU Bash — Positional Parameters](https://www.gnu.org/software/bash/manual/html_node/Positional-Parameters.html) |
| `man` / `help` / `which` | `--help` | Consultano manuali di sistema, built-in e percorsi comandi | [GNU Bash — `help`](https://www.gnu.org/software/bash/manual/html_node/Bash-Builtins.html#index-help) |

---

## Esercizi rapidi (in lezione)

Prima di passare all'esercizio completo, esegui questi micro-esercizi nel terminale per fissare i comandi nella memoria muscolare.

**Setup rapido:**
```bash
mkdir -p /tmp/m01_lab
cat > /tmp/m01_lab/mini.fna << 'EOF'
>SEQ01 BRCA1 Homo sapiens
ATGGATTTATCTGCTCTTCGCGTTGAAGAAGTACAAAATGTCATTAATGCTATGCAGAAAATCTTAGAGT
GTCCCATCTGTCTGGAGTTGATCAAGGAACCTGTCTCCACAAAGTGTGACCACATATTTTGCAAATTTTG
>SEQ02 TP53 Homo sapiens
ATGGAGGAGCCGCAGTCAGATCCTAGCGGTAAGCGTGAGCTATTTCGGAGCAGCTTCTGGACAGGAGGT
>SEQ03 EGFR Mus musculus
ATGCGACCCTCCGGGACGGCCGGGGCAGCGCTNNNGCGCTGCTGGCTGCGCTCTGCCCGGCGAGTCGGG
EOF
```

1. **Navigazione e ispezione:** spostati in `/tmp/m01_lab`, verifica dove sei, controlla la dimensione leggibile e il tipo reale di `mini.fna`.
2. **Conteggio e lettura mirata:** senza aprire un editor, trova (a) il numero di sequenze, (b) il numero totale di righe, (c) solo gli header, e (d) le ultime 2 righe del file.
3. **Copia e organizzazione:** crea in un solo comando la gerarchia `raw/dna`, copia `mini.fna` al suo interno con il nome `campione_01.fna`, e verifica che il file originale esista ancora.
4. **Esplora `man`:** usando `grep --help` o `man grep`, scopri quale flag mostra anche il **numero di riga** accanto a ogni header `^>` trovato, poi provalo su `mini.fna`.

<details>
<summary>Suggerimenti per gli esercizi rapidi</summary>

- **1:** combina `cd`, `pwd`, `ls -lh` e `file`.
- **2:** usa `grep -c "^>"`, `wc -l`, `grep "^>"` e `tail -n 2`.
- **3:** `mkdir -p` crea cartelle annidate; `cp` mantiene il file sorgente (a differenza di `mv`).
- **4:** cerca l'opzione `--line-number` nell'help di `grep`.

</details>

---

## Key Takeaways

**BASH:**
- `pwd`, `ls`, `cd` — i tre comandi di navigazione fondamentali
- `mkdir -p`, `touch`, `cp`, `mv`, `chmod +x`, `rm` — gestione file e cartelle (`rm` è definitivo)
- `cat`, `head`, `tail`, `less`, `wc -l`, `file` — ispezione rapida senza aprire editor
- `man <cmd>`, `<cmd> --help`, `help <builtin>` — documentazione sempre disponibile offline

**Bioinformatica:**
- Il formato FASTA è: riga `>header` seguita da una o più righe di sequenza
- `grep -c "^>"` conta le sequenze in un file FASTA; `grep "^>"` elenca tutti gli header
- Le estensioni `.fna` (DNA/RNA) e `.faa` (proteine) chiariscono subito il tipo di molecola
- `N` (DNA) e `X` (proteine) indicano caratteri ambigui IUPAC da monitorare nel QC

---

## Documentazione e approfondimenti

- [GNU Bash Reference Manual — Basic Shell Features](https://www.gnu.org/software/bash/manual/html_node/Basic-Shell-Features.html)
- [GNU Coreutils — Directory listing & file operations](https://www.gnu.org/software/coreutils/manual/coreutils.html)
- [NCBI — FASTA Format Specification](https://www.ncbi.nlm.nih.gov/genbank/fastaformat/)
- [IUPAC Ambiguity Codes (DNA & Protein)](https://www.bioinformatics.org/sms/iupac.html)
- [explainshell.com](https://explainshell.com) — incolla qualsiasi comando per vedere spiegato ogni flag
- Nel terminale: `man ls`, `man grep`, `help cd`

---

## Prossimo passo
→ Allenati a memoria con il drill: `./drills/check.sh m01_fasta_inspect` (vedi [drills/DRILLS.md](../drills/DRILLS.md))
→ Completa l'esercizio completo: [exercises/ex-01-shell-fasta.md](exercises/ex-01-shell-fasta.md)
→ Poi vai a: [module-02-variabili-metadati.md](module-02-variabili-metadati.md)
