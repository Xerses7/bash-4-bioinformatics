# Modulo 2: Variabili | Metadati delle sequenze

## Obiettivo
Usare variabili BASH, command substitution e argomenti posizionali per rendere gli script flessibili e riutilizzabili, e capire come i metadati sono codificati negli header FASTA — imparando a estrarli automaticamente.

## Prerequisiti
- [Modulo 1](module-01-shell-fasta.md): navigazione filesystem, comandi base, cos'è un file FASTA

---

## Parte 1 — BASH: Variabili

### Dichiarare e usare variabili

In BASH, una variabile è un nome che punta a un valore:

```bash
specie="Homo_sapiens"
gene="BRCA1"

echo $specie          # stampa: Homo_sapiens
echo "$specie"        # preferibile: le virgolette evitano problemi con spazi
echo "${gene}_v2"     # usa {} quando il nome è seguito subito da altro testo → BRCA1_v2
```

**Regole importanti:**
- **Nessuno spazio intorno a `=`**: `nome=valore` ✅ — `nome = valore` ❌ (BASH penserebbe che `nome` sia un comando!)
- **Virgolette doppie vs singole:**
  - `"$gene"` → interpreta la variabile (`BRCA1`)
  - `'$gene'` → stringa letterale (`$gene`, nessuna espansione)
- Usa sempre le virgolette doppie `"$variabile"` per evitare sorprese con spazi o caratteri speciali (*word splitting* e *globbing*).

### Tipi di dati e aritmetica intera

BASH non ha tipi forti: tutto è stringa. Ma con `$(( ... ))` puoi fare aritmetica intera (addizione, sottrazione, moltiplicazione, divisione intera, modulo `%`):

```bash
n_sequenze=42
echo $(( n_sequenze * 2 ))      # 84
echo $(( n_sequenze + 1 ))      # 43
echo $(( n_sequenze / 5 ))      # 8 (divisione intera, tronca i decimali)
```

### Command substitution

La sintassi `$(...)` esegue un comando in una subshell e cattura il suo `stdout` in una variabile:

```bash
n=$(grep -c "^>" sequenze.fasta)
echo "Il file contiene $n sequenze"

data=$(date +%Y-%m-%d)
echo "Analisi del $data"

nome_file=$(basename /percorso/sequenze.fasta)
echo "File: $nome_file"   # sequenze.fasta
```

> **Nota:** nei vecchi script potresti vedere i backtick `` `comando` `` — sono deprecati. Usa sempre `$(comando)`, che è leggibile e annidabile.

### Variabili speciali

BASH fornisce variabili predefinite fondamentali dentro ogni script:

| Variabile | Significato |
|---|---|
| `$0` | Nome/percorso con cui è stato invocato lo script |
| `$1`, `$2`, ... | Primo, secondo, ... argomento passato allo script |
| `$#` | Numero totale di argomenti passati |
| `$@` | Tutti gli argomenti come elementi separati (usare sempre `"$@"`) |
| `$?` | Exit code dell'ultimo comando eseguito (`0` = successo, `≠ 0` = errore) |
| `$$` | PID (Process ID) della shell corrente (utile per file temporanei unici) |

Esempio pratico — uno script che accetta un file FASTA come argomento:

```bash
#!/usr/bin/env bash
# Uso: bash analisi.sh sequenze.fasta

input="$1"
n=$(grep -c "^>" "$input")
echo "Analizzo: $input"
echo "Sequenze trovate: $n"
```

### Costruire nomi di file con le variabili

Un pattern che userai continuamente per rendere riproducibili i tuoi risultati:

```bash
specie="Homo_sapiens"
gene="BRCA1"
data=$(date +%Y-%m-%d)

output="${specie}_${gene}_${data}.fasta"
echo "$output"   # es. Homo_sapiens_BRCA1_2026-12-15.fasta
```

---

## Parte 2 — Bioinformatica: Metadati delle sequenze

### L'header FASTA: molto più di un nome

L'header FASTA (la riga `>`) contiene informazioni strutturate sul gene o sulla proteina. Nei database NCBI ha un formato preciso:

```text
>NM_007294.4 Homo sapiens BRCA1 DNA repair associated (BRCA1), transcript variant 1, mRNA
```

Scomponendolo:
- `NM_007294.4` → **accession number** con numero di versione (`.4`)
- `Homo sapiens` → specie
- `BRCA1` → nome del gene
- `DNA repair associated` → funzione
- `transcript variant 1` → isoforma
- `mRNA` → tipo di molecola

In un file multi-FASTA da database, ogni header porta metadati diversi. Estrarli con BASH è il primo passo di qualsiasi pipeline.

### Accession number NCBI e UniProt: leggere il prefisso

Il prefisso dell'accession ti dice subito che tipo di sequenza stai trattando e quanto è curata:

