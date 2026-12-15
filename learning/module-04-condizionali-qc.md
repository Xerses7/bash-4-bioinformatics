# Modulo 4: Condizionali | Controllo qualità delle sequenze

## Obiettivo
Scrivere logica condizionale robusta in BASH con `if`/`elif`/`else` e `test`, e applicarla al Quality Control (QC) basilare di file FASTA — verificare che i dati siano integri prima di lanciare qualsiasi analisi.

## Prerequisiti
- [Moduli 1–3](module-03-io-pipe-filtri.md): comandi base, variabili, I/O e pipe

---

## Parte 1 — BASH: Condizionali

### Struttura di base

```bash
if [ condizione ]; then
    # eseguito se la condizione restituisce exit code 0 (vero)
elif [ altra_condizione ]; then
    # eseguito se la prima è falsa e questa è vera
else
    # eseguito se nessuna condizione è vera
fi
```

In BASH, `if` valuta l'**exit code** di un comando (`0` = vero, `≠ 0` = falso). Le parentesi quadre `[ ... ]` sono in realtà un alias del comando built-in `test` (per questo servono sempre gli spazi interni dopo `[` e prima di `]`).

**`[ ... ]` vs `[[ ... ]]`:**
- `[ ... ]` è standard POSIX (funziona anche in `/bin/sh`), richiede di mettere sempre tra virgolette le variabili (`"$a"`).
- `[[ ... ]]` è un costrutto nativo di BASH: non fa word splitting, supporta pattern matching (`[[ "$file" == *.fasta ]]`) e operatori `&&` / `||` direttamente all'interno.

### Test su file

```bash
[ -f file.fasta ]    # esiste ed è un file regolare?
[ -d cartella/ ]     # esiste ed è una cartella?
[ -e percorso ]      # esiste (file, cartella, link simbolico...)?
[ -s file.fasta ]    # esiste ed ha dimensione > 0 byte (NON vuoto)?
[ -r file.fasta ]    # è leggibile?
[ -w file.fasta ]    # è scrivibile?
[ -x script.sh ]     # è eseguibile?
```

Esempio classico all'inizio di ogni script:

```bash
if [ ! -f "$input" ]; then
    echo "Errore: file non trovato: $input" >&2
    exit 1
fi
```

### Test su stringhe

```bash
[ "$a" = "$b" ]      # stringhe uguali (in [ ] usare =; in [[ ]] va bene anche ==)
[ "$a" != "$b" ]     # stringhe diverse
[ -z "$a" ]          # stringa vuota (Zero length)
[ -n "$a" ]          # stringa non vuota (Non-zero length)
```

### Test su numeri interi

```bash
[ "$n" -eq 0 ]    # uguale (EQual)
[ "$n" -ne 0 ]    # diverso (Not Equal)
[ "$n" -lt 10 ]   # minore di (Less Than)
[ "$n" -gt 10 ]   # maggiore di (Greater Than)
[ "$n" -le 10 ]   # minore o uguale (Less or Equal)
[ "$n" -ge 10 ]   # maggiore o uguale (Greater or Equal)
```

> **Attenzione:** per i numeri usa sempre `-eq`, `-lt`, `-gt` ecc. — mai `<` o `>` dentro `[ ]`, perché la shell li interpreterebbe come redirect di file!

### Combinare condizioni

```bash
[ -f "$file" ] && [ -s "$file" ]    # AND: entrambe vere
[ "$n" -eq 0 ] || [ "$n" -gt 100 ]  # OR: almeno una vera
! [ -f "$file" ]                    # NOT: negazione (equivalente a [ ! -f "$file" ])
```

### Forma compatta (short-circuit senza `if`)

```bash
[ -f "$file" ] && echo "File trovato"
[ -f "$file" ] || { echo "Errore: file mancante" >&2; exit 1; }
```

- `A && B`: esegue `B` **solo se** `A` ha successo (exit code `0`)
- `A || B`: esegue `B` **solo se** `A` fallisce (exit code `≠ 0`)

---

## Parte 2 — Bioinformatica: Controllo qualità delle sequenze

### Cos'è il QC in bioinformatica?

**Quality Control (QC)** è la verifica sistematica che i dati in ingresso siano validi prima di avviare l'analisi. È il primo step di qualsiasi pipeline seria.

Il principio è semplice: *garbage in, garbage out*. Un'analisi lanciata su un file vuoto, troncato o malformato può produrre risultati sbagliati senza errori visibili — il caso peggiore nella ricerca scientifica.

Il QC minimo su un file FASTA include:
1. Il file esiste? (`-f`)
2. Il file non è vuoto? (`-s`)
3. Il formato è corretto (ha almeno un header `>`)?
4. Il numero di sequenze raggiunge la soglia minima?
5. Ci sono righe di sequenza con caratteri ambigui (`N`, `X`)?

### Argomenti opzionali con valore di default (`${2:-1}`)

Quando uno script accetta un argomento opzionale (es. una soglia minima di sequenze), puoi assegnargli un **valore di default** con `${variabile:-default}`:

