#!/usr/bin/env bash
# =============================================================================
# DRILL M03 — Pipe, redirect, grep e tee (Modulo 3)
# Concetti: pipe '|', redirect '>', grep -i, tee, wc -l
#
# Uso: bash drills/work/m03_pipe_filter.sh <file.fasta> <parola_chiave> <file_output>
#
# Requisiti:
#   1. Estrai gli header ('^>') da $1 che contengono la parola chiave $2
#      (ricerca case-insensitive, es. 'brca1' deve trovare anche 'BRCA1').
#   2. Salva gli header trovati nel file $3 (sovrascrivendolo; se 0 risultati, file vuoto).
#   3. Stampa su stdout solo il numero intero di header trovati (es. 3 oppure 0).
#
# Verifica: ./drills/check.sh m03_pipe_filter
# Reset:    ./drills/reset.sh m03_pipe_filter
# =============================================================================

# Scrivi qui il tuo codice da zero (senza sbirciare learning/)
