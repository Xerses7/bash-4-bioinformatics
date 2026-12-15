#!/usr/bin/env bats

setup() {
    DRILLS_DIR="$(cd "$BATS_TEST_DIRNAME/.." && pwd)"
    SCRIPT="${DRILL_SCRIPT:-$DRILLS_DIR/work/m06_fasta_lib.sh}"
    DATA="$DRILLS_DIR/data"
}

@test "m06: valida_fasta restituisce 0 su file validi e 1 su vuoti/corrotti/mancanti" {
    run bash -c 'source "$1" && valida_fasta "$2"' _ "$SCRIPT" "$DATA/sequences.fasta"
    [ "$status" -eq 0 ]

    run bash -c 'source "$1" && valida_fasta "$2"' _ "$SCRIPT" "$DATA/empty.fasta"
    [ "$status" -eq 1 ]

    run bash -c 'source "$1" && valida_fasta "$2"' _ "$SCRIPT" "$DATA/corrupted.fasta"
    [ "$status" -eq 1 ]

    run bash -c 'source "$1" && valida_fasta "$2"' _ "$SCRIPT" "$DATA/mancante.fasta"
    [ "$status" -eq 1 ]
}

@test "m06: conta_sequenze restituisce 5 su sequences.fasta e 2 su sample_a.fasta" {
    run bash -c 'source "$1" && conta_sequenze "$2"' _ "$SCRIPT" "$DATA/sequences.fasta"
    [ "$status" -eq 0 ]
    [ "$output" = "5" ]

    run bash -c 'source "$1" && conta_sequenze "$2"' _ "$SCRIPT" "$DATA/batch/sample_a.fasta"
    [ "$status" -eq 0 ]
    [ "$output" = "2" ]
}

@test "m06: estrai_header rimuove il carattere '>' iniziale" {
    run bash -c 'source "$1" && estrai_header "$2"' _ "$SCRIPT" "$DATA/batch/sample_a.fasta"
    [ "$status" -eq 0 ]
    [ "${lines[0]}" = "SEQ_A1 gene brca1 Homo sapiens" ]
    [ "${lines[1]}" = "SEQ_A2 gene tp53 Homo sapiens" ]
    [ "${#lines[@]}" -eq 2 ]
}

@test "m06: lunghezza_totale calcola esattamente le basi totali" {
    run bash -c 'source "$1" && lunghezza_totale "$2"' _ "$SCRIPT" "$DATA/sequences.fasta"
    [ "$status" -eq 0 ]
    [ "$output" = "419" ]

    run bash -c 'source "$1" && lunghezza_totale "$2"' _ "$SCRIPT" "$DATA/batch/sample_a.fasta"
    [ "$status" -eq 0 ]
    [ "$output" = "139" ]
}
