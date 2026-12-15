#!/usr/bin/env bash
# =============================================================================
# DRILL M08 — Analisi sequenza con Parameter Expansion (Modulo 8)
# Concetti: ${var^^}, ${var//-/}, ${#seq}, ${seq//[^GC]/}, reverse complement, awk
#
# Uso: bash drills/work/m08_seq_analysis.sh <sequenza_dna>
#
# Requisiti:
#   1. Normalizza $1 in MAIUSCOLO e rimuovi tutti i caratteri gap '-'
#   2. Stampa su stdout esattamente 3 righe:
#        LUNGHEZZA: <numero di basi pulite>
#        GC_PCT: <percentuale GC con 1 cifra decimale, es. 50.0>
#        REVCOMP: <reverse complement in maiuscolo>
#
# Verifica: ./drills/check.sh m08_seq_analysis
# Reset:    ./drills/reset.sh m08_seq_analysis
# =============================================================================

# Scrivi qui il tuo codice da zero (senza sbirciare learning/)
