# Modulo 6: Funzioni | Strumenti riutilizzabili per sequenze

## Obiettivo
Imparare a definire, strutturare e importare funzioni BASH per incapsulare operazioni ripetute, e costruire una libreria `fasta_lib.sh` riutilizzabile per analizzare file FASTA.

## Prerequisiti
- [Moduli 1–5](module-05-loop-batch.md): comandi base, variabili, I/O, pipe, condizionali, loop

---

## Parte 1 — BASH: Funzioni

### Definire una funzione

```bash
nome_funzione() {
    # corpo della funzione
    comando1
    comando2
}
```

Oppure con la parola chiave `function` (solo BASH; la forma `nome() { ... }` sopra è portabile POSIX e preferita):

```bash
function nome_funzione {
    # corpo della funzione
}
```

La funzione deve essere **definita prima** di essere chiamata. Poi si invoca esattamente come qualsiasi comando:

```bash
saluta() {
    echo "Ciao, mondo!"
}

saluta   # chiamata (senza parentesi!)
```

---

### Argomenti di una funzione

Dentro una funzione, `$1`, `$2`, `$#`, `$@` si riferiscono agli **argomenti della funzione** (non a quelli dello script principale):

```bash
saluta_specie() {
    echo "Analisi di: $1 (argomenti ricevuti: $#)"
}

saluta_specie "Homo sapiens"
saluta_specie "Mus musculus"
```

---

### Valori di ritorno: `return` vs `echo`

BASH distingue nettamente due concetti:

**1. Exit code (`return`)** — un intero tra `0` e `255` (`0` = successo/vero, `≠ 0` = errore/falso):

```bash
file_valido() {
    [ -s "$1" ] && return 0 || return 1
}

if file_valido "sequenze.fasta"; then
    echo "File OK"
fi
```

**2. Output di dati (`echo` / `printf`)** — stampa su `stdout` e viene catturato con `$(...)`:

```bash
conta_sequenze() {
    grep -c "^>" "$1"
}

n=$(conta_sequenze "sequenze.fasta")
echo "Trovate $n sequenze"
```

> **Regola chiave:** `return` serve per l'esito (`0`/`1`), `echo`/`printf` serve per i dati, e `>&2` serve per gli errori!

---

### Scope delle variabili e `local`

Per default in BASH tutte le variabili sono **globali** — una variabile assegnata dentro una funzione sovrascrive o crea variabili globali:

```bash
imposta() {
    risultato="42"
}
imposta
echo "$risultato"   # stampa 42 (globale!)
```

Usa sempre `local` per confinare una variabile alla funzione:

```bash
calcola() {
    local temp=100    # visibile solo dentro calcola()
    echo $(( temp * 2 ))
}
calcola
echo "${temp:-non definita}"   # non definita
```

> **Best practice (`ShellCheck SC2155`):** quando assegni con `$(...)`, dichiara `local` su una riga separata (`local n; n=$(...)`). Scrivere `local n=$(comando)` maschera l'exit code di `comando`, perché `local` restituisce sempre `0`!

---

### Funzioni che restituiscono più valori e here-string (`<<<`)

BASH non restituisce tuple native. La strategia più pulita è stampare valori separati su `stdout` e spacchettarli con `read` e una **here-string** `<<<` (che passa una stringa come `stdin` al comando):

```bash
statistiche() {
    local file="$1"
    local n_seq n_char
    n_seq=$(grep -c "^>" "$file")
    n_char=$(grep -v "^>" "$file" | tr -d '\n\r ' | wc -c)
    echo "$n_seq $n_char"
}

read -r n_seq n_char <<< "$(statistiche sequenze.fasta)"
echo "Sequenze: $n_seq, Caratteri: $n_char"
```

---

### Sourcing: condividere funzioni tra script (`source` / `.`)

Puoi raccogliere le tue funzioni in una libreria (es. `fasta_lib.sh`) e caricarla in qualsiasi script con `source` (o il suo sinonimo POSIX `.`):

```bash
source ./fasta_lib.sh   # esegue fasta_lib.sh nella shell corrente, caricando le funzioni
# equivalente POSIX: . ./fasta_lib.sh

conta_sequenze "sequenze.fasta"
```

> **Differenza tra `bash fasta_lib.sh` e `source ./fasta_lib.sh`:** `bash` apre una subshell che muore subito (le funzioni spariscono); `source` le carica nella shell **corrente**.

---

## Parte 2 — Bioinformatica: Libreria di strumenti per FASTA

### Perché le funzioni in bioinformatica?

In una pipeline reale, le stesse operazioni si ripetono in decine di script: contare sequenze, validare FASTA, estrarre header, calcolare lunghezze. Incapsularle in `fasta_lib.sh` ti dà:
- **Leggibilità:** `if valida_fasta "$file"` è molto più chiaro di 5 `if` ripetuti
- **Riusabilità:** importi la libreria ovunque con `source`
- **Manutenibilità:** se correggi un bug (es. gestione `\r` di Windows), lo risolvi in un solo posto

