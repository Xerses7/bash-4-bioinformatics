#!/usr/bin/env bats

setup() {
    DRILLS_DIR="$(cd "$BATS_TEST_DIRNAME/.." && pwd)"
    SCRIPT="${DRILL_SCRIPT:-$DRILLS_DIR/work/m01_fasta_inspect.sh}"
    DATA="$DRILLS_DIR/data"
}

@test "m01: conta sequenze, righe totali e stampa tutti gli header di sequences.fasta" {
    run bash "$SCRIPT" "$DATA/sequences.fasta"
    [ "$status" -eq 0 ]
    [ "${lines[0]}" = "SEQUENZE: 5" ]
    [ "${lines[1]}" = "RIGHE_TOTALI: 11" ]
    [ "${lines[2]}" = ">NM_007294.4 BRCA1 Homo sapiens" ]
    [ "${lines[3]}" = ">NM_000546.6 TP53 Homo sapiens" ]
    [ "${lines[4]}" = ">NM_005228.5 EGFR Homo sapiens" ]
    [ "${lines[5]}" = ">NM_009764.3 Brca1 Mus musculus" ]
    [ "${lines[6]}" = ">NC_000913.3 lacZ Escherichia coli" ]
    [ "${#lines[@]}" -eq 7 ]
}

@test "m01: funziona su un secondo file FASTA (sample_a.fasta)" {
    run bash "$SCRIPT" "$DATA/batch/sample_a.fasta"
    [ "$status" -eq 0 ]
    [ "${lines[0]}" = "SEQUENZE: 2" ]
    [ "${lines[1]}" = "RIGHE_TOTALI: 4" ]
    [ "${lines[2]}" = ">SEQ_A1 gene brca1 Homo sapiens" ]
    [ "${lines[3]}" = ">SEQ_A2 gene tp53 Homo sapiens" ]
    [ "${#lines[@]}" -eq 4 ]
}
