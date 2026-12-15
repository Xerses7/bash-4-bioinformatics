#!/usr/bin/env bash
# =============================================================================
# DRILL M06 — Libreria di funzioni FASTA (Modulo 6)
# Concetti: funzioni, local, return vs echo, source, grep, sed, tr, wc -c
#
# Uso: questo file è una LIBRERIA importata con `source drills/work/m06_fasta_lib.sh`
#
# Requisiti — definisci esattamente queste 4 funzioni:
#   1. valida_fasta <file>
#        - return 0 se <file> esiste (-f), non è vuoto (-s) e contiene '^>'
#        - return 1 altrimenti
#   2. conta_sequenze <file>
#        - stampa su stdout il numero di sequenze (righe '^>')
#   3. estrai_header <file>
#        - stampa su stdout tutti gli header SENZA il '>' iniziale
#   4. lunghezza_totale <file>
#        - stampa su stdout il numero totale di basi (esclusi header e spazi/newline)
#
# Verifica: ./drills/check.sh m06_fasta_lib
# Reset:    ./drills/reset.sh m06_fasta_lib
# =============================================================================

# Scrivi qui le 4 funzioni da zero (senza sbirciare learning/)