### Costruire `fasta_lib.sh`

```bash
#!/usr/bin/env bash
# fasta_lib.sh — libreria di funzioni riutilizzabili per file FASTA

# Conta le sequenze in un file FASTA
conta_sequenze() {
    grep -c "^>" "$1"
}

# Verifica che un file sia un FASTA valido (esiste, non vuoto, almeno un header)
# Return: 0 = valido, 1 = invalido
valida_fasta() {
    local file="$1"
    [ -f "$file" ] || return 1
    [ -s "$file" ] || return 1
    grep -q "^>" "$file" || return 1
    return 0
}

# Estrae tutti gli header di un file FASTA senza il carattere '>' iniziale
estrai_header() {
    grep "^>" "$1" | sed 's/^>//'
}

# Calcola la lunghezza totale delle sequenze in bp (rimuovendo newline e spazi)
lunghezza_totale() {
    grep -v "^>" "$1" | tr -d '[:space:]' | wc -c
}

# Calcola la lunghezza media intera delle sequenze
lunghezza_media() {
    local file="$1"
    local n tot
    n=$(conta_sequenze "$file")
    tot=$(lunghezza_totale "$file")
    if [ "$n" -eq 0 ]; then
        echo 0
        return 0
    fi
    echo $(( tot / n ))
}

# Stampa un report compatto di un file FASTA
report_fasta() {
    local file="$1"
    echo "File:            $file"
    if ! valida_fasta "$file"; then
        echo "Stato:           INVALIDO"
        return 1
    fi
    echo "Sequenze:        $(conta_sequenze "$file")"
    echo "Lunghezza tot:   $(lunghezza_totale "$file") bp"
    echo "Lunghezza media: $(lunghezza_media "$file") bp"
    echo "Stato:           OK"
}
```

> **Nota su `tr -d '[:space:]'`:** la classe di caratteri POSIX `[:space:]` rimuove in un colpo solo newline `\n`, carriage return `\r` (file Windows), spazi e tabulazioni.

### Usare la libreria in uno script

```bash
#!/usr/bin/env bash
source ./fasta_lib.sh

for file in data/*.fasta; do
    [ -e "$file" ] || continue
    if valida_fasta "$file"; then
        n=$(conta_sequenze "$file")
        echo "OK: $(basename "$file") — $n sequenze"
    else
        echo "FAIL: $(basename "$file") — file non valido" >&2
    fi
done
```

### Validare gli argomenti dentro le funzioni

Nelle librerie professionali, ogni funzione valida i propri input e scrive gli errori su **`stderr` (`>&2`)**, così chi usa `n=$(conta_sequenze ...)` non mischia mai errori e dati:

```bash
conta_sequenze() {
    if [ "$#" -ne 1 ]; then
        echo "Errore: conta_sequenze richiede esattamente 1 argomento" >&2
        return 1
    fi
    if [ ! -f "$1" ]; then
        echo "Errore: file non trovato: $1" >&2
        return 1
    fi
    grep -c "^>" "$1"
}
```

---

## Riferimento rapido dei comandi