| Prefisso | Database / Tipo | Affidabilità |
|----------|----------------|--------------|
| `NM_` | NCBI RefSeq — mRNA | Curato manualmente |
| `NP_` | NCBI RefSeq — Proteina | Curata manualmente |
| `NR_` | NCBI RefSeq — RNA non codificante | Curato manualmente |
| `NC_` | NCBI RefSeq — Cromosoma / genoma completo | Curato manualmente |
| `XM_` | NCBI RefSeq — mRNA | Predetto computazionalmente |
| `XP_` | NCBI RefSeq — Proteina | Predetta computazionalmente |
| `WP_` | NCBI RefSeq — Proteina non-ridondante (procarioti) | Curata/aggregata |
| `sp\|` | UniProtKB / Swiss-Prot | Curata manualmente |
| `tr\|` | UniProtKB / TrEMBL | Annotazione automatica |

`NM_` e `NP_` sono sequenze revisionate da curatori umani — le più affidabili. `XM_` e `XP_` sono predizioni automatiche da annotazione genomica.

### Estrarre metadati con variabili

Qui usiamo due utility che approfondiremo nei Moduli 3 e 9:
- `cut -d' ' -f1` → taglia la riga usando lo spazio (`-d' '`) come delimitatore e tiene il campo 1 (`-f1`)
- `sed 's/^>//'` → sostituisce (`s/.../.../`) il simbolo `>` a inizio riga (`^>`) con stringa vuota (lo rimuove)

```bash
input="hsp70.fasta"

# Contare le sequenze
n=$(grep -c "^>" "$input")
echo "Sequenze: $n"

# Estrarre il primo header (togliendo il >)
primo_header=$(grep "^>" "$input" | head -n 1 | sed 's/^>//')
echo "Prima sequenza: $primo_header"

# Estrarre solo il primo identificatore (prima parola dell'header)
primo_id=$(grep "^>" "$input" | head -n 1 | cut -d' ' -f1 | sed 's/^>//')
echo "ID: $primo_id"   # es: NP_005339.2

# Generare nome output dal nome del file input
nome_base=$(basename "$input" .fasta)
output="${nome_base}_risultati.txt"
echo "Output: $output"   # hsp70_risultati.txt
```

### `basename` e `dirname`

Due utility essenziali per manipolare percorsi senza sbagliare:

```bash
percorso="/home/dario/dati/hsp70_human.fasta"

basename "$percorso"              # hsp70_human.fasta
basename "$percorso" .fasta       # hsp70_human  (rimuove percorso E suffisso .fasta)
dirname "$percorso"               # /home/dario/dati
```

Questo ti permette di costruire script che accettano qualsiasi percorso (`./dati/raw/sample1.fasta` o `/tmp/sample1.fasta`) e generano automaticamente nomi di output puliti nella cartella desiderata.

---

## Riferimento rapido dei comandi

