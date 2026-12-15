#!/usr/bin/env bash
# =============================================================================
# DRILL M07 — Script CLI con getopts e filtraggio FASTA (Modulo 7)
# Concetti: getopts, case, shift $(( OPTIND - 1 )), usage(), exec >, exit 0/1/2
#
# Uso: bash drills/work/m07_cli_filter.sh [OPZIONI] <input.fasta>
#
# Opzioni:
#   -m NUM   lunghezza minima in bp (default: 80)
#   -o FILE  file di output (default: stdout)
#   -v       verbose: stampa "PASSATE: <n>" su stderr (>&2)
#   -h       stampa usage (deve contenere "Uso:") ed esce con 0
#
# Requisiti:
#   1. Flag sconosciuto o <input.fasta> mancante -> usage su stderr ed exit 2
#   2. <input.fasta> non trovato -> messaggio errore su stderr ed exit 1
#   3. Stampa i record FASTA (header + sequenza unita su 1 riga) con lunghezza >= MIN_LEN
#   4. Esce con 0
#
# Verifica: ./drills/check.sh m07_cli_filter
# Reset:    ./drills/reset.sh m07_cli_filter
# =============================================================================

# Scrivi qui il tuo codice da zero (senza sbirciare learning/)