| Comando / Costrutto | Flag / Sintassi usata | Cosa fa | Documentazione ufficiale |
|---|---|---|---|
| `nome() { ... }` | — | Definisce una funzione BASH richiamabile come comando | [GNU Bash — Shell Functions](https://www.gnu.org/software/bash/manual/html_node/Shell-Functions.html) |
| `return` | `return 0`, `return 1` | Termina la funzione restituendo un exit code (0–255) | [GNU Bash — `return`](https://www.gnu.org/software/bash/manual/html_node/Bourne-Shell-Builtins.html#index-return) |
| `local` | `local var; var=$(...)` | Limita lo scope della variabile alla funzione corrente | [GNU Bash — `local`](https://www.gnu.org/software/bash/manual/html_node/Bash-Builtins.html#index-local) |
| `source` / `.` | `source ./lib.sh` | Carica ed esegue uno script nella shell corrente | [GNU Bash — `source`](https://www.gnu.org/software/bash/manual/html_node/Bash-Builtins.html#index-source) |
| `<<<` (Here String) | `read -r a b <<< "$out"` | Passa una stringa espansa come `stdin` a un comando | [GNU Bash — Here Strings](https://www.gnu.org/software/bash/manual/html_node/Redirections.html#Here-Strings) |
| `>&2` | `echo "Err" >&2` | Reindirizza lo `stdout` di un comando su `stderr` | [GNU Bash — Duplicating File Descriptors](https://www.gnu.org/software/bash/manual/html_node/Redirections.html#Duplicating-File-Descriptors) |
| `grep` | `-c`, `-q` (silenzioso), `-v` (invertito) | Conta, verifica o esclude gli header FASTA | [GNU Grep Manual](https://www.gnu.org/software/grep/manual/grep.html) |
| `sed` | `'s/^>//'` | Rimuove il prefisso `>` dagli header | [GNU Sed Manual](https://www.gnu.org/software/sed/manual/sed.html) |
| `tr` | `-d '[:space:]'` | Elimina tutti gli spazi bianchi (`\n`, `\r`, spazi, tab) | [GNU Coreutils — `tr`](https://www.gnu.org/software/coreutils/manual/html_node/tr-invocation.html) |
| `wc` | `-c` (byte/caratteri) | Conta i caratteri totali della sequenza | [GNU Coreutils — `wc`](https://www.gnu.org/software/coreutils/manual/html_node/wc-invocation.html) |

---

## Esercizi rapidi (in lezione)

**Setup rapido:**
```bash
mkdir -p /tmp/m06_lab
printf ">S1 geneA\nATGCATGCAT\n>S2 geneB\nGGGCCCAAATTTGGGCCCAA\n" > /tmp/m06_lab/test.fasta
touch /tmp/m06_lab/vuoto.fasta
```

1. **Testa lo scope con e senza `local`:** scrivi due funzioni nel terminale (`f_glob` che imposta `x=10` senza `local`, e `f_loc` che imposta `local y=20`), chiamale e stampa `"$x"` e `"$y"` fuori dalle funzioni.
2. **Funzione booleana (`return 0`/`1`):** scrivi una funzione `ha_basi_n()` che riceve un file FASTA in `$1` e restituisce `0` se le sequenze (non gli header!) contengono almeno una `N`/`n`, oppure `1` altrimenti. Usala in un `if ha_basi_n ...; then ... fi`.
3. **Sourcing in pratica:** salva due funzioni (`conta_sequenze` e `estrai_id` che estrae solo la prima parola di ogni header senza `>`) in `/tmp/m06_lab/mia_lib.sh`, poi caricala nella shell con `source /tmp/m06_lab/mia_lib.sh` e invoca entrambe su `/tmp/m06_lab/test.fasta`.
4. **Errori su `stderr`:** aggiungi a `conta_sequenze` un controllo `if [ ! -f "$1" ]` che stampi un errore su `>&2` e faccia `return 1`, poi testa `n=$(conta_sequenze /tmp/non_esiste.fasta)` e controlla sia `$?` sia il contenuto di `"$n"`.

<details>
<summary>Suggerimenti per gli esercizi rapidi</summary>

- **2:** `grep -v "^>" "$1" | grep -qi "N"` restituisce già exit code `0` se trova `N` e `1` altrimenti!
- **3:** `estrai_id` può combinare `grep "^>" "$1" | sed 's/^>//' | cut -d' ' -f1`.
- **4:** se l'errore va su `>&2`, la variabile `"$n"` resta vuota invece di contenere il testo dell'errore.

</details>

---

## Key Takeaways

**BASH:**
- `nome() { ... }` definisce una funzione; `$1`, `$2`, `$#`, `$@` sono i suoi argomenti locali
- `return N` imposta l'exit code (`0`/`1`); `echo`/`printf` restituisce dati; `>&2` stampa errori
- `local var; var=$(...)` evita effetti collaterali globali e preserva l'exit code (SC2155)
- `source ./lib.sh` (o `. ./lib.sh`) carica una libreria di funzioni nella shell corrente
- `read -r a b <<< "$(func)"` permette di catturare più valori restituiti da una funzione

**Bioinformatica:**
- Una libreria `fasta_lib.sh` (`conta_sequenze`, `valida_fasta`, `estrai_header`, `lunghezza_totale`) elimina la duplicazione nelle pipeline
- Le funzioni predicato (`valida_fasta`, `ha_basi_n`) con `return 0/1` si integrano naturalmente con `if` e `&&`
- `tr -d '[:space:]'` pulisce in modo affidabile sia `\n` (Linux) sia `\r\n` (Windows) prima del conteggio `bp`

---

## Documentazione e approfondimenti

- [GNU Bash Reference Manual — Shell Functions](https://www.gnu.org/software/bash/manual/html_node/Shell-Functions.html)
- [ShellCheck Wiki — SC2155 (Declare and assign separately to avoid masking return values)](https://www.shellcheck.net/wiki/SC2155)
- [ShellCheck Wiki — SC2034 & SC1091 (`source` e librerie esterne)](https://www.shellcheck.net/wiki/SC1091)
- Nel terminale: `help function`, `help local`, `help return`, `help source`

---

## Prossimo passo
→ Allenati a memoria con il drill: `./drills/check.sh m06_fasta_lib` (vedi [drills/DRILLS.md](../drills/DRILLS.md))
→ Completa l'esercizio completo: [exercises/ex-06-funzioni-tools.md](exercises/ex-06-funzioni-tools.md)
→ Poi vai a: [module-07-script-pipeline.md](module-07-script-pipeline.md)
