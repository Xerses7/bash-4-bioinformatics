#!/usr/bin/env bash
# =============================================================================
# DRILL M04 — Controllo qualità (QC) con condizionali (Modulo 4)
# Concetti: if/elif/else, test file (-f, -s), confronto numerico (-lt), exit code
#
# Uso: bash drills/work/m04_qc_check.sh <file.fasta> [min_seq]
#      (min_seq è opzionale; valore di default: 1)
#
# Requisiti (nell'ordine esatto):
#   1. Se il file non esiste:      stampa "ERRORE: file non trovato"     ed esci con 1
#   2. Se il file è vuoto:         stampa "ERRORE: file vuoto"           ed esci con 1
#   3. Se non ha header '^>':      stampa "ERRORE: nessun header FASTA"  ed esci con 1
#   4. Se n_seq < min_seq:         stampa "ERRORE: troppo poche sequenze" ed esci con 1
#   5. Altrimenti:
#      - Se le righe di sequenza (non header) contengono 'N' o 'n':
#        stampa "WARN: basi ambigue presenti"
#      - Stampa "OK: <n_seq> sequenze" ed esci con 0
#
# Verifica: ./drills/check.sh m04_qc_check
# Reset:    ./drills/reset.sh m04_qc_check
# =============================================================================

# Scrivi qui il tuo codice da zero (senza sbirciare learning/)
