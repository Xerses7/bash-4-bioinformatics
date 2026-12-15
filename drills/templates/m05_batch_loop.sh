#!/usr/bin/env bash
# =============================================================================
# DRILL M05a — Elaborazione batch con loop for (Modulo 5)
# Concetti: for su *.fasta, condizionali QC, output TSV con redirect, $(( ))
#
# Uso: bash drills/work/m05_batch_loop.sh <directory_fasta> <report.tsv>
#
# Requisiti:
#   1. Scrivi in $2 l'intestazione TSV:
#      File<TAB>Sequenze<TAB>Stato
#   2. Itera su tutti i file *.fasta in $1 e aggiungi una riga a $2:
#      - file vuoto:              <nome_file><TAB>0<TAB>VUOTO
#      - file senza header '^>':  <nome_file><TAB>0<TAB>INVALIDO
#      - file valido:             <nome_file><TAB><n_seq><TAB>OK
#      (usa basename per <nome_file>)
#   3. Stampa su stdout il riepilogo finale:
#      VALIDI: <n_ok> FALLITI: <n_fail>
#
# Verifica: ./drills/check.sh m05_batch_loop
# Reset:    ./drills/reset.sh m05_batch_loop
# =============================================================================

# Scrivi qui il tuo codice da zero (senza sbirciare learning/)
