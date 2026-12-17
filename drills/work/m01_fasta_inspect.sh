#!/usr/bin/env bash
# =============================================================================
# DRILL M01 — Ispezione base di un file FASTA (Modulo 1)
# Concetti: argomento $1, grep, wc
#
# Uso: bash drills/work/m01_fasta_inspect.sh <file.fasta>
#
# Requisiti (stampa su stdout esattamente in questo formato):
#   1. SEQUENZE: <numero di header che iniziano con '>'>
#   2. RIGHE_TOTALI: <numero totale di righe del file>
#   3. Tutte le righe di header (quelle che iniziano con '>'), nell'ordine del file
#
# Verifica: ./drills/check.sh m01_fasta_inspect
# Reset:    ./drills/reset.sh m01_fasta_inspect
# =============================================================================

# Scrivi qui il tuo codice da zero (senza sbirciare learning/)

$file="$01"

$n_seq=$(grep -c "^>" $file)
$n_righe=$(wc -l $file)

echo $n_seq
echo $n_righe
echo $(grep "^>" $file)