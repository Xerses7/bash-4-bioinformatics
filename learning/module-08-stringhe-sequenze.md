# Modulo 8: Stringhe e array | Manipolazione diretta di sequenze

## Obiettivo
Padroneggiare la *Parameter Expansion* sulle stringhe e gli array (indicizzati e associativi) in BASH, e usarli per parsing FASTA multi-riga, calcolo del GC content, reverse complement e composizione nucleotidica — capendo anche quando delegare a `seqkit`.

## Prerequisiti
- [Moduli 1–7](module-07-script-pipeline.md): comandi base, variabili, I/O, condizionali, loop, funzioni, script CLI

---

## Parte 1 — BASH: Stringhe e array

### Manipolazione di stringhe con Parameter Expansion

BASH permette di tagliare, pulire e trasformare stringhe **direttamente in memoria** senza lanciare processi esterni (`sed`, `cut`, `tr`), il che è molto più veloce dentro i loop.

#### Lunghezza di una stringa

```bash
seq="ATGCGATCGA"
echo "${#seq}"   # 10
```

#### Sottostringa (`${var:offset:lunghezza}`)

```bash
seq="ATGCGATCGA"
echo "${seq:0:3}"    # ATG — 3 caratteri a partire dall'indice 0
echo "${seq:4}"      # GATCGA — dall'indice 4 fino alla fine
echo "${seq: -3}"    # CGA — ultimi 3 caratteri (lo spazio prima di '-' è obbligatorio!)
```

#### Rimozione di prefissi e suffissi

```bash
file="/dati/raw/homo_sapiens.tar.fasta"
echo "${file%.fasta}"        # /dati/raw/homo_sapiens.tar — rimuove suffisso da destra
echo "${file%.*}"            # /dati/raw/homo_sapiens.tar — rimuove dopo l'ULTIMO punto
echo "${file%%.*}"           # /dati/raw/homo_sapiens     — rimuove dopo il PRIMO punto
echo "${file#*/}"            # dati/raw/homo_sapiens.tar.fasta — rimuove fino al primo /
echo "${file##*/}"           # homo_sapiens.tar.fasta     — come basename (senza processo!)
```

| Sintassi | Direzione | Match | Uso tipico |
|---|---|---|---|
| `${var%pattern}` | Da destra (suffisso) | Più corto | Rimuovere un'estensione (`${f%.fasta}`) |
| `${var%%pattern}` | Da destra (suffisso) | Più lungo | Rimuovere estensioni multiple (`${f%%.*}`) |
| `${var#pattern}` | Da sinistra (prefisso) | Più corto | Rimuovere `>` da un header (`${h#>}`) |
| `${var##pattern}` | Da sinistra (prefisso) | Più lungo | Estrarre il nome file (`${path##*/}`) |

#### Sostituzione di caratteri

```bash
seq="ATGCN-ATCG"
echo "${seq/N/A}"      # sostituisce la PRIMA occorrenza di N con A
echo "${seq//N/}"      # rimuove TUTTE le N (// = sostituzione globale)
echo "${seq//-/}"      # rimuove tutti i gap '-' (es. da un allineamento)
```

#### Conversione maiuscolo/minuscolo (BASH ≥ 4.0)

```bash
seq="atgcatgc"
echo "${seq^^}"    # ATGCATGC — tutto maiuscolo (ideale per normalizzare DNA)
echo "${seq,,}"    # atgcatgc — tutto minuscolo

seq="ATGCATGC"
echo "${seq,}"     # aTGCATGC — solo il primo carattere minuscolo
echo "${seq^}"     # ATGCATGC — solo il primo carattere maiuscolo
```

---

### Array indicizzati

```bash
# Dichiarazione
specie=("homo_sapiens" "mus_musculus" "danio_rerio")

# Accesso per indice (0-based)
echo "${specie[0]}"    # homo_sapiens
echo "${specie[2]}"    # danio_rerio

# Tutti gli elementi
echo "${specie[@]}"    # homo_sapiens mus_musculus danio_rerio

# Numero di elementi
echo "${#specie[@]}"   # 3

# Aggiungere un elemento in coda
specie+=("rattus_norvegicus")

# Iterare in sicurezza (sempre tra virgolette doppie!)
for s in "${specie[@]}"; do
    echo "$s"
done
```

