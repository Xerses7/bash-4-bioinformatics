#!/usr/bin/env bats

setup() {
    DRILLS_DIR="$(cd "$BATS_TEST_DIRNAME/.." && pwd)"
    SCRIPT="${DRILL_SCRIPT:-$DRILLS_DIR/work/m03_pipe_filter.sh}"
    DATA="$DRILLS_DIR/data"
}

@test "m03: filtra per specie (Homo sapiens), salva su file e stampa il conteggio" {
    out="$BATS_TEST_TMPDIR/homo.txt"
    run bash "$SCRIPT" "$DATA/sequences.fasta" "Homo sapiens" "$out"
    [ "$status" -eq 0 ]
    [ "$output" = "3" ]
    [ -f "$out" ]
    [ "$(wc -l < "$out")" -eq 3 ]
    grep -q "^>NM_007294.4 BRCA1 Homo sapiens$" "$out"
    grep -q "^>NM_000546.6 TP53 Homo sapiens$" "$out"
    grep -q "^>NM_005228.5 EGFR Homo sapiens$" "$out"
}

@test "m03: ricerca case-insensitive su nome gene (brca1)" {
    out="$BATS_TEST_TMPDIR/brca.txt"
    run bash "$SCRIPT" "$DATA/sequences.fasta" "brca1" "$out"
    [ "$status" -eq 0 ]
    [ "$output" = "2" ]
    grep -q "BRCA1" "$out"
    grep -q "Brca1" "$out"
}

@test "m03: restituisce 0 e file vuoto se nessuna sequenza corrisponde" {
    out="$BATS_TEST_TMPDIR/none.txt"
    run bash "$SCRIPT" "$DATA/sequences.fasta" "Drosophila" "$out"
    [ "$status" -eq 0 ]
    [ "$output" = "0" ]
    [ -f "$out" ]
    [ ! -s "$out" ]
}