```bash
input="${1:-sequenze.fasta}"   # usa $1 se passato e non vuoto, altrimenti "sequenze.fasta"
min_seq="${2:-1}"              # usa $2 se passato e non vuoto, altrimenti 1
```

Così sia `bash qc.sh file.fasta` (usa `min_seq=1`) sia `bash qc.sh file.fasta 5` (usa `min_seq=5`) funzionano senza errori.

### Uno script di QC basilare

```bash
#!/usr/bin/env bash
input="${1:-sequenze.fasta}"

# 1. Il file esiste?
if [ ! -f "$input" ]; then
    echo "ERRORE: file non trovato: $input" >&2
    exit 1
fi

# 2. Il file non è vuoto?
if [ ! -s "$input" ]; then
    echo "ERRORE: il file è vuoto: $input" >&2
    exit 1
fi

# 3. Ha almeno un header FASTA valido?
n_seq=$(grep -c "^>" "$input")
if [ "$n_seq" -eq 0 ]; then
    echo "ERRORE: nessun header FASTA trovato in $input" >&2
    exit 1
fi

echo "QC superato: $n_seq sequenze trovate in $input"
exit 0
```

`exit 1` termina immediatamente lo script con un codice di errore — indica al sistema (e a eventuali pipeline/workflow manager che lo chiamano) che qualcosa è andato storto. `exit 0` indica successo.

### Verificare il numero minimo di sequenze

Alcuni tool bioinformatici richiedono almeno *N* sequenze per avere senso biologico (es. un allineamento multiplo o un albero filogenetico con una sola sequenza non è possibile):

```bash
min_seq=2
n_seq=$(grep -c "^>" "$input")

if [ "$n_seq" -lt "$min_seq" ]; then
    echo "ERRORE: il file contiene $n_seq sequenze (minimo richiesto: $min_seq)" >&2
    exit 1
fi
```

### Rilevare caratteri ambigui (`grep -v`)

La presenza di `N` nelle sequenze nucleotidiche indica nucleotidi non determinati:
- In piccola quantità: normale (regioni ripetute, gap di sequenziamento)
- In grande quantità: spesso indica sequenziamento di scarsa qualità o assembly frammentato

Qui usiamo `grep -v "^>"` (`-v` = invert match): **scarta gli header** così cerchiamo `N` solo nelle righe di sequenza (altrimenti `>NM_007294` farebbe scattare un falso positivo per la `N` di `NM_`!).

```bash
# Quante righe di sequenza (esclusi gli header) contengono N?
n_con_N=$(grep -v "^>" "$input" | grep -ci "N")
totale_righe=$(grep -v "^>" "$input" | wc -l)

if [ "$n_con_N" -gt 0 ]; then
    echo "ATTENZIONE: $n_con_N/$totale_righe righe di sequenza contengono caratteri N"
fi
```

### Distinguere avviso (warning) da errore fatale

Un pattern fondamentale nelle pipeline di laboratorio:

```bash
if [ condizione_fatale ]; then
    echo "ERRORE: ..." >&2   # problema grave: blocca la pipeline
    exit 1
fi

if [ condizione_sospetta ]; then
    echo "ATTENZIONE: ..." >&2   # anomalia da segnalare, ma si può proseguire
fi
```

Usare prefissi coerenti (`ERRORE:` / `ATTENZIONE:` o `ERROR` / `WARN`) rende i log immediatamente filtrabili con `grep`.

---

## Riferimento rapido dei comandi