---

### Array associativi (dizionari chiave → valore, BASH ≥ 4.0)

```bash
# Dichiarazione esplicita obbligatoria con declare -A
declare -A gc_content

# Assegnazione
gc_content["homo_sapiens"]=41
gc_content["mus_musculus"]=42
gc_content["danio_rerio"]=36

# Accesso e verifica esistenza chiave (-v)
echo "${gc_content["homo_sapiens"]}"   # 41
[[ -v gc_content["homo_sapiens"] ]] && echo "Chiave presente"

# Tutte le chiavi (! davanti al nome) e tutti i valori
echo "${!gc_content[@]}"
echo "${gc_content[@]}"

# Iterare su tutte le coppie chiave-valore
for s in "${!gc_content[@]}"; do
    echo "$s: ${gc_content[$s]}%"
done
```

---

### Dividere una stringa in un array (`IFS` + `read -ra`)

```bash
header=">NM_001301717.2 Homo sapiens BRCA1 mRNA"
IFS=' ' read -ra campi <<< "$header"
echo "${campi[0]}"   # >NM_001301717.2
echo "${campi[1]}"   # Homo
echo "${campi[2]}"   # sapiens
```

- `IFS=' '` imposta lo spazio come separatore **solo** per quel comando `read`
- `-r` disabilita l'escape con backslash
- `-a campi` memorizza i campi risultanti nell'array indicizzato `campi`

---

## Parte 2 — Bioinformatica: Analisi di sequenze in puro BASH

### Parsing FASTA multi-riga in puro BASH

Il pattern fondamentale: accumula tutte le righe di sequenza in `seq` e processa il record quando incontri il `>` successivo — ricordandoti di processare **anche l'ultima sequenza** dopo `done`:

```bash
#!/usr/bin/env bash

processa() {
    local header="$1"
    local seq="$2"
    echo "Header: $header"
    echo "Lunghezza: ${#seq} bp"
}

parse_fasta() {
    local file="$1"
    local header=""
    local seq=""

    while IFS= read -r riga; do
        if [[ "$riga" == ">"* ]]; then
            if [ -n "$header" ]; then
                processa "$header" "$seq"
            fi
            header="$riga"
            seq=""
        else
            seq+="${riga}"
        fi
    done < "$file"

    if [ -n "$header" ]; then
        processa "$header" "$seq"
    fi
}
```

### Calcolo del GC content

```bash
gc_content() {
    local seq="${1^^}"   # normalizza in maiuscolo (gestisce a/t/g/c minuscoli)
    local totale=${#seq}

    if [ "$totale" -eq 0 ]; then
        echo "0.0"
        return 0
    fi

    # Rimuove tutto ciò che NON è G o C; la lunghezza restante è il numero di G+C
    local solo_gc="${seq//[^GC]/}"
    local n_gc=${#solo_gc}

    # awk -v passa variabili BASH ad awk per il calcolo in virgola mobile
    awk -v gc="$n_gc" -v tot="$totale" 'BEGIN { printf "%.1f\n", gc / tot * 100 }'
}

seq="ATGCGCATGCGCATG"
echo "GC content: $(gc_content "$seq")%"   # 53.3%
```

### Reverse complement

```bash
reverse_complement() {
    local seq="${1^^}"
    local rev=""
    local rev_comp=""
    local len=${#seq}

    # 1. Reverse: legge dal fondo verso l'inizio
    for (( i = len - 1; i >= 0; i-- )); do
        rev+="${seq:$i:1}"
    done

    # 2. Complemento base per base
    for (( i = 0; i < ${#rev}; i++ )); do
        local base="${rev:$i:1}"
        case "$base" in
            A) rev_comp+="T" ;;
            T) rev_comp+="A" ;;
            G) rev_comp+="C" ;;
            C) rev_comp+="G" ;;
            N) rev_comp+="N" ;;
            *) rev_comp+="$base" ;;
        esac
    done

    echo "$rev_comp"
}

echo "Originale:      ATGCTAGC"
echo "Rev complement: $(reverse_complement "ATGCTAGC")"   # GCTAGCAT
```

