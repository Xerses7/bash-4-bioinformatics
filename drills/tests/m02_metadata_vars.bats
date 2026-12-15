#!/usr/bin/env bats

setup() {
    DRILLS_DIR="$(cd "$BATS_TEST_DIRNAME/.." && pwd)"
    SCRIPT="${DRILL_SCRIPT:-$DRILLS_DIR/work/m02_metadata_vars.sh}"
    DATA="$DRILLS_DIR/data"
}

@test "m02: estrae FILE, BASE, PRIMO_ID e N_SEQ da sequences.fasta" {
    run bash "$SCRIPT" "$DATA/sequences.fasta"
    [ "$status" -eq 0 ]
    [ "${lines[0]}" = "FILE: sequences.fasta" ]
    [ "${lines[1]}" = "BASE: sequences" ]
    [ "${lines[2]}" = "PRIMO_ID: NM_007294.4" ]
    [ "${lines[3]}" = "N_SEQ: 5" ]
    [ "${#lines[@]}" -eq 4 ]
}

@test "m02: gestisce percorsi annidati (batch/sample_a.fasta)" {
    run bash "$SCRIPT" "$DATA/batch/sample_a.fasta"
    [ "$status" -eq 0 ]
    [ "${lines[0]}" = "FILE: sample_a.fasta" ]
    [ "${lines[1]}" = "BASE: sample_a" ]
    [ "${lines[2]}" = "PRIMO_ID: SEQ_A1" ]
    [ "${lines[3]}" = "N_SEQ: 2" ]
    [ "${#lines[@]}" -eq 4 ]
}
