#!/usr/bin/env bash
# =============================================================================
# DRILL M05b — Leggere una lista con while read (Modulo 5)
# Concetti: while IFS= read -r, skip righe vuote, prefissi NCBI (NM_/NP_/NC_)
#
# Uso: bash drills/work/m05_read_accessions.sh <accessions.txt>
#
# Requisiti:
#   Leggi $1 riga per riga (ignorando eventuali righe vuote) e stampa su stdout
#   una riga TSV "<accession><TAB><tipo>" per ogni accession:
#     - inizia con NM_  -> mRNA
#     - inizia con NP_  -> proteina
#     - inizia con NC_  -> cromosoma
#     - altro prefisso  -> altro
#
# Verifica: ./drills/check.sh m05_read_accessions
# Reset:    ./drills/reset.sh m05_read_accessions
# =============================================================================

# Scrivi qui il tuo codice da zero (senza sbirciare learning/)