### Composizione nucleotidica con array associativo

```bash
composizione() {
    local seq="${1^^}"
    local -A conta   # array associativo locale alla funzione

    for base in A T G C N; do
        conta[$base]=0
    done

    for (( i = 0; i < ${#seq}; i++ )); do
        local b="${seq:$i:1}"
        if [[ -v conta[$b] ]]; then
            conta[$b]=$(( conta[$b] + 1 ))
        fi
    done

    local tot=${#seq}
    for base in A T G C; do
        local pct
        pct=$(awk -v n="${conta[$base]}" -v t="$tot" 'BEGIN { printf "%.1f", (t > 0 ? n/t*100 : 0) }')
        printf "%s: %d (%s%%)\n" "$base" "${conta[$base]}" "$pct"
    done
    printf "N: %d\n" "${conta[N]}"
}
```

### Quando usare BASH puro vs strumenti dedicati

| Operazione | BASH puro | Strumento dedicato |
|---|---|---|
| Contare sequenze | `grep -c "^>"` | `seqkit stats` |
| GC content su pochi file | Ok con `gc_content()` | `seqkit fx2tab -g` |
| GC content su genomi interi | Troppo lento (loop char-by-char) | `seqkit`, BioPython |
| Reverse complement | Ok per singole sequenze | `seqkit seq -r -p` (o `rev \| tr ATGC TACG`) |
| Parsing FASTA complesso | Fragile su edge case | `seqkit` ([Modulo 12](module-12-tool-bio-testing.md)), BioPython |

BASH puro è prezioso per capire gli algoritmi e per manipolare metadati/piccole sequenze; su megabyte/gigabyte di DNA, delega a `seqkit` (o `awk` / Python).

---

## Riferimento rapido dei comandi

