#!/usr/bin/env bash
# =============================================================================
# DRILL M12 — Pipeline CLI con samtools, bedtools e seqkit (Modulo 12)
# Concetti: command -v, samtools faidx, bedtools getfasta, seqkit seq, seqkit fx2tab
#
# Uso: bash drills/work/m12_bio_extract.sh <genome.fasta> <regions.bed> <min_len> <out_dir>
#
# Requisiti:
#   1. Usa `set -euo pipefail` e verifica con `command -v` la presenza di:
#      samtools, bedtools, seqkit (se manca, exit 127)
#   2. Crea <out_dir> (mkdir -p)
#   3. Se <genome.fasta>.fai non esiste, crealo con `samtools faidx`
#   4. Estrai le regioni BED con `bedtools getfasta -fi <genome> -bed <bed> -name`,
#      filtra in pipe con `seqkit seq -m <min_len>` e salva in <out_dir>/extracted.fasta
#   5. Genera <out_dir>/metrics.tsv eseguendo `seqkit fx2tab -n -l -g <out_dir>/extracted.fasta`
#
# Verifica: ./drills/check.sh m12_bio_extract
# Reset:    ./drills/reset.sh m12_bio_extract
# =============================================================================

# Scrivi qui il tuo codice da zero (senza sbirciare learning/)
