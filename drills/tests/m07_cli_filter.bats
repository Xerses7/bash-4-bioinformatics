#!/usr/bin/env bats

setup() {
    DRILLS_DIR="$(cd "$BATS_TEST_DIRNAME/.." && pwd)"
    SCRIPT="${DRILL_SCRIPT:-$DRILLS_DIR/work/m07_cli_filter.sh}"
    DATA="$DRILLS_DIR/data"
}

@test "m07: -h stampa usage con 'Uso:' ed esce con 0" {
    run bash "$SCRIPT" -h
    [ "$status" -eq 0 ]
    [[ "$output" == *"Uso:"* ]]
}

@test "m07: argomento mancante o flag sconosciuto escono con 2" {
    run bash "$SCRIPT"
    [ "$status" -eq 2 ]

    run bash "$SCRIPT" -z "$DATA/sequences.fasta"
    [ "$status" -eq 2 ]
}

@test "m07: file di input inesistente esce con 1" {
    run bash "$SCRIPT" "$DATA/inesistente.fasta"
    [ "$status" -eq 1 ]
}

@test "m07: filtra con soglia default (-m 80) su stdout" {
    run bash "$SCRIPT" "$DATA/sequences.fasta"
    [ "$status" -eq 0 ]
    [ "${lines[0]}" = ">NM_007294.4 BRCA1 Homo sapiens" ]
    [ "${#lines[1]}" -eq 140 ]
    [ "${#lines[@]}" -eq 2 ]
}

@test "m07: -m 70 -o FILE -v scrive dati nel file e diagnostica su stderr" {
    out="$BATS_TEST_TMPDIR/filtered.fasta"
    err="$BATS_TEST_TMPDIR/stderr.log"
    run bash -c 'bash "$1" -m 70 -o "$2" -v "$3" 2> "$4"' _ "$SCRIPT" "$out" "$DATA/sequences.fasta" "$err"
    [ "$status" -eq 0 ]
    [ -z "$output" ]
    [ "$(grep -c '^>' "$out")" -eq 4 ]
    grep -q "PASSATE: 4" "$err"
}
