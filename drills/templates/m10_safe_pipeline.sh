#!/usr/bin/env bash
# =============================================================================
# DRILL M10 — Pipeline sicura con strict mode, trap e logging (Modulo 10)
# Concetti: set -euo pipefail, mktemp -d, trap cleanup EXIT, logging, getopts
#
# Uso: bash drills/work/m10_safe_pipeline.sh -i <input.fasta> -o <out_dir> [-m MIN_LEN]
#      (default MIN_LEN=80)
#
# Requisiti:
#   1. Usa `set -euo pipefail`, `mktemp -d` e `trap cleanup EXIT`
#   2. -i e -o sono obbligatori (altrimenti errore su stderr ed exit 2)
#   3. Se -i non esiste o non ha header '^>' -> log ERROR su stderr ed exit 1
#   4. Crea <out_dir> (mkdir -p) e scrivi log con "[INFO ]" su stderr E in <out_dir>/pipeline.log
#   5. Scrivi in <out_dir>/filtered.fasta le sequenze con lunghezza >= MIN_LEN
#   6. Scrivi in <out_dir>/stats.tsv:
#        Metrica<TAB>Valore
#        Sequenze_input<TAB><n_in>
#        Sequenze_output<TAB><n_out>
#
# Verifica: ./drills/check.sh m10_safe_pipeline
# Reset:    ./drills/reset.sh m10_safe_pipeline
# =============================================================================

# Scrivi qui il tuo codice da zero (senza sbirciare learning/)
