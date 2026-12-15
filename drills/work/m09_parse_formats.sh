#!/usr/bin/env bash
# =============================================================================
# DRILL M09 — Parsing GFF3 + BLAST con grep, sed, awk, comm (Modulo 9)
# Concetti: awk -F'\t', grep -oE, sed, sort -u, comm -12
#
# Uso: bash drills/work/m09_parse_formats.sh <annotations.gff3> <blast_hits.tsv>
#
# Requisiti (stampa su stdout):
#   1. GENI_GFF3: <numero di righe feature ($3) == "gene" nel GFF3>
#   2. MEDIA_ESONI: <lunghezza media degli esoni (1-based: $5 - $4 + 1), 1 decimale>
#   3. Righe successive: i nomi dei geni (uno per riga, ordinati alfabeticamente)
#      presenti sia nel GFF3 (attributo Name=... dei geni) sia nel file BLAST
#      con e-value ($11) <= 1e-10
#
# Verifica: ./drills/check.sh m09_parse_formats
# Reset:    ./drills/reset.sh m09_parse_formats
# =============================================================================

# Scrivi qui il tuo codice da zero (senza sbirciare learning/)
