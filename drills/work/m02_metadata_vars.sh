#!/usr/bin/env bash
# =============================================================================
# DRILL M02 — Variabili e metadati FASTA (Modulo 2)
# Concetti: variabili, "$1", command substitution $(), basename, head, cut/tr
#
# Uso: bash drills/work/m02_metadata_vars.sh <file.fasta>
#
# Requisiti (stampa su stdout esattamente 4 righe):
#   FILE: <nome del file senza percorso, es. sequences.fasta>
#   BASE: <nome del file senza percorso e senza '.fasta', es. sequences>
#   PRIMO_ID: <prima parola del primo header, senza '>', es. NM_007294.4>
#   N_SEQ: <numero di sequenze nel file>
#
# Verifica: ./drills/check.sh m02_metadata_vars
# Reset:    ./drills/reset.sh m02_metadata_vars
# =============================================================================

# Scrivi qui il tuo codice da zero (senza sbirciare learning/)
