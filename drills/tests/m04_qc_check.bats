#!/usr/bin/env bats

setup() {
    DRILLS_DIR="$(cd "$BATS_TEST_DIRNAME/.." && pwd)"
    SCRIPT="${DRILL_SCRIPT:-$DRILLS_DIR/work/m04_qc_check.sh}"
    DATA="$DRILLS_DIR/data"
}

@test "m04: fallisce con exit 1 se il file non esiste" {
    run bash "$SCRIPT" "$DATA/inesistente.fasta"
    [ "$status" -eq 1 ]
    [[ "$output" == *"ERRORE: file non trovato"* ]]
}

@test "m04: fallisce con exit 1 se il file è vuoto" {
    run bash "$SCRIPT" "$DATA/empty.fasta"
    [ "$status" -eq 1 ]
    [[ "$output" == *"ERRORE: file vuoto"* ]]
}

@test "m04: fallisce con exit 1 se il file non ha header FASTA" {
    run bash "$SCRIPT" "$DATA/corrupted.fasta"
    [ "$status" -eq 1 ]
    [[ "$output" == *"ERRORE: nessun header FASTA"* ]]
}

@test "m04: fallisce con exit 1 se ha meno sequenze di min_seq" {
    run bash "$SCRIPT" "$DATA/batch/sample_a.fasta" 5
    [ "$status" -eq 1 ]
    [[ "$output" == *"ERRORE: troppo poche sequenze"* ]]
}

@test "m04: supera il QC senza warning su file pulito (sample_a.fasta)" {
    run bash "$SCRIPT" "$DATA/batch/sample_a.fasta" 2
    [ "$status" -eq 0 ]
    [[ "$output" == *"OK: 2 sequenze"* ]]
    [[ "$output" != *"WARN:"* ]]
}

@test "m04: segnala WARN per basi ambigue N ma esce con 0 (sequences.fasta)" {
    run bash "$SCRIPT" "$DATA/sequences.fasta"
    [ "$status" -eq 0 ]
    [[ "$output" == *"WARN: basi ambigue presenti"* ]]
    [[ "$output" == *"OK: 5 sequenze"* ]]
}