| Comando / Costrutto | Flag / Sintassi usata | Cosa fa | Documentazione ufficiale |
|---|---|---|---|
| `${#var}` | — | Lunghezza in caratteri di una stringa (o elementi di un array `${#arr[@]}`) | [GNU Bash — Shell Parameter Expansion](https://www.gnu.org/software/bash/manual/html_node/Shell-Parameter-Expansion.html) |
| `${var:off:len}` | `${seq:0:3}`, `${seq: -3}` | Estrae una sottostringa | [GNU Bash — Substring Expansion](https://www.gnu.org/software/bash/manual/html_node/Shell-Parameter-Expansion.html) |
| `${var%p}`, `${var%%p}`, `${var#p}`, `${var##p}` | — | Rimuove suffissi (`%`/`%%`) o prefissi (`#`/`##`) | [GNU Bash — Pattern Removal](https://www.gnu.org/software/bash/manual/html_node/Shell-Parameter-Expansion.html) |
| `${var/a/b}` / `${var//a/b}` | `${seq//[^GC]/}` | Sostituzione prima occorrenza (`/`) o globale (`//`) | [GNU Bash — Pattern Substitution](https://www.gnu.org/software/bash/manual/html_node/Shell-Parameter-Expansion.html) |
| `${var^^}` / `${var,,}` | — | Converte in MAIUSCOLO (`^^`) o minuscolo (`,,`) | [GNU Bash — Case Modification](https://www.gnu.org/software/bash/manual/html_node/Shell-Parameter-Expansion.html) |
| `arr=(...)` / `arr+=(...)` | `"${arr[@]}"`, `"${#arr[@]}"` | Array indicizzato, append e iterazione sicura | [GNU Bash — Arrays](https://www.gnu.org/software/bash/manual/html_node/Arrays.html) |
| `declare -A` / `local -A` | `${!dict[@]}`, `[[ -v dict[k] ]]` | Dichiara un array associativo; elenca chiavi (`!`) e verifica esistenza (`-v`) | [GNU Bash — `declare`](https://www.gnu.org/software/bash/manual/html_node/Bash-Builtins.html#index-declare) |
| `read` | `IFS=' ' read -ra campi <<< "$s"` | Spezza una stringa in un array usando `IFS` | [GNU Bash — `read`](https://www.gnu.org/software/bash/manual/html_node/Bash-Builtins.html#index-read) |
| `awk` | `-v var="$val"`, `BEGIN { printf ... }` | Calcoli in virgola mobile formattati (`%.1f`) | [GNU Awk — Command-Line Options](https://www.gnu.org/software/gawk/manual/html_node/Options.html) |

---

## Esercizi rapidi (in lezione)

1. **Estrarre nome file ed estensione senza `basename`:** imposta `p="/data/genomes/escherichia_coli.fna"`. Usando **solo** Parameter Expansion (`##*/`, `%.*`, `##*.`), stampa: (a) `escherichia_coli.fna`, (b) `escherichia_coli`, (c) `fna`.
2. **Pulizia gap e normalizzazione:** data `seq="atg--cgN--ttg"`, usa Parameter Expansion per trasformarla in maiuscolo, rimuovere tutti i `-` e calcolare la lunghezza pulita.
3. **Dizionario di codoni (array associativo):** dichiara un array associativo `codoni` con almeno 4 codoni (`ATG -> Met`, `TAA -> STOP`, `TAG -> STOP`, `TGA -> STOP`), poi itera sulle chiavi con `"${!codoni[@]}"` per stampare la tabella.
4. **Confronto velocità:** prova a calcolare il reverse complement di `ATGCGATCGTAG` prima con un one-liner `echo "ATGCGATCGTAG" | rev | tr 'ATGC' 'TACG'` e poi con `printf ">s1\nATGCGATCGTAG\n" | seqkit seq -r -p -t dna`. I due risultati coincidono?

<details>
<summary>Suggerimenti per gli esercizi rapidi</summary>

- **1:** `nome="${p##*/}"`, poi `${nome%.*}` per togliere l'estensione e `${nome##*.}` per estrarla.
- **2:** `pulita="${seq^^}"; pulita="${pulita//-/}"; echo "${#pulita}"`.
- **3:** usa `declare -A codoni=([ATG]="Met" [TAA]="STOP" ...)` e `for c in "${!codoni[@]}"`.
- **4:** `rev` inverte i caratteri di ogni riga; `tr 'ATGC' 'TACG'` sostituisce ogni base col suo complemento.

</details>

---

## Key Takeaways

**BASH:**
- Parameter Expansion (`${#var}`, `${var:pos:len}`, `${var//pat/repl}`, `${var%suf}`, `${var##pre}`, `${var^^}`) evita processi esterni inutili
- Array indicizzati: `arr=(a b c)`, iterazione sicura `"${arr[@]}"`, lunghezza `${#arr[@]}`
- Array associativi: `declare -A dict`, chiavi con `"${!dict[@]}"`, test chiave con `[[ -v dict[k] ]]`
- `IFS=' ' read -ra campi <<< "$str"` converte rapidamente una riga in array

**Bioinformatica:**
- Il parser FASTA accumula le righe di sequenza e processa il record al `>` successivo — e **sempre** una volta extra dopo `done`
- GC content veloce in BASH: `${seq//[^GC]/}` + `${#...}` + `awk` per la percentuale
- BASH puro è didattico e comodo su piccole sequenze; per genomi o dataset grandi usa `seqkit` ([Modulo 12](module-12-tool-bio-testing.md))

---

## Documentazione e approfondimenti

- [GNU Bash Reference Manual — Shell Parameter Expansion](https://www.gnu.org/software/bash/manual/html_node/Shell-Parameter-Expansion.html)
- [GNU Bash Reference Manual — Arrays](https://www.gnu.org/software/bash/manual/html_node/Arrays.html)
- [SeqKit — `seq` & `fx2tab` documentation](https://bioinf.shenwei.me/seqkit/usage/)
- Nel terminale: `help declare`, `help read`, `man rev`, `man tr`

---

## Prossimo passo
→ Allenati a memoria con il drill: `./drills/check.sh m08_seq_analysis` (vedi [drills/DRILLS.md](../drills/DRILLS.md))
→ Completa l'esercizio completo: [exercises/ex-08-stringhe-sequenze.md](exercises/ex-08-stringhe-sequenze.md)
→ Poi vai a: [module-09-grep-sed-awk-formati.md](module-09-grep-sed-awk-formati.md)
