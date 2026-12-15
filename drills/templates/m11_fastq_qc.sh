#!/usr/bin/env bash
# =============================================================================
# DRILL M11 — QC su file FASTQ compressi (.fastq.gz) (Modulo 11)
# Concetti: find -print0, gzip -t, gzip -dc, record FASTQ (righe/4), paired-end QC
#
# Uso: bash drills/work/m11_fastq_qc.sh <cartella_ngs> <report.tsv>
#
# Requisiti:
#   1. Scrivi in <report.tsv> l'intestazione:
#      Campione<TAB>Reads_R1<TAB>Reads_R2<TAB>Stato
#   2. Trova ricorsivamente tutti i file *_R1.fastq.gz in <cartella_ngs> (ordinati)
#      e ricava il corrispondente *_R2.fastq.gz e il nome del campione.
#   3. SENZA decomprimere file su disco, conta le righe di R1 e R2 con `gzip -dc | wc -l`:
#      - Se righe R1 o R2 non è multiplo di 4 (% 4 != 0):
#          <campione><TAB>0<TAB>0<TAB>TRONCATO
#      - Altrimenti se reads_R1 != reads_R2:
#          <campione><TAB><r1><TAB><r2><TAB>MISMATCH
#      - Altrimenti:
#          <campione><TAB><r1><TAB><r2><TAB>OK
#
# Verifica: ./drills/check.sh m11_fastq_qc
# Reset:    ./drills/reset.sh m11_fastq_qc
# =============================================================================

# Scrivi qui il tuo codice da zero (senza sbirciare learning/)