| Comando / Costrutto | Flag / Operatori usati | Cosa fa | Documentazione ufficiale |
|---|---|---|---|
| `if ... elif ... else ... fi` | — | Esecuzione condizionale basata sull'exit code di un comando | [GNU Bash — Conditional Constructs](https://www.gnu.org/software/bash/manual/html_node/Conditional-Constructs.html) |
| `[ ... ]` (`test`) | `-f`, `-d`, `-e`, `-s`, `-r`, `-w`, `-x`, `-z`, `-n`, `-eq`, `-ne`, `-lt`, `-gt`, `-le`, `-ge`, `!` | Valuta espressioni su file, stringhe e numeri interi (POSIX) | [GNU Bash — Conditional Expressions](https://www.gnu.org/software/bash/manual/html_node/Bash-Conditional-Expressions.html) |
| `[[ ... ]]` | `==`, `!=`, `&&`, `\|\|`, glob `*.fasta` | Test esteso nativo di BASH (più sicuro su stringhe e pattern) | [GNU Bash — `[[ ... ]]`](https://www.gnu.org/software/bash/manual/html_node/Conditional-Constructs.html#index-_005b_005b) |
| `&&` / `\|\|` | `cmd1 && cmd2`, `cmd1 \|\| cmd2` | Operatori logici short-circuit (AND / OR sugli exit code) | [GNU Bash — Lists of Commands](https://www.gnu.org/software/bash/manual/html_node/Lists.html) |
| `exit` | `exit 0` (OK), `exit 1` (errore) | Termina lo script restituendo l'exit code indicato | [GNU Bash — `exit`](https://www.gnu.org/software/bash/manual/html_node/Bourne-Shell-Builtins.html#index-exit) |
| `grep` | `-v` (inverte match), `-c` (conta), `-i` (case-insensitive), `-q` (silenzioso, solo exit code) | Filtra o verifica pattern senza/con output | [GNU Grep Manual](https://www.gnu.org/software/grep/manual/html_node/Matching-Control.html) |
| `${N:-default}` | `min_seq="${2:-1}"` | Usa l'argomento `$N` se passato, altrimenti il valore di default | [GNU Bash — Shell Parameter Expansion](https://www.gnu.org/software/bash/manual/html_node/Shell-Parameter-Expansion.html) |
| `wc` | `-l` (righe) | Conta il numero di righe di sequenza | [GNU Coreutils — `wc`](https://www.gnu.org/software/coreutils/manual/html_node/wc-invocation.html) |

---

## Esercizi rapidi (in lezione)

**Setup rapido:**
```bash
mkdir -p /tmp/m04_lab
printf ">NM_001 geneA\nATGCATGC\n>NM_002 geneB\nATGCNNNTGC\n" > /tmp/m04_lab/con_n.fasta
printf "ATGCATGC\nGCTAGCTA\n" > /tmp/m04_lab/no_header.fasta
touch /tmp/m04_lab/vuoto.fasta
```

1. **Test file dalla riga di comando:** usa la forma compatta `[ -s file ] && echo OK || echo VUOTO` su `con_n.fasta`, `vuoto.fasta` e un file che non esiste.
2. **Trappola `NM_` vs `N`:** esegui prima `grep -c "N" /tmp/m04_lab/con_n.fasta`, poi `grep -v "^>" /tmp/m04_lab/con_n.fasta | grep -c "N"`. Perché il primo comando restituisce un numero sbagliato (3 invece di 1)?
3. **Test estensione con `[[ ]]`:** scrivi un blocco `if [[ "$f" == *.fasta ]]` che controlli se una variabile `f` termina con `.fasta`, e provalo con `f="test.fasta"` e `f="test.txt"`.
4. **Mini-controllo con `grep -q`:** `grep -q "^>" file` non stampa nulla ma restituisce exit code `0` se trova un header e `1` altrimenti. Scrivine un `if ! grep -q "^>" ...` e provalo su `no_header.fasta` e `con_n.fasta`.

<details>
<summary>Suggerimenti per gli esercizi rapidi</summary>

- **1:** `-s` è vero solo se il file esiste **ed** ha dimensione maggiore di 0 byte.
- **2:** gli header `>NM_001` e `>NM_002` contengono la lettera `N` nel prefisso `NM_`! Filtrare prima con `grep -v "^>"` isola le sole sequenze.
- **3:** dentro `[[ ... ]]`, `*.fasta` a destra di `==` non va messo tra virgolette se vuoi che funzioni come wildcard.
- **4:** il `!` davanti a `grep -q` inverte l'esito: entra nell'`if` quando **non** trova alcun header.

</details>

---

## Key Takeaways

**BASH:**
- `[ -f ]`, `[ -d ]`, `[ -s ]`, `[ -e ]` per i test su file e cartelle
- `-eq`, `-ne`, `-lt`, `-gt`, `-le`, `-ge` per i confronti su numeri interi
- `[ "$a" = "$b" ]`, `[ -z "$a" ]`, `[ -n "$a" ]` per le stringhe
- `exit 0` segnala successo, `exit 1` segnala errore; stampa sempre gli errori su `>&2`
- Combina condizioni con `&&`, `||`, `!` (o usa `[[ ... ]]` per pattern matching BASH)

**Bioinformatica:**
- Il QC è sempre il primo step: *garbage in, garbage out*
- QC minimo FASTA: esiste (`-f`), non vuoto (`-s`), ha header (`grep -q "^>"`), raggiunge `min_seq`
- Escludi sempre gli header (`grep -v "^>"`) prima di cercare basi ambigue `N`/`n` nelle sequenze
- Distingui errori bloccanti (`exit 1`) da avvisi non bloccanti (`WARN`)

---

## Documentazione e approfondimenti

- [GNU Bash Reference Manual — Conditional Constructs (`if`, `[[ ]]`)](https://www.gnu.org/software/bash/manual/html_node/Conditional-Constructs.html)
- [GNU Bash Reference Manual — Bash Conditional Expressions (`-f`, `-s`, `-eq`, ...)](https://www.gnu.org/software/bash/manual/html_node/Bash-Conditional-Expressions.html)
- [ShellCheck Wiki — SC2086 (Double quote to prevent globbing)](https://www.shellcheck.net/wiki/SC2086)
- Nel terminale: `help test`, `help if`, `help [[`, `man test`

---

## Prossimo passo
→ Allenati a memoria con il drill: `./drills/check.sh m04_qc_check` (vedi [drills/DRILLS.md](../drills/DRILLS.md))
→ Completa l'esercizio completo: [exercises/ex-04-condizionali-qc.md](exercises/ex-04-condizionali-qc.md)
→ Poi vai a: [module-05-loop-batch.md](module-05-loop-batch.md)