| Comando / Costrutto | Flag / Sintassi usata | Cosa fa | Documentazione ufficiale |
|---|---|---|---|
| `echo` | `"$var"`, `'$var'`, `"${var}_x"` | Stampa testo su stdout (espande variabili solo tra `""`) | [GNU Bash — `echo`](https://www.gnu.org/software/bash/manual/html_node/Bash-Builtins.html#index-echo) |
| `$(( expr ))` | `+`, `-`, `*`, `/`, `%` | Espansione aritmetica su numeri interi | [GNU Bash — Arithmetic Expansion](https://www.gnu.org/software/bash/manual/html_node/Arithmetic-Expansion.html) |
| `$(comando)` | — | Command substitution: sostituisce con lo stdout del comando | [GNU Bash — Command Substitution](https://www.gnu.org/software/bash/manual/html_node/Command-Substitution.html) |
| `$0`, `$1`, `$#`, `$@`, `$?`, `$$` | — | Parametri posizionali e speciali della shell | [GNU Bash — Special Parameters](https://www.gnu.org/software/bash/manual/html_node/Special-Parameters.html) |
| `date` | `+%Y-%m-%d` (anno-mese-giorno ISO) | Stampa data e ora formattate | [GNU Coreutils — `date`](https://www.gnu.org/software/coreutils/manual/html_node/date-invocation.html) |
| `basename` | `basename PATH [SUFFISSO]` | Estrae il nome del file rimuovendo il percorso (e un suffisso opzionale) | [GNU Coreutils — `basename`](https://www.gnu.org/software/coreutils/manual/html_node/basename-invocation.html) |
| `dirname` | `dirname PATH` | Estrae la directory padre di un percorso | [GNU Coreutils — `dirname`](https://www.gnu.org/software/coreutils/manual/html_node/dirname-invocation.html) |
| `grep` | `-c` (conteggio), `"^>"` (inizio riga) | Estrae o conta le righe header di un FASTA | [GNU Grep Manual](https://www.gnu.org/software/grep/manual/grep.html) |
| `head` | `-n 1` | Prende solo la prima riga | [GNU Coreutils — `head`](https://www.gnu.org/software/coreutils/manual/html_node/head-invocation.html) |
| `cut` | `-d' '` (delimitatore spazio), `-f1` (primo campo) | Estrae colonne/campi da ogni riga | [GNU Coreutils — `cut`](https://www.gnu.org/software/coreutils/manual/html_node/cut-invocation.html) |
| `sed` | `'s/^>//'` (rimuove `>` a inizio riga) | Trasforma stringhe in un flusso di testo | [GNU Sed — `s` command](https://www.gnu.org/software/sed/manual/html_node/The-_0022s_0022-Command.html) |

---

## Esercizi rapidi (in lezione)

**Setup rapido:**
```bash
mkdir -p /tmp/m02_lab
cat > /tmp/m02_lab/refseq_mix.fasta << 'EOF'
>NM_007294.4 Homo sapiens BRCA1 mRNA
ATGGATTTATCTGCTCTTCGCGTTGAAGAAGTACAAAATG
>XP_005257054.2 Homo sapiens predicted protein
MAKAAAIGIDLGTTYSCVGVFQHGKVEIIANDQGNRTTPS
>NC_000017.11 Homo sapiens chromosome 17
GCTAGCTAGCTAGCTAGCTAGCTAGCTAGCTAGCTAGCTA
EOF
```

1. **Quoting a confronto:** imposta `gene="TP53"` e prova a stampare sia `"Gene: $gene"`, sia `'Gene: $gene'`, sia `"${gene}_human.fasta"`. Osserva la differenza tra apici doppi e singoli.
2. **Estrarre metadati da percorso:** imposta `f="/tmp/m02_lab/refseq_mix.fasta"`. Usa `basename` e `dirname` per salvare in 3 variabili separate: la cartella, il nome senza estensione `.fasta`, e un nome di output `<nome>_<data_oggi>.tsv`.
3. **Primo ID e conteggio:** cattura con `$(...)` il numero di sequenze di `refseq_mix.fasta` e l'accession della **prima** sequenza (senza `>`), poi stampa una frase riassuntiva su una sola riga.
4. **Verifica exit code (`$?`):** esegui `grep -c "^>" /tmp/m02_lab/refseq_mix.fasta` e subito dopo `echo $?`. Poi ripeti con un file inesistente e controlla il nuovo valore di `$?`.

<details>
<summary>Suggerimenti per gli esercizi rapidi</summary>

- **2:** usa `dirname "$f"`, `basename "$f" .fasta`, e `date +%Y-%m-%d`.
- **3:** combina `grep "^>" "$f" | head -n 1 | cut -d' ' -f1 | sed 's/^>//'` dentro `$(...)`.
- **4:** `$?` si aggiorna dopo **ogni** comando, quindi va letto subito dopo il comando che vuoi verificare.

</details>

---

## Key Takeaways

**BASH:**
- Variabili: `nome=valore` (nessuno spazio attorno a `=`), sempre citate con `"$nome"` o `"${nome}"`
- Command substitution: `n=$(comando)` cattura lo stdout di un comando
- Variabili speciali `$1`, `$#`, `$@`, `$?` sono la base di ogni script parametrizzato
- `basename` e `dirname` scompongono i percorsi in modo pulito e portabile

**Bioinformatica:**
- L'header FASTA contiene metadati strutturati: accession, specie, gene, tipo di molecola
- Il prefisso dell'accession NCBI indica tipo e livello di curazione (`NM_`/`NP_`/`NC_` curati vs `XM_`/`XP_` predetti)
- Il pattern `${specie}_${gene}_${data}.fasta` garantisce nomi di file ordinabili e tracciabili

---

## Documentazione e approfondimenti

- [GNU Bash Reference Manual — Shell Parameters & Variables](https://www.gnu.org/software/bash/manual/html_node/Shell-Parameters.html)
- [GNU Bash Reference Manual — Quoting](https://www.gnu.org/software/bash/manual/html_node/Quoting.html)
- [NCBI RefSeq — Accession Numbers and Molecule Types](https://www.ncbi.nlm.nih.gov/books/NBK21091/table/ch18.T.refseq_accession_numbers_and_mole/)
- [UniProt — FASTA Header Format](https://www.uniprot.org/help/fasta-headers)
- Nel terminale: `man basename`, `man date`, `man cut`, `help echo`

---

## Prossimo passo
→ Allenati a memoria con il drill: `./drills/check.sh m02_metadata_vars` (vedi [drills/DRILLS.md](../drills/DRILLS.md))
→ Completa l'esercizio completo: [exercises/ex-02-variabili-metadati.md](exercises/ex-02-variabili-metadati.md)
→ Poi vai a: [module-03-io-pipe-filtri.md](module-03-io-pipe-filtri.md)
